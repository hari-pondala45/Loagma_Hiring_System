import mongoose from 'mongoose';

const applicationHistorySchema = new mongoose.Schema(
  {
    applicationId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Application',
      required: [true, 'Application reference is required'],
      index: true,
    },
    fromStatus: {
      type: String,
      trim: true,
      default: null,
    },
    toStatus: {
      type: String,
      required: [true, 'New status is required'],
      trim: true,
    },
    changedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Admin',
      required: [true, 'Admin reference is required'],
    },
    note: {
      type: String,
      trim: true,
      default: '',
      maxlength: [1000, 'Transition note cannot exceed 1000 characters'],
    },
  },
  {
    timestamps: { createdAt: true, updatedAt: false },
    versionKey: false,
  }
);

applicationHistorySchema.index({ applicationId: 1, createdAt: -1 });

export const ApplicationHistory = mongoose.model(
  'ApplicationHistory',
  applicationHistorySchema
);
