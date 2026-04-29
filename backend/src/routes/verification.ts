import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { requireAuth, AuthedRequest } from '../middleware/auth';

export const verificationRouter = Router();

const submitSchema = z.object({
  nidFrontUrl: z.string().url(),
  nidBackUrl: z.string().url(),
  selfieUrl: z.string().url(),
});

verificationRouter.post('/', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const body = submitSchema.parse(req.body);
    const v = await prisma.verification.upsert({
      where: { userId: req.userId! },
      update: { ...body, status: 'pending', submittedAt: new Date(), reviewedAt: null, reviewerNote: null },
      create: { userId: req.userId!, ...body, status: 'pending' },
    });
    await prisma.user.update({
      where: { id: req.userId! },
      data: { verificationStatus: 'pending' },
    });
    res.json(v);
  } catch (e) { next(e); }
});

verificationRouter.get('/me', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const v = await prisma.verification.findUnique({ where: { userId: req.userId! } });
    res.json(v);
  } catch (e) { next(e); }
});

const adminDecideSchema = z.object({
  userId: z.string(),
  action: z.enum(['approve', 'reject']),
  note: z.string().optional(),
});

// NOTE: admin endpoint — guard by ADMIN_TOKEN env until proper RBAC ships
verificationRouter.post('/admin/decide', async (req, res, next) => {
  try {
    const adminToken = req.headers['x-admin-token'];
    if (!adminToken || adminToken !== process.env.ADMIN_TOKEN) {
      return res.status(401).json({ error: 'admin_only' });
    }
    const { userId, action, note } = adminDecideSchema.parse(req.body);
    const status = action === 'approve' ? 'approved' : 'rejected';
    const v = await prisma.$transaction(async (tx) => {
      const verification = await tx.verification.update({
        where: { userId },
        data: { status, reviewedAt: new Date(), reviewerNote: note ?? null },
      });
      await tx.user.update({
        where: { id: userId },
        data: { verificationStatus: status },
      });
      return verification;
    });
    res.json(v);
  } catch (e) { next(e); }
});
