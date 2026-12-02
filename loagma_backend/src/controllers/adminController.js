import { resolveDemoAdmin } from '../services/adminService.js';
import { sendSuccess } from '../utils/ApiResponse.js';
import { asyncHandler } from '../utils/asyncHandler.js';

export const getDemoAdmin = asyncHandler(async (_req, res) => {
  const admin = await resolveDemoAdmin();

  return sendSuccess(res, {
    message: 'Active demo admin profile fetched',
    data: admin,
  });
});
