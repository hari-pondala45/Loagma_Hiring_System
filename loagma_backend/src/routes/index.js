import { Router } from 'express';
import mongoose from 'mongoose';
import applicationRoutes from './applicationRoutes.js';
import jobRoutes from './jobRoutes.js';
import dashboardRoutes from './dashboardRoutes.js';
import { getDemoAdmin } from '../controllers/adminController.js';
import { sendSuccess } from '../utils/ApiResponse.js';

const router = Router();

router.get('/health', (_req, res) => {
  const readyState = mongoose.connection.readyState;
  const dbStatus = readyState === 1 ? 'connected' : 'disconnected';
  return sendSuccess(res, {
    message: 'Loagma Hiring Management API is healthy',
    data: {
      status: 'ok',
      database: dbStatus,
      uptimeSeconds: Math.round(process.uptime()),
      timestamp: new Date().toISOString(),
    },
  });
});

router.get('/admin', getDemoAdmin);
router.use('/applications', applicationRoutes);
router.use('/jobs', jobRoutes);
router.use('/dashboard', dashboardRoutes);

export default router;
