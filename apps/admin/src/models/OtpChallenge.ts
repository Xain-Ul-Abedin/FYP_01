import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IOtpChallenge extends Document {
  email: string;
  codeHash: string;
  purpose: 'registration' | 'login' | 'password_reset';
  attempts: number;
  isUsed: boolean;
  expiresAt: Date;
  createdAt: Date;
  updatedAt: Date;
}

const OtpChallengeSchema: Schema<IOtpChallenge> = new Schema(
  {
    email: {
      type: String,
      required: [true, 'Email is required'],
      lowercase: true,
      trim: true,
    },
    codeHash: {
      type: String,
      required: [true, 'Code hash is required'],
    },
    purpose: {
      type: String,
      enum: ['registration', 'login', 'password_reset'],
      default: 'registration',
    },
    attempts: {
      type: Number,
      default: 0,
      max: 5,
    },
    isUsed: {
      type: Boolean,
      default: false,
    },
    expiresAt: {
      type: Date,
      required: true,
      index: { expires: '10m' }, // Automatically prune expired challenges
    },
  },
  {
    timestamps: true,
  }
);

export const OtpChallenge: Model<IOtpChallenge> =
  mongoose.models.OtpChallenge || mongoose.model<IOtpChallenge>('OtpChallenge', OtpChallengeSchema);

export default OtpChallenge;
