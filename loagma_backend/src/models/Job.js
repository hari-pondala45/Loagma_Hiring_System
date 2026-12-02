import mongoose from 'mongoose';

export const DEFAULT_HIRING_STAGES = [
  'Applied',
  'Reviewing',
  'Shortlisted',
  'Interview',
  'Hired',
  'Rejected',
];

const jobSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Job title is required'],
      trim: true,
      minlength: [2, 'Job title must be at least 2 characters'],
      maxlength: [140, 'Job title cannot exceed 140 characters'],
    },
    department: {
      type: String,
      trim: true,
      default: 'General',
      maxlength: [100, 'Department cannot exceed 100 characters'],
    },
    description: {
      type: String,
      trim: true,
      default: '',
      maxlength: [5000, 'Description cannot exceed 5000 characters'],
    },
    employmentType: {
      type: String,
      enum: {
        values: ['Full-time', 'Part-time', 'Contract', 'Internship'],
        message: '{VALUE} is not a valid employment type',
      },
      default: 'Full-time',
    },
    location: {
      type: String,
      trim: true,
      default: 'Remote',
      maxlength: [120, 'Location cannot exceed 120 characters'],
    },
    isActive: {
      type: Boolean,
      default: true,
    },
    stages: {
      type: [String],
      default: () => [...DEFAULT_HIRING_STAGES],
      validate: {
        validator: (arr) =>
          Array.isArray(arr) &&
          arr.length >= 2 &&
          arr.every((s) => typeof s === 'string' && s.trim().length > 0),
        message: 'A job must have at least 2 non-empty hiring stages',
      },
    },
  },
  {
    timestamps: true,
    versionKey: false,
  }
);

jobSchema.pre('save', function normalizeStages(next) {
  if (Array.isArray(this.stages)) {
    const seen = new Set();
    this.stages = this.stages
      .map((stage) => stage.trim())
      .filter((stage) => {
        if (!stage) return false;
        const key = stage.toLowerCase();
        if (seen.has(key)) return false;
        seen.add(key);
        return true;
      });
  }
  next();
});

jobSchema.index({ isActive: 1, createdAt: -1 });
jobSchema.index({ title: 1 });

export const Job = mongoose.model('Job', jobSchema);
