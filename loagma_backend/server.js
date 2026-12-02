import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import { env } from './src/config/env.js';
import { connectDB } from './src/config/db.js';
import apiRoutes from './src/routes/index.js';
import { apiLimiter } from './src/middleware/rateLimiter.js';
import { notFoundHandler } from './src/middleware/notFound.js';
import { errorHandler } from './src/middleware/errorHandler.js';

const app = express();

// Security headers (allow cross-origin resource loading for PDF preview in Flutter Web)
app.use(
  helmet({
    crossOriginResourcePolicy: { policy: 'cross-origin' },
    contentSecurityPolicy: false,
    xFrameOptions: false,
  })
);

// CORS configuration: supports configured CLIENT_URL plus localhost/127.0.0.1 in development
const allowedOrigins = env.clientUrl
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);

app.use(
  cors({
    origin(origin, callback) {
      if (!origin) return callback(null, true);
      if (allowedOrigins.includes(origin)) return callback(null, true);
      if (
        env.nodeEnv !== 'production' &&
        /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)
      ) {
        return callback(null, true);
      }
      return callback(new Error(`CORS blocked for origin: ${origin}`));
    },
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
  })
);

app.use(morgan(env.nodeEnv === 'production' ? 'combined' : 'dev'));
app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true, limit: '2mb' }));

app.get('/', (_req, res) => {
  res.json({
    success: true,
    message: 'Loagma Hiring Management System API',
    docs: '/api/health',
  });
});

app.use('/api', apiLimiter, apiRoutes);

app.use(notFoundHandler);
app.use(errorHandler);

async function startServer() {
  await connectDB();

  app.listen(env.port, () => {
    console.log(
      `[Server] Loagma Hiring API running on http://localhost:${env.port} (${env.nodeEnv})`
    );
    console.log(
      '[Security Notice] Admin endpoints have no auth middleware in this local/demo build.'
    );
  });
}

startServer();

export default app;
