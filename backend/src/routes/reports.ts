import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { requireAuth, AuthedRequest } from '../middleware/auth';

export const reportsRouter = Router();

const createSchema = z.object({
  reportedUserId: z.string(),
  reason: z.enum(['spam', 'harassment', 'no_show', 'fake_profile', 'unsafe_driving', 'other']),
  details: z.string().max(500).optional(),
});

reportsRouter.post('/', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const body = createSchema.parse(req.body);
    if (body.reportedUserId === req.userId) {
      return res.status(400).json({ error: 'cannot_report_self' });
    }
    const r = await prisma.report.create({
      data: {
        reporterId: req.userId!,
        reportedUserId: body.reportedUserId,
        reason: body.reason,
        details: body.details ?? null,
      },
    });
    res.status(201).json(r);
  } catch (e) { next(e); }
});
