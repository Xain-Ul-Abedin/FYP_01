import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IStoreItem extends Document {
  id: string;
  title: string;
  subtitle: string;
  category: 'boosters' | 'themes' | 'badges' | 'perks';
  sparksCost: number;
  iconType: string;
  description: string;
  perks: string[];
  isAvailable: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const StoreItemSchema: Schema<IStoreItem> = new Schema(
  {
    id: {
      type: String,
      required: true,
      unique: true,
    },
    title: {
      type: String,
      required: true,
    },
    subtitle: {
      type: String,
      required: true,
    },
    category: {
      type: String,
      enum: ['boosters', 'themes', 'badges', 'perks'],
      default: 'boosters',
    },
    sparksCost: {
      type: Number,
      required: true,
      min: 0,
    },
    iconType: {
      type: String,
      required: true,
    },
    description: {
      type: String,
      required: true,
    },
    perks: {
      type: [String],
      default: [],
    },
    isAvailable: {
      type: Boolean,
      default: true,
    },
  },
  {
    timestamps: true,
  }
);

export const StoreItem: Model<IStoreItem> =
  mongoose.models.StoreItem ||
  mongoose.model<IStoreItem>('StoreItem', StoreItemSchema);

export default StoreItem;
