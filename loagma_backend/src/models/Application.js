import mongoose from 'mongoose';

const applicationSchema = new mongoose.Schema(
  {
    applicantId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Applicant',
      required: [true, 'Applicant reference is required'],
    },
    jobId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Job',
      required: [true, 'Job reference is required'],
    },
    resumeUrl: {
      type: String,
      required: [true, 'Resume file path is required'],
      trim: true,
    },
    resumeOriginalName: {
      type: String,
      trim: true,
      default: '',
    },
    resumeMimeType: {
      type: String,
      trim: true,
      default: 'application/pdf',
    },
    resumeSize: {
      type: Number,
      min: 0,
      default: 0,
    },
    coverLetter: {
      type: String,
      trim: true,
      default: '',
      maxlength: [8000, 'Cover letter cannot exceed 8000 characters'],
    },
    status: {
      type: String,
      required: [true, 'Application status is required'],
      trim: true,
      default: 'Applied',
    },
    tags: {
      type: [String],
      default: [],
    },
  },
  {
    timestamps: true,
    versionKey: false,
  }
);

// Prevent duplicate applications by the same applicant for the same job
applicationSchema.index({ applicantId: 1, jobId: 1 }, { unique: true });
applicationSchema.index({ status: 1 });
applicationSchema.index({ jobId: 1 });
applicationSchema.index({ applicantId: 1 });
applicationSchema.index({ createdAt: -1 });
applicationSchema.index({ tags: 1 });

export const Application = mongoose.model('Application', applicationSchema);
