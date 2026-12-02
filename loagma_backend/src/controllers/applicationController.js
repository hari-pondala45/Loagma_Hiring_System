import * as applicationService from '../services/applicationService.js';
import { sendSuccess } from '../utils/ApiResponse.js';
import { asyncHandler } from '../utils/asyncHandler.js';

export const createApplication = asyncHandler(async (req, res) => {
  const application = await applicationService.createApplication({
    name: req.body.name,
    email: req.body.email,
    phone: req.body.phone,
    jobId: req.body.jobId,
    coverLetter: req.body.coverLetter,
    tags: req.body.tags,
    file: req.file,
  });

  return sendSuccess(res, {
    statusCode: 201,
    message: 'Application submitted successfully',
    data: application,
  });
});

export const listApplications = asyncHandler(async (req, res) => {
  const result = await applicationService.listApplications({
    search: req.query.search,
    status: req.query.status,
    jobId: req.query.jobId,
    tag: req.query.tag,
    page: req.query.page,
    limit: req.query.limit,
    sortOrder: req.query.sortOrder,
  });

  return sendSuccess(res, {
    message: 'Applications fetched successfully',
    data: result.applications,
    meta: { pagination: result.pagination },
  });
});

export const getApplicationById = asyncHandler(async (req, res) => {
  const application = await applicationService.getApplicationById(req.params.id);

  return sendSuccess(res, {
    message: 'Application details fetched successfully',
    data: application,
  });
});

export const updateApplicationStatus = asyncHandler(async (req, res) => {
  const result = await applicationService.updateApplicationStatus(
    req.params.id,
    {
      status: req.body.status,
      note: req.body.note,
      adminId: req.body.adminId,
    }
  );

  return sendSuccess(res, {
    message: 'Application status updated successfully',
    data: result.application,
    meta: { historyEntry: result.historyEntry },
  });
});

export const updateApplicationTags = asyncHandler(async (req, res) => {
  const application = await applicationService.updateApplicationTags(
    req.params.id,
    req.body.tags
  );

  return sendSuccess(res, {
    message: 'Application tags updated successfully',
    data: application,
  });
});

export const listApplicationNotes = asyncHandler(async (req, res) => {
  const notes = await applicationService.listApplicationNotes(req.params.id);

  return sendSuccess(res, {
    message: 'Application notes fetched successfully',
    data: notes,
  });
});

export const addApplicationNote = asyncHandler(async (req, res) => {
  const note = await applicationService.addApplicationNote(req.params.id, {
    content: req.body.content,
    adminId: req.body.adminId,
  });

  return sendSuccess(res, {
    statusCode: 201,
    message: 'Internal note added successfully',
    data: note,
  });
});

export const deleteApplication = asyncHandler(async (req, res) => {
  const result = await applicationService.deleteApplication(req.params.id);

  return sendSuccess(res, {
    message: 'Application deleted successfully',
    data: result,
  });
});

export const downloadApplicationResume = asyncHandler(async (req, res) => {
  const { filePath, originalName, mimeType } =
    await applicationService.getApplicationResumeFile(req.params.id);

  const safeDisplayName = originalName.replace(/["\r\n]/g, '_');
  const forceDownload = req.query.download === 'true';
  const isPdf = mimeType === 'application/pdf';
  const dispositionType = !forceDownload && isPdf ? 'inline' : 'attachment';

  res.setHeader('Content-Type', mimeType);
  res.setHeader(
    'Content-Disposition',
    `${dispositionType}; filename="${safeDisplayName}"`
  );
  res.setHeader('Cross-Origin-Resource-Policy', 'cross-origin');

  return res.sendFile(filePath);
});
