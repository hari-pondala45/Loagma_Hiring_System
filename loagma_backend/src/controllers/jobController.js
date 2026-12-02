import * as jobService from '../services/jobService.js';
import { sendSuccess } from '../utils/ApiResponse.js';
import { asyncHandler } from '../utils/asyncHandler.js';

export const createJob = asyncHandler(async (req, res) => {
  const job = await jobService.createJob(req.body);

  return sendSuccess(res, {
    statusCode: 201,
    message: 'Job created successfully',
    data: job,
  });
});

export const listJobs = asyncHandler(async (req, res) => {
  const jobs = await jobService.listJobs({
    isActive: req.query.isActive,
    search: req.query.search,
  });

  return sendSuccess(res, {
    message: 'Jobs fetched successfully',
    data: jobs,
  });
});

export const getJobById = asyncHandler(async (req, res) => {
  const job = await jobService.getJobById(req.params.id);

  return sendSuccess(res, {
    message: 'Job fetched successfully',
    data: job,
  });
});

export const updateJob = asyncHandler(async (req, res) => {
  const job = await jobService.updateJob(req.params.id, req.body);

  return sendSuccess(res, {
    message: 'Job updated successfully',
    data: job,
  });
});

export const deleteJob = asyncHandler(async (req, res) => {
  const result = await jobService.deleteJob(req.params.id);

  return sendSuccess(res, {
    message: 'Job deleted successfully',
    data: result,
  });
});
