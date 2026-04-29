import { NextFunction, Request, Response } from 'express';
import { ZodError } from 'zod';

export function errorHandler(
  err: unknown,
  _req: Request,
  res: Response,
  _next: NextFunction
) {
  if (err instanceof ZodError) {
    return res.status(400).json({ error: 'validation_failed', issues: err.issues });
  }
  console.error(err);
  const message = err instanceof Error ? err.message : 'unknown_error';
  return res.status(500).json({ error: 'internal_error', message });
}
