import mongoose from 'mongoose';

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

const applicantSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Applicant name is required'],
      trim: true,
      minlength: [2, 'Name must be at least 2 characters'],
      maxlength: [120, 'Name cannot exceed 120 characters'],
    },
    email: {
      type: String,
      required: [true, 'Applicant email is required'],
      lowercase: true,
      trim: true,
      unique: true,
      validate: {
        validator: (value) => EMAIL_REGEX.test(value),
        message: 'Please provide a valid email address',
      },
    },
    phone: {
      type: String,
      required: [true, 'Applicant phone number is required'],
      trim: true,
      minlength: [7, 'Phone number must be at least 7 characters'],
      maxlength: [30, 'Phone number cannot exceed 30 characters'],
    },
  },
  {
    timestamps: true,
    versionKey: false,
  }
);

applicantSchema.index({ name: 1 });
applicantSchema.index({ phone: 1 });

export const Applicant = mongoose.model('Applicant', applicantSchema);
