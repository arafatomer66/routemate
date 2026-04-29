import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { requireAuth, AuthedRequest } from '../middleware/auth';

export const requestsRouter = Router();

const createSchema = z.object({
  routeId: z.string(),
  message: z.string().max(280).optional(),
});

requestsRouter.post('/', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const { routeId, message } = createSchema.parse(req.body);
    const me = await prisma.user.findUnique({ where: { id: req.userId! } });
    if (!me || me.verificationStatus !== 'approved') {
      return res.status(403).json({ error: 'verification_required' });
    }
    const route = await prisma.route.findUnique({ where: { id: routeId } });
    if (!route || route.status !== 'active') return res.status(404).json({ error: 'route_unavailable' });
    if (route.driverId === req.userId) return res.status(400).json({ error: 'cannot_request_own_route' });

    const created = await prisma.rideRequest.create({
      data: { routeId, riderId: req.userId!, message: message ?? null },
    });
    res.status(201).json(created);
  } catch (e) { next(e); }
});

requestsRouter.get('/inbox', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const list = await prisma.rideRequest.findMany({
      where: { route: { driverId: req.userId! } },
      include: {
        rider: { select: { id: true, name: true, photoUrl: true, ratingAvg: true, gender: true } },
        route: true,
      },
      orderBy: { createdAt: 'desc' },
    });
    res.json(list);
  } catch (e) { next(e); }
});

requestsRouter.get('/mine', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const list = await prisma.rideRequest.findMany({
      where: { riderId: req.userId! },
      include: { route: { include: { driver: { select: { id: true, name: true, photoUrl: true } } } }, trip: true },
      orderBy: { createdAt: 'desc' },
    });
    res.json(list);
  } catch (e) { next(e); }
});

const decideSchema = z.object({ action: z.enum(['approve', 'decline']) });

requestsRouter.post('/:id/decide', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const { action } = decideSchema.parse(req.body);
    const r = await prisma.rideRequest.findUnique({
      where: { id: String(req.params.id) },
      include: { route: true },
    });
    if (!r) return res.status(404).json({ error: 'not_found' });
    if (r.route.driverId !== req.userId) return res.status(403).json({ error: 'forbidden' });
    if (r.status !== 'pending') return res.status(400).json({ error: 'already_decided' });

    if (action === 'decline') {
      const updated = await prisma.rideRequest.update({
        where: { id: r.id },
        data: { status: 'declined', decidedAt: new Date() },
      });
      return res.json({ request: updated });
    }

    const result = await prisma.$transaction(async (tx) => {
      const approved = await tx.rideRequest.update({
        where: { id: r.id },
        data: { status: 'approved', decidedAt: new Date() },
      });
      const trip = await tx.trip.create({
        data: {
          routeId: r.routeId,
          driverId: r.route.driverId,
          requestId: r.id,
          status: 'confirmed',
          chatThreadId: r.id,
        },
      });
      await tx.route.update({
        where: { id: r.routeId },
        data: { seatsAvailable: { decrement: 1 } },
      });
      return { request: approved, trip };
    });
    res.json(result);
  } catch (e) { next(e); }
});

requestsRouter.post('/:id/cancel', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const r = await prisma.rideRequest.findUnique({ where: { id: String(req.params.id) } });
    if (!r) return res.status(404).json({ error: 'not_found' });
    if (r.riderId !== req.userId) return res.status(403).json({ error: 'forbidden' });
    if (r.status !== 'pending') return res.status(400).json({ error: 'cannot_cancel' });
    const updated = await prisma.rideRequest.update({
      where: { id: r.id },
      data: { status: 'cancelled', decidedAt: new Date() },
    });
    res.json(updated);
  } catch (e) { next(e); }
});
