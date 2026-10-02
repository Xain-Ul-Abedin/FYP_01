import mongoose, { Schema, Document, Model } from 'mongoose';

export interface ISquad extends Document {
  name: string;
  tagline: string;
  university: string;
  department: string;
  leaderId: string;
  leaderName: string;
  membersCount: number;
  maxMembers: number;
  weeklyTargetHours: number;
  completedHoursThisWeek: number;
  totalSparksEarned: number;
  rank: number;
  isPrivate: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const SquadSchema: Schema<ISquad> = new Schema(
  {
    name: {
      type: String,
      required: [true, 'Squad name is required'],
      trim: true,
    },
    tagline: {
      type: String,
      default: 'Collaborative academic velocity and milestone focus',
    },
    university: {
      type: String,
      required: true,
    },
    department: {
      type: String,
      default: 'Software Engineering',
    },
    leaderId: {
      type: String,
      required: true,
    },
    leaderName: {
      type: String,
      required: true,
    },
    membersCount: {
      type: Number,
      default: 1,
      min: 1,
    },
    maxMembers: {
      type: Number,
      default: 8,
    },
    weeklyTargetHours: {
      type: Number,
      default: 40,
    },
    completedHoursThisWeek: {
      type: Number,
      default: 0,
    },
    totalSparksEarned: {
      type: Number,
      default: 0,
    },
    rank: {
      type: Number,
      default: 99,
    },
    isPrivate: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
  }
);

export const Squad: Model<ISquad> =
  mongoose.models.Squad || mongoose.model<ISquad>('Squad', SquadSchema);

export default Squad;
