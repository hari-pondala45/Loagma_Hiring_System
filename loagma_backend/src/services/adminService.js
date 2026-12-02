import mongoose from 'mongoose';
import { Admin } from '../models/Admin.js';
import { env } from '../config/env.js';

export const DEFAULT_ADMIN_SEED = {
  _id: new mongoose.Types.ObjectId('670000000000000000000001'),
  name: 'Arnav Mehta',
  email: 'arnav.hiring@loagma.demo',
  role: 'Hiring Lead',
  isActive: true,
};

/**
 * Resolves the active demo admin without requiring authentication.
 * Falls back to the configured ADMIN_ID or creates the default demo admin if missing.
 */
export async function resolveDemoAdmin(preferredAdminId = null) {
  const candidateId = preferredAdminId || env.adminId;

  if (candidateId && mongoose.Types.ObjectId.isValid(candidateId)) {
    const admin = await Admin.findById(candidateId).lean();
    if (admin) return admin;
  }

  const anyActiveAdmin = await Admin.findOne({ isActive: true }).lean();
  if (anyActiveAdmin) return anyActiveAdmin;

  const created = await Admin.findOneAndUpdate(
    { email: DEFAULT_ADMIN_SEED.email },
    { $setOnInsert: DEFAULT_ADMIN_SEED },
    { upsert: true, new: true }
  ).lean();

  return created;
}
