import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IStudentProfile extends Document {
  name: string;
  rollNo: string;
  university: string;
  major: string;
  academicYear: string;
  gender?: string;
  phoneNumber?: string;
  dob?: string;
  bio?: string;
  avatarUrl?: string;
  avatarMode?: 'vector' | 'pfp' | 'custom';
  selectedPfp?: string;
  avatarConfig?: string;
  unlockedPfps?: string[];
  inventory?: string[];
  sparksBalance: number;
  currentStreak: number;
  longestStreak: number;
  streakShields: number;
  isPro: boolean;
  isVerified: boolean;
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
    gender: {
      type: String,
      default: 'Male',
    },
    phoneNumber: {
      type: String,
      default: '',
    },
    dob: {
      type: String,
      default: '',
    },
    bio: {
      type: String,
      default: '',
    },
    avatarUrl: {
      type: String,
      default: '',
    },
    avatarMode: {
      type: String,
      enum: ['vector', 'pfp', 'custom'],
      default: 'pfp',
    },
    selectedPfp: {
      type: String,
      default: 'pfp_glass_bubble_01',
    },
    avatarConfig: {
      type: String,
      default: JSON.stringify({
        gender: 'male',
        skinTone: '#F0C49F',
        hairStyle: 'male_slick_flick',
        hairColor: '#2C1D11',
        facialHair: 'short_beard',
        glasses: 'glasses_round_retro',
        outfit: 'outfit_varsity_matcha',
        expression: 'smile',
        bgDiscColor: '#E8F2D8',
      }),
    },
    unlockedPfps: {
      type: [String],
      default: [
        'pfp_glass_bubble_01',
        'pfp_glass_bubble_02',
        'pfp_glass_bubble_03',
        'pfp_glass_bubble_04',
        'pfp_glass_bubble_05',
      ],
    },
    inventory: {
      type: [String],
      default: ['shield_booster'],
    },
    sparksBalance: {
      type: Number,
      default: 250,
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
    streakShields: {
      type: Number,
      default: 1,
      min: 0,
    },
    isPro: {
      type: Boolean,
      default: false,
    },
    isVerified: {
      type: Boolean,
      default: true,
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
  mongoose.models.StudentProfile ||
  mongoose.model<IStudentProfile>('StudentProfile', StudentProfileSchema);

export default StudentProfile;
