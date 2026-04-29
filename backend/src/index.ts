import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import dotenv from 'dotenv';
import { authRouter } from './routes/auth';
import { routesRouter } from './routes/routes';
import { requestsRouter } from './routes/requests';
import { tripsRouter } from './routes/trips';
import { verificationRouter } from './routes/verification';
import { vehiclesRouter } from './routes/vehicles';
import { ratingsRouter } from './routes/ratings';
import { reportsRouter } from './routes/reports';
import { profileRouter } from './routes/profile';
import { errorHandler } from './middleware/errorHandler';

dotenv.config();

const app = express();
app.use(helmet());
app.use(cors());
app.use(express.json({ limit: '2mb' }));
app.use(morgan('dev'));

app.get('/health', (_req, res) => res.json({ ok: true, service: 'routemate-backend' }));

app.use('/api/v1/auth', authRouter);
app.use('/api/v1/routes', routesRouter);
app.use('/api/v1/ride-requests', requestsRouter);
app.use('/api/v1/trips', tripsRouter);
app.use('/api/v1/verification', verificationRouter);
app.use('/api/v1/vehicles', vehiclesRouter);
app.use('/api/v1/ratings', ratingsRouter);
app.use('/api/v1/reports', reportsRouter);
app.use('/api/v1/profile', profileRouter);

app.use(errorHandler);

const port = Number(process.env.PORT ?? 4000);
app.listen(port, () => {
  console.log(`RouteMate backend listening on :${port}`);
});
