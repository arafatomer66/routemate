import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { requireAuth, AuthedRequest } from '../middleware/auth';
import { inCorridor, distanceKm } from '../lib/corridor';

export const routesRouter = Router();

const postRouteSchema = z.object({
  vehicleId: z.string(),
  originLat: z.number(),
  originLng: z.number(),
  originLabel: z.string().min(1),
  destLat: z.number(),
  destLng: z.number(),
  destLabel: z.string().min(1),
  departAt: z.string().datetime(),
  recurrence: z.enum(['one_time', 'weekdays', 'weekly', 'custom']),
  recurrenceDays: z.array(z.number().min(0).max(6)).default([]),
  seatsAvailable: z.number().int().min(1).max(8),
  vehicleType: z.enum(['car', 'bike', 'cng']),
  notes: z.string().max(280).optional(),
});

routesRouter.post('/', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const body = postRouteSchema.parse(req.body);

    const me = await prisma.user.findUnique({ where: { id: req.userId! } });
    if (!me) return res.status(404).json({ error: 'user_not_found' });
    if (me.verificationStatus !== 'approved') {
      return res.status(403).json({ error: 'verification_required' });
    }

    const vehicle = await prisma.vehicle.findUnique({ where: { id: body.vehicleId } });
    if (!vehicle || vehicle.userId !== req.userId) {
      return res.status(403).json({ error: 'vehicle_not_owned' });
    }
    if (!vehicle.approved) {
      return res.status(403).json({ error: 'vehicle_not_approved' });
    }

    if (!inCorridor(body.originLat, body.originLng) || !inCorridor(body.destLat, body.destLng)) {
      return res.status(400).json({ error: 'outside_pilot_corridor' });
    }

    const route = await prisma.route.create({
      data: {
        driverId: req.userId!,
        vehicleId: body.vehicleId,
        originLat: body.originLat,
        originLng: body.originLng,
        originLabel: body.originLabel,
        destLat: body.destLat,
        destLng: body.destLng,
        destLabel: body.destLabel,
        departAt: new Date(body.departAt),
        recurrence: body.recurrence,
        recurrenceDays: body.recurrenceDays,
        seatsAvailable: body.seatsAvailable,
        vehicleType: body.vehicleType,
        notes: body.notes ?? null,
      },
    });
    res.status(201).json(route);
  } catch (e) { next(e); }
});

const nearbySchema = z.object({
  lat: z.coerce.number(),
  lng: z.coerce.number(),
  radiusKm: z.coerce.number().min(0.1).max(20).default(5),
  destLat: z.coerce.number().optional(),
  destLng: z.coerce.number().optional(),
  vehicleType: z.enum(['car', 'bike', 'cng']).optional(),
});

routesRouter.get('/nearby', requireAuth, async (req, res, next) => {
  try {
    const q = nearbySchema.parse(req.query);
    const all = await prisma.route.findMany({
      where: {
        status: 'active',
        departAt: { gte: new Date() },
        ...(q.vehicleType ? { vehicleType: q.vehicleType } : {}),
      },
      include: {
        driver: { select: { id: true, name: true, photoUrl: true, gender: true, ratingAvg: true, ratingCount: true, verificationStatus: true } },
        vehicle: { select: { type: true, makeModel: true, color: true } },
      },
      orderBy: { departAt: 'asc' },
      take: 200,
    });
    const filtered = all
      .map((r) => ({
        ...r,
        distanceKm: distanceKm(q.lat, q.lng, r.originLat, r.originLng),
      }))
      .filter((r) => r.distanceKm <= q.radiusKm);

    res.json(filtered);
  } catch (e) { next(e); }
});

routesRouter.get('/mine', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const list = await prisma.route.findMany({
      where: { driverId: req.userId! },
      orderBy: { departAt: 'desc' },
      include: { _count: { select: { requests: true } } },
    });
    res.json(list);
  } catch (e) { next(e); }
});

routesRouter.get('/:id', requireAuth, async (req, res, next) => {
  try {
    const route = await prisma.route.findUnique({
      where: { id: String(req.params.id) },
      include: {
        driver: { select: { id: true, name: true, photoUrl: true, gender: true, ratingAvg: true, ratingCount: true, verificationStatus: true } },
        vehicle: true,
        requests: { include: { rider: { select: { id: true, name: true, photoUrl: true, ratingAvg: true } } } },
      },
    });
    if (!route) return res.status(404).json({ error: 'not_found' });
    res.json(route);
  } catch (e) { next(e); }
});

routesRouter.delete('/:id', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const route = await prisma.route.findUnique({ where: { id: String(req.params.id) } });
    if (!route) return res.status(404).json({ error: 'not_found' });
    if (route.driverId !== req.userId) return res.status(403).json({ error: 'forbidden' });
    await prisma.route.update({ where: { id: route.id }, data: { status: 'cancelled' } });
    res.json({ ok: true });
  } catch (e) { next(e); }
});
