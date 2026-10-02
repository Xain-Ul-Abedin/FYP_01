import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IStudentProfile extends Document {
  name: string;
  rollNo: string;
  university: string;
  major: string;
  academicYear: string;
  avatarUrl?: string;
  sparksBalance: number;
  currentStreak: number;
  longestStreak: number;
  attendanceDeficitCount: number;
  createdAt: Date;
  updatedAt: Date;
}

const StudentProfileSchema: Schema<IStudentProfile> = new Schema(
  {
    name: {
      type: String,
      required: [true, 'Student full name is required'],
      trim: true,
    },
    rollNo: {
      type: String,
      required: [true, 'Student roll number is required'],
      unique: true,
      trim: true,
      uppercase: true,
    },
    university: {
      type: String,
      required: [true, 'University name is required'],
      trim: true,
    },
    major: {
      type: String,
      required: [true, 'Academic major is required'],
      trim: true,
    },
    academicYear: {
      type: String,
      default: '2024-2028',
    },
    avatarUrl: {
      type: String,
      default: '',
    },
    sparksBalance: {
      type: Number,
      default: 100,
      min: 0,
    },
    currentStreak: {
      type: Number,
      default: 1,
      min: 0,
    },
    longestStreak: {
      type: Number,
      default: 1,
      min: 0,
    },
    attendanceDeficitCount: {
      type: Number,
      default: 0,
      min: 0,
    },
  },
  {
    timestamps: true,
  }
);

export const StudentProfile: Model<IStudentProfile> =
  mongoose.models.StudentProfile || mongoose.model<IStudentProfile>('StudentProfile', StudentProfileSchema);

export default StudentProfile;
