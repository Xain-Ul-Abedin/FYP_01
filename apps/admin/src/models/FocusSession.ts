import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IFocusSession extends Document {
  studentProfileId?: string;
  sessionType: 'pomodoro' | 'deep_work' | 'quick_break' | 'long_break';
  durationMinutes: number;
  sparksEarned: number;
  xpEarned: number;
  completedAt: Date;
  notes?: string;
  createdAt: Date;
  updatedAt: Date;
}

const FocusSessionSchema: Schema<IFocusSession> = new Schema(
  {
    studentProfileId: {
      type: String,
      default: 'default-student',
      index: true,
    },
    sessionType: {
      type: String,
      enum: ['pomodoro', 'deep_work', 'quick_break', 'long_break'],
      default: 'pomodoro',
    },
    durationMinutes: {
      type: Number,
      required: true,
      min: 1,
      max: 300,
    },
    sparksEarned: {
      type: Number,
      default: 25,
      min: 0,
    },
    xpEarned: {
      type: Number,
      default: 50,
      min: 0,
    },
    completedAt: {
      type: Date,
      default: Date.now,
    },
    notes: {
      type: String,
      default: '',
    },
  },
  {
    timestamps: true,
  }
);

export const FocusSession: Model<IFocusSession> =
  mongoose.models.FocusSession || mongoose.model<IFocusSession>('FocusSession', FocusSessionSchema);

export default FocusSession;
