import fs from 'fs';
import path from 'path';
import { Applicant } from '../models/Applicant.js';
import { Job } from '../models/Job.js';
import { Application } from '../models/Application.js';
import { ApplicationHistory } from '../models/ApplicationHistory.js';
import { Note } from '../models/Note.js';
import { UPLOADS_DIR } from '../config/multer.js';
import { ApiError } from '../utils/ApiError.js';
import { resolveDemoAdmin } from './adminService.js';

function escapeRegex(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function parseTags(rawTags) {
  if (!rawTags) return [];
  const list = Array.isArray(rawTags)
    ? rawTags
    : String(rawTags).split(',');

  const seen = new Set();
  const normalized = [];
  for (const item of list) {
    const trimmed = String(item).trim();
    if (!trimmed) continue;
    const key = trimmed.toLowerCase();
    if (!seen.has(key)) {
      seen.add(key);
      normalized.push(trimmed.slice(0, 40));
    }
  }
  return normalized;
}

export function serializeApplication(doc) {
  if (!doc) return null;
  const plain = typeof doc.toObject === 'function' ? doc.toObject() : { ...doc };

  return {
    _id: plain._id,
    applicant: plain.applicantId || null,
    job: plain.jobId || null,
    resumeUrl: `/api/applications/${plain._id}/resume`,
    resumeFileName: plain.resumeUrl,
    resumeOriginalName: plain.resumeOriginalName || 'resume.pdf',
    resumeMimeType: plain.resumeMimeType || 'application/pdf',
    resumeSize: plain.resumeSize || 0,
    coverLetter: plain.coverLetter || '',
    status: plain.status,
    tags: plain.tags || [],
    createdAt: plain.createdAt,
    updatedAt: plain.updatedAt,
  };
}

export async function createApplication({
  name,
  email,
  phone,
  jobId,
  coverLetter = '',
  tags,
  file,
}) {
  if (!file) {
    throw new ApiError(400, 'Resume file (PDF, DOC, or DOCX) is required.');
  }

  const job = await Job.findById(jobId);
  if (!job) {
    throw new ApiError(404, 'Selected job position does not exist.');
  }
  if (!job.isActive) {
    throw new ApiError(
      400,
      `The position "${job.title}" is currently closed and not accepting applications.`
    );
  }

  const normalizedEmail = email.trim().toLowerCase();
  let applicant = await Applicant.findOne({ email: normalizedEmail });

  if (!applicant) {
    applicant = await Applicant.create({
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
    });
  } else {
    // Keep candidate identity unified while refreshing latest contact details
    applicant.name = name.trim();
    applicant.phone = phone.trim();
    await applicant.save();
  }

  const duplicate = await Application.findOne({
    applicantId: applicant._id,
    jobId: job._id,
  }).lean();

  if (duplicate) {
    throw new ApiError(
      409,
      'An application with this email already exists for this job position.'
    );
  }

  const initialStatus = job.stages?.[0] || 'Applied';

  const application = await Application.create({
    applicantId: applicant._id,
    jobId: job._id,
    resumeUrl: file.filename,
    resumeOriginalName: file.originalname,
    resumeMimeType: file.mimetype,
    resumeSize: file.size,
    coverLetter: coverLetter?.trim() || '',
    status: initialStatus,
    tags: parseTags(tags),
  });

  const admin = await resolveDemoAdmin();
  await ApplicationHistory.create({
    applicationId: application._id,
    fromStatus: null,
    toStatus: initialStatus,
    changedBy: admin._id,
    note: 'Application submitted via careers portal',
  });

  console.log(
    `[Email Simulation] Confirmation email queued for ${applicant.email} (${job.title})`
  );

  const populated = await Application.findById(application._id)
    .populate('applicantId', 'name email phone createdAt updatedAt')
    .populate('jobId', 'title department employmentType location isActive stages');

  return serializeApplication(populated);
}

export async function listApplications({
  search = '',
  status = '',
  jobId = '',
  tag = '',
  page = 1,
  limit = 10,
  sortOrder = 'desc',
} = {}) {
  const parsedPage = Math.max(1, Number(page) || 1);
  const parsedLimit = Math.min(100, Math.max(1, Number(limit) || 10));
  const filter = {};

  if (status && status.trim()) {
    filter.status = status.trim();
  }

  if (jobId && jobId.trim()) {
    filter.jobId = jobId.trim();
  }

  if (tag && tag.trim()) {
    filter.tags = tag.trim();
  }

  if (search && search.trim()) {
    const regex = new RegExp(escapeRegex(search.trim()), 'i');
    const matchingApplicants = await Applicant.find({
      $or: [{ name: regex }, { email: regex }, { phone: regex }],
    })
      .select('_id')
      .lean();

    const applicantIds = matchingApplicants.map((a) => a._id);
    if (applicantIds.length === 0) {
      return {
        applications: [],
        pagination: {
          total: 0,
          page: parsedPage,
          limit: parsedLimit,
          totalPages: 0,
        },
      };
    }

    filter.applicantId = { $in: applicantIds };
  }

  const sortDirection = sortOrder === 'asc' ? 1 : -1;

  const [total, rows] = await Promise.all([
    Application.countDocuments(filter),
    Application.find(filter)
      .sort({ createdAt: sortDirection })
      .skip((parsedPage - 1) * parsedLimit)
      .limit(parsedLimit)
      .populate('applicantId', 'name email phone createdAt updatedAt')
      .populate('jobId', 'title department employmentType location isActive stages'),
  ]);

  return {
    applications: rows.map(serializeApplication),
    pagination: {
      total,
      page: parsedPage,
      limit: parsedLimit,
      totalPages: total === 0 ? 0 : Math.ceil(total / parsedLimit),
    },
  };
}

export async function getApplicationById(id) {
  const application = await Application.findById(id)
    .populate('applicantId', 'name email phone createdAt updatedAt')
    .populate('jobId', 'title department employmentType location isActive stages');

  if (!application) {
    throw new ApiError(404, 'Application not found');
  }

  const [history, notes] = await Promise.all([
    ApplicationHistory.find({ applicationId: id })
      .populate('changedBy', 'name email role')
      .sort({ createdAt: -1 })
      .lean(),
    Note.find({ applicationId: id })
      .populate('adminId', 'name email role')
      .sort({ createdAt: -1 })
      .lean(),
  ]);

  return {
    ...serializeApplication(application),
    history,
    notes,
  };
}

export async function updateApplicationStatus(
  id,
  { status, note = '', adminId = null }
) {
  const application = await Application.findById(id)
    .populate('applicantId', 'name email phone')
    .populate('jobId', 'title department stages');

  if (!application) {
    throw new ApiError(404, 'Application not found');
  }

  const targetStatus = status.trim();
  const validStages = application.jobId?.stages || [];

  if (!validStages.includes(targetStatus)) {
    throw new ApiError(
      400,
      `Invalid stage "${targetStatus}" for job "${application.jobId?.title}". Allowed stages: ${validStages.join(', ')}`
    );
  }

  if (application.status === targetStatus) {
    throw new ApiError(
      400,
      `Application is already in the "${targetStatus}" stage.`
    );
  }

  const previousStatus = application.status;
  application.status = targetStatus;
  await application.save();

  const admin = await resolveDemoAdmin(adminId);
  const historyEntry = await ApplicationHistory.create({
    applicationId: application._id,
    fromStatus: previousStatus,
    toStatus: targetStatus,
    changedBy: admin._id,
    note: note?.trim() || '',
  });

  const populatedHistory = await ApplicationHistory.findById(historyEntry._id)
    .populate('changedBy', 'name email role')
    .lean();

  console.log(
    `[Email Simulation] Stage update notification would be sent to ${application.applicantId?.email}: "${previousStatus}" -> "${targetStatus}"`
  );

  const updatedDetail = await getApplicationById(id);
  return {
    application: updatedDetail,
    historyEntry: populatedHistory,
  };
}

export async function updateApplicationTags(id, tags) {
  const application = await Application.findById(id);
  if (!application) {
    throw new ApiError(404, 'Application not found');
  }

  application.tags = parseTags(tags);
  await application.save();

  return getApplicationById(id);
}

export async function listApplicationNotes(applicationId) {
  const exists = await Application.exists({ _id: applicationId });
  if (!exists) {
    throw new ApiError(404, 'Application not found');
  }

  return Note.find({ applicationId })
    .populate('adminId', 'name email role')
    .sort({ createdAt: -1 })
    .lean();
}

export async function addApplicationNote(
  applicationId,
  { content, adminId = null }
) {
  const exists = await Application.exists({ _id: applicationId });
  if (!exists) {
    throw new ApiError(404, 'Application not found');
  }

  const admin = await resolveDemoAdmin(adminId);
  const note = await Note.create({
    applicationId,
    adminId: admin._id,
    content: content.trim(),
  });

  return Note.findById(note._id)
    .populate('adminId', 'name email role')
    .lean();
}

export async function deleteApplication(id) {
  const application = await Application.findById(id);
  if (!application) {
    throw new ApiError(404, 'Application not found');
  }

  const fileName = path.basename(application.resumeUrl || '');
  if (fileName) {
    const filePath = path.join(UPLOADS_DIR, fileName);
    if (fs.existsSync(filePath)) {
      fs.unlinkSync(filePath);
    }
  }

  await Promise.all([
    ApplicationHistory.deleteMany({ applicationId: id }),
    Note.deleteMany({ applicationId: id }),
    application.deleteOne(),
  ]);

  return { id };
}

export async function getApplicationResumeFile(id) {
  const application = await Application.findById(id).lean();
  if (!application) {
    throw new ApiError(404, 'Application not found');
  }

  const safeFileName = path.basename(application.resumeUrl || '');
  if (!safeFileName) {
    throw new ApiError(404, 'Resume file reference is missing.');
  }

  const filePath = path.resolve(UPLOADS_DIR, safeFileName);
  if (!filePath.startsWith(UPLOADS_DIR) || !fs.existsSync(filePath)) {
    throw new ApiError(
      404,
      'Resume file could not be found on the server storage.'
    );
  }

  return {
    filePath,
    originalName: application.resumeOriginalName || safeFileName,
    mimeType: application.resumeMimeType || 'application/octet-stream',
    size: application.resumeSize || 0,
  };
}
