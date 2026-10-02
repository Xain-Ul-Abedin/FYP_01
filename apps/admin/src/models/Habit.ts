import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IHabit extends Document {
  studentProfileId?: string;
  title: string;
  category: string;
  targetDurationMinutes: number;
  isCompleted: boolean;
  streakCount: number;
  lastCompletedDate?: Date;
  createdAt: Date;
  updatedAt: Date;
}

const HabitSchema: Schema<IHabit> = new Schema(
  {
    studentProfileId: {
      type: String,
      default: 'default-student',
      index: true,
    },
    title: {
      type: String,
      required: [true, 'Habit title is required'],
      trim: true,
    },
    category: {
      type: String,
      required: [true, 'Category is required'],
      trim: true,
      default: 'Study',
    },
    targetDurationMinutes: {
      type: Number,
      default: 25,
      min: 5,
      max: 300,
    },
    isCompleted: {
      type: Boolean,
      default: false,
    },
    streakCount: {
      type: Number,
      default: 0,
      min: 0,
    },
    lastCompletedDate: {
      type: Date,
    },
  },
  {
    timestamps: true,
  }
);

export const Habit: Model<IHabit> =
  mongoose.models.Habit || mongoose.model<IHabit>('Habit', HabitSchema);

export default Habit;
