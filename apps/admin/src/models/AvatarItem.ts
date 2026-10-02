import mongoose, { Schema, Document, Model } from 'mongoose';

export interface IAvatarItem extends Document {
  id: string;
  title: string;
  category: 'gender' | 'skin' | 'hair' | 'eyes' | 'brows' | 'mouth' | 'facial_hair' | 'glasses' | 'outfit' | 'bg';
  assetKey: string;
  sparksCost: number;
  isDefaultUnlocked: boolean;
  isPaywallExclusive: boolean;
  forGender: 'all' | 'male' | 'female';
  rarity: 'common' | 'rare' | 'epic' | 'legendary';
  createdAt: Date;
  updatedAt: Date;
}

const AvatarItemSchema: Schema<IAvatarItem> = new Schema(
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
    category: {
      type: String,
      enum: ['gender', 'skin', 'hair', 'eyes', 'brows', 'mouth', 'facial_hair', 'glasses', 'outfit', 'bg'],
      required: true,
    },
    assetKey: {
      type: String,
      required: true,
    },
    sparksCost: {
      type: Number,
      default: 0,
      min: 0,
    },
    isDefaultUnlocked: {
      type: Boolean,
      default: true,
    },
    isPaywallExclusive: {
      type: Boolean,
      default: false,
    },
    forGender: {
      type: String,
      enum: ['all', 'male', 'female'],
      default: 'all',
    },
    rarity: {
      type: String,
      enum: ['common', 'rare', 'epic', 'legendary'],
      default: 'common',
    },
  },
  {
    timestamps: true,
  }
);

export const AvatarItem: Model<IAvatarItem> =
  mongoose.models.AvatarItem ||
  mongoose.model<IAvatarItem>('AvatarItem', AvatarItemSchema);

export default AvatarItem;
