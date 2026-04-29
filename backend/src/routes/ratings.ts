import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { requireAuth, AuthedRequest } from '../middleware/auth';

export const ratingsRouter = Router();

const createSchema = z.object({
  tripId: z.string(),
  stars: z.number().int().min(1).max(5),
  comment: z.string().max(280).optional(),
});

ratingsRouter.post('/', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const { tripId, stars, comment } = createSchema.parse(req.body);
    const trip = await prisma.trip.findUnique({
      where: { id: tripId },
      include: { request: true },
    });
    if (!trip) return res.status(404).json({ error: 'not_found' });
    if (trip.status !== 'completed') return res.status(400).json({ error: 'trip_not_completed' });
    const isDriver = trip.driverId === req.userId;
    const isRider = trip.request.riderId === req.userId;
    if (!isDriver && !isRider) return res.status(403).json({ error: 'forbidden' });
    const toUserId = isDriver ? trip.request.riderId : trip.driverId;

    const result = await prisma.$transaction(async (tx) => {
      const rating = await tx.rating.create({
        data: {
          tripId,
          fromUserId: req.userId!,
          toUserId,
          stars,
          comment: comment ?? null,
        },
      });
      const agg = await tx.rating.aggregate({
        where: { toUserId },
        _avg: { stars: true },
        _count: { stars: true },
      });
      await tx.user.update({
        where: { id: toUserId },
        data: {
          ratingAvg: agg._avg.stars ?? 0,
          ratingCount: agg._count.stars,
        },
      });
      return rating;
    });
    res.status(201).json(result);
  } catch (e) { next(e); }
});
