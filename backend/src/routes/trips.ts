import { Router } from 'express';
import { prisma } from '../lib/prisma';
import { requireAuth, AuthedRequest } from '../middleware/auth';

export const tripsRouter = Router();

tripsRouter.get('/mine', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const trips = await prisma.trip.findMany({
      where: {
        OR: [
          { driverId: req.userId! },
          { request: { riderId: req.userId! } },
        ],
      },
      include: {
        route: true,
        driver: { select: { id: true, name: true, phone: true, photoUrl: true, ratingAvg: true } },
        request: {
          include: {
            rider: { select: { id: true, name: true, phone: true, photoUrl: true, ratingAvg: true } },
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });
    res.json(trips);
  } catch (e) { next(e); }
});

tripsRouter.get('/:id', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const trip = await prisma.trip.findUnique({
      where: { id: String(req.params.id) },
      include: {
        route: true,
        driver: { select: { id: true, name: true, phone: true, photoUrl: true } },
        request: { include: { rider: { select: { id: true, name: true, phone: true, photoUrl: true } } } },
        ratings: true,
      },
    });
    if (!trip) return res.status(404).json({ error: 'not_found' });
    const isParty = trip.driverId === req.userId || trip.request.riderId === req.userId;
    if (!isParty) return res.status(403).json({ error: 'forbidden' });

    if (trip.status !== 'started' && trip.status !== 'completed') {
      if (trip.driver) trip.driver.phone = '*** masked ***';
      if (trip.request?.rider) trip.request.rider.phone = '*** masked ***';
    }
    res.json(trip);
  } catch (e) { next(e); }
});

tripsRouter.post('/:id/start', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const trip = await prisma.trip.findUnique({ where: { id: String(req.params.id) } });
    if (!trip) return res.status(404).json({ error: 'not_found' });
    if (trip.driverId !== req.userId) return res.status(403).json({ error: 'forbidden' });
    if (trip.status !== 'confirmed') return res.status(400).json({ error: 'invalid_state' });
    const updated = await prisma.trip.update({
      where: { id: trip.id },
      data: { status: 'started', startedAt: new Date() },
    });
    res.json(updated);
  } catch (e) { next(e); }
});

tripsRouter.post('/:id/complete', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const trip = await prisma.trip.findUnique({ where: { id: String(req.params.id) } });
    if (!trip) return res.status(404).json({ error: 'not_found' });
    if (trip.driverId !== req.userId) return res.status(403).json({ error: 'forbidden' });
    if (trip.status !== 'started') return res.status(400).json({ error: 'invalid_state' });
    const updated = await prisma.trip.update({
      where: { id: trip.id },
      data: { status: 'completed', completedAt: new Date() },
    });
    res.json(updated);
  } catch (e) { next(e); }
});

tripsRouter.post('/:id/cancel', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const trip = await prisma.trip.findUnique({
      where: { id: String(req.params.id) },
      include: { request: true },
    });
    if (!trip) return res.status(404).json({ error: 'not_found' });
    const isParty = trip.driverId === req.userId || trip.request.riderId === req.userId;
    if (!isParty) return res.status(403).json({ error: 'forbidden' });
    if (trip.status === 'completed' || trip.status === 'cancelled') {
      return res.status(400).json({ error: 'invalid_state' });
    }
    const updated = await prisma.$transaction(async (tx) => {
      const t = await tx.trip.update({
        where: { id: trip.id },
        data: { status: 'cancelled' },
      });
      await tx.route.update({
        where: { id: trip.routeId },
        data: { seatsAvailable: { increment: 1 } },
      });
      return t;
    });
    res.json(updated);
  } catch (e) { next(e); }
});
