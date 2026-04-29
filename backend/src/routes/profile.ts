import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { requireAuth, AuthedRequest } from '../middleware/auth';

export const profileRouter = Router();

const updateSchema = z.object({
  name: z.string().min(1).max(80).optional(),
  photoUrl: z.string().url().optional(),
  gender: z.enum(['male', 'female', 'other', 'undisclosed']).optional(),
  homeArea: z.string().max(80).optional(),
  fcmToken: z.string().optional(),
});

profileRouter.patch('/me', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const body = updateSchema.parse(req.body);
    const u = await prisma.user.update({
      where: { id: req.userId! },
      data: body,
    });
    res.json(u);
  } catch (e) { next(e); }
});

const blockSchema = z.object({ userId: z.string() });

profileRouter.post('/block', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const { userId } = blockSchema.parse(req.body);
    if (userId === req.userId) return res.status(400).json({ error: 'cannot_block_self' });
    const me = await prisma.user.findUnique({ where: { id: req.userId! } });
    const set = new Set(me?.blockedUserIds ?? []);
    set.add(userId);
    const u = await prisma.user.update({
      where: { id: req.userId! },
      data: { blockedUserIds: Array.from(set) },
    });
    res.json({ blockedUserIds: u.blockedUserIds });
  } catch (e) { next(e); }
});

profileRouter.post('/unblock', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const { userId } = blockSchema.parse(req.body);
    const me = await prisma.user.findUnique({ where: { id: req.userId! } });
    const next = (me?.blockedUserIds ?? []).filter((id) => id !== userId);
    const u = await prisma.user.update({
      where: { id: req.userId! },
      data: { blockedUserIds: next },
    });
    res.json({ blockedUserIds: u.blockedUserIds });
  } catch (e) { next(e); }
});
