import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IStoreItem extends Document {
  id: string;
  title: string;
  subtitle: string;
  category: 'boosters' | 'themes' | 'badges' | 'perks' | 'avatar';
  sparksCost: number;
  priceUsd: number;
  iconType: string;
  imageUrl?: string;
  description: string;
  perks: string[];
  isAvailable: boolean;
  isPaywallExclusive: boolean;
  stockQuantity: number;
  salesCount: number;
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
      enum: ['boosters', 'themes', 'badges', 'perks', 'avatar'],
      default: 'boosters',
    },
    sparksCost: {
      type: Number,
      required: true,
      min: 0,
    },
    priceUsd: {
      type: Number,
      default: 0,
    },
    iconType: {
      type: String,
      required: true,
    },
    imageUrl: {
      type: String,
      default: '',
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
    isPaywallExclusive: {
      type: Boolean,
      default: false,
    },
    stockQuantity: {
      type: Number,
      default: 999,
    },
    salesCount: {
      type: Number,
      default: 0,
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
