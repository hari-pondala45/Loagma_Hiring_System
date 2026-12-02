import * as dashboardService from '../services/dashboardService.js';
import { sendSuccess } from '../utils/ApiResponse.js';
import { asyncHandler } from '../utils/asyncHandler.js';

export const getDashboardStats = asyncHandler(async (_req, res) => {
  const stats = await dashboardService.getDashboardStats();

  return sendSuccess(res, {
    message: 'Dashboard statistics fetched successfully',
    data: stats,
  });
});
