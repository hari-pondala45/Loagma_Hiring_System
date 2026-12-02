import mongoose from 'mongoose';
import { Job, DEFAULT_HIRING_STAGES } from '../models/Job.js';
import { Application } from '../models/Application.js';
import { ApiError } from '../utils/ApiError.js';

function escapeRegex(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

export async function createJob(payload) {
  const stages =
    Array.isArray(payload.stages) && payload.stages.length > 0
      ? payload.stages
      : [...DEFAULT_HIRING_STAGES];

  const job = await Job.create({
    title: payload.title,
    department: payload.department ?? 'General',
    description: payload.description ?? '',
    employmentType: payload.employmentType ?? 'Full-time',
    location: payload.location ?? 'Remote',
    isActive: payload.isActive !== undefined ? payload.isActive : true,
    stages,
  });

  return {
    ...job.toObject(),
    applicationCount: 0,
  };
}

export async function listJobs({ isActive, search } = {}) {
  const match = {};

  if (isActive === 'true' || isActive === true) {
    match.isActive = true;
  } else if (isActive === 'false' || isActive === false) {
    match.isActive = false;
  }

  if (search && search.trim()) {
    const regex = new RegExp(escapeRegex(search.trim()), 'i');
    match.$or = [{ title: regex }, { department: regex }, { location: regex }];
  }

  const jobs = await Job.aggregate([
    { $match: match },
    { $sort: { isActive: -1, createdAt: -1 } },
    {
      $lookup: {
        from: 'applications',
        localField: '_id',
        foreignField: 'jobId',
        as: 'applications',
      },
    },
    {
      $addFields: {
        applicationCount: { $size: '$applications' },
      },
    },
    {
      $project: {
        applications: 0,
      },
    },
  ]);

  return jobs;
}

export async function getJobById(id) {
  if (!mongoose.Types.ObjectId.isValid(id)) {
    throw new ApiError(400, 'Invalid job ID format');
  }

  const job = await Job.findById(id).lean();
  if (!job) {
    throw new ApiError(404, 'Job not found');
  }

  const applicationCount = await Application.countDocuments({ jobId: id });
  return {
    ...job,
    applicationCount,
  };
}

export async function updateJob(id, payload) {
  const job = await Job.findById(id);
  if (!job) {
    throw new ApiError(404, 'Job not found');
  }

  if (Array.isArray(payload.stages)) {
    const normalizedStages = [];
    const seen = new Set();
    for (const stage of payload.stages) {
      const trimmed = String(stage).trim();
      if (!trimmed) continue;
      const key = trimmed.toLowerCase();
      if (!seen.has(key)) {
        seen.add(key);
        normalizedStages.push(trimmed);
      }
    }

    if (normalizedStages.length < 2) {
      throw new ApiError(400, 'A job must have at least 2 unique hiring stages.');
    }

    // Protect existing applications from losing their active status stage
    const existingStatuses = await Application.distinct('status', { jobId: job._id });
    const missingStages = existingStatuses.filter(
      (status) => !normalizedStages.includes(status)
    );

    if (missingStages.length > 0) {
      throw new ApiError(
        400,
        `Cannot remove stage(s) currently used by existing applications: ${missingStages.join(', ')}. Move those applications first.`
      );
    }

    job.stages = normalizedStages;
  }

  if (payload.title !== undefined) job.title = payload.title;
  if (payload.department !== undefined) job.department = payload.department;
  if (payload.description !== undefined) job.description = payload.description;
  if (payload.employmentType !== undefined) {
    job.employmentType = payload.employmentType;
  }
  if (payload.location !== undefined) job.location = payload.location;
  if (payload.isActive !== undefined) job.isActive = payload.isActive;

  await job.save();

  const applicationCount = await Application.countDocuments({ jobId: job._id });
  return {
    ...job.toObject(),
    applicationCount,
  };
}

export async function deleteJob(id) {
  const job = await Job.findById(id);
  if (!job) {
    throw new ApiError(404, 'Job not found');
  }

  const applicationCount = await Application.countDocuments({ jobId: id });
  if (applicationCount > 0) {
    throw new ApiError(
      409,
      `Cannot delete job "${job.title}" because it has ${applicationCount} existing application(s). Deactivate the job instead.`
    );
  }

  await job.deleteOne();
  return { id };
}
