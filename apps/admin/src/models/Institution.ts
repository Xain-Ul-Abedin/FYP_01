import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IInstitution extends Document {
  code: string;
  name: string;
  campusCity: string;
  domain: string;
  departments: string[];
  enrolledStudentsCount: number;
  maxCapacity: number;
  status: 'active' | 'pending' | 'suspended';
  contactEmail: string;
  createdAt: Date;
  updatedAt: Date;
}

const InstitutionSchema: Schema<IInstitution> = new Schema(
  {
    code: {
      type: String,
      required: [true, 'Institution code is required'],
      unique: true,
      trim: true,
      uppercase: true,
    },
    name: {
      type: String,
      required: [true, 'Institution name is required'],
      trim: true,
    },
    campusCity: {
      type: String,
      required: [true, 'Campus city is required'],
      default: 'Lahore',
    },
    domain: {
      type: String,
      required: [true, 'Institutional email domain is required'],
      lowercase: true,
      trim: true,
    },
    departments: {
      type: [String],
      default: ['Software Engineering', 'Computer Science', 'Artificial Intelligence', 'Data Science', 'Electrical Engineering'],
    },
    enrolledStudentsCount: {
      type: Number,
      default: 0,
      min: 0,
    },
    maxCapacity: {
      type: Number,
      default: 5000,
      min: 0,
    },
    status: {
      type: String,
      enum: ['active', 'pending', 'suspended'],
      default: 'active',
    },
    contactEmail: {
      type: String,
      default: 'admin@syncra.edu',
    },
  },
  {
    timestamps: true,
  }
);

export const Institution: Model<IInstitution> =
  mongoose.models.Institution ||
  mongoose.model<IInstitution>('Institution', InstitutionSchema);

export default Institution;
