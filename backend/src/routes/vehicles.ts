import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { requireAuth, AuthedRequest } from '../middleware/auth';

export const vehiclesRouter = Router();

const createSchema = z.object({
  type: z.enum(['car', 'bike', 'cng']),
  makeModel: z.string().optional(),
  plateNumber: z.string().optional(),
  color: z.string().optional(),
  registrationDocUrl: z.string().url(),
});

vehiclesRouter.post('/', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const body = createSchema.parse(req.body);
    const v = await prisma.vehicle.create({
      data: { ...body, userId: req.userId! },
    });
    res.status(201).json(v);
  } catch (e) { next(e); }
});

vehiclesRouter.get('/mine', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const list = await prisma.vehicle.findMany({ where: { userId: req.userId! } });
    res.json(list);
  } catch (e) { next(e); }
});

const adminApproveSchema = z.object({ vehicleId: z.string(), approved: z.boolean() });

vehiclesRouter.post('/admin/approve', async (req, res, next) => {
  try {
    if (req.headers['x-admin-token'] !== process.env.ADMIN_TOKEN) {
      return res.status(401).json({ error: 'admin_only' });
    }
    const { vehicleId, approved } = adminApproveSchema.parse(req.body);
    const v = await prisma.vehicle.update({ where: { id: vehicleId }, data: { approved } });
    res.json(v);
  } catch (e) { next(e); }
});
