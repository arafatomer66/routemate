import { Router } from 'express';
import { z } from 'zod';
import { PrismaClient } from '@prisma/client';
import { signToken, requireAuth, AuthedRequest } from '../middleware/auth';

const prisma = new PrismaClient();
export const authRouter = Router();

const phoneSchema = z.object({
  phone: z.string().regex(/^\+8801[0-9]{9}$/, 'invalid_bd_phone'),
});

const verifySchema = phoneSchema.extend({
  code: z.string().length(6),
});

authRouter.post('/otp/request', async (req, res, next) => {
  try {
    const { phone } = phoneSchema.parse(req.body);
    const code = process.env.SMS_PROVIDER === 'dev'
      ? (process.env.DEV_OTP_CODE ?? '123456')
      : Math.floor(100000 + Math.random() * 900000).toString();

    const expiresAt = new Date(Date.now() + 5 * 60 * 1000);
    await prisma.otpCode.upsert({
      where: { phone },
      update: { code, expiresAt, attempts: 0 },
      create: { phone, code, expiresAt },
    });

    // TODO: integrate SSL Wireless / Twilio when SMS_PROVIDER !== 'dev'
    console.log(`[OTP] phone=${phone} code=${code}`);
    res.json({ ok: true });
  } catch (e) { next(e); }
});

authRouter.post('/otp/verify', async (req, res, next) => {
  try {
    const { phone, code } = verifySchema.parse(req.body);
    const otp = await prisma.otpCode.findUnique({ where: { phone } });
    if (!otp || otp.expiresAt < new Date()) {
      return res.status(400).json({ error: 'otp_expired' });
    }
    if (otp.code !== code) {
      await prisma.otpCode.update({
        where: { phone },
        data: { attempts: { increment: 1 } },
      });
      return res.status(400).json({ error: 'otp_invalid' });
    }

    const user = await prisma.user.upsert({
      where: { phone },
      update: { phoneVerified: true },
      create: { phone, phoneVerified: true },
    });
    await prisma.otpCode.delete({ where: { phone } });

    res.json({
      token: signToken(user.id),
      user: {
        id: user.id,
        phone: user.phone,
        name: user.name,
        verificationStatus: user.verificationStatus,
      },
    });
  } catch (e) { next(e); }
});

authRouter.get('/me', requireAuth, async (req: AuthedRequest, res, next) => {
  try {
    const user = await prisma.user.findUnique({ where: { id: req.userId! } });
    if (!user) return res.status(404).json({ error: 'not_found' });
    res.json(user);
  } catch (e) { next(e); }
});
