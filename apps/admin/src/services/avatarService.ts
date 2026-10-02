import { connectToDatabase } from '@/lib/db';
import AvatarItem from '@/models/AvatarItem';
import { StudentService } from './studentService';

export interface AvatarAssetDTO {
  id: string;
  title: string;
  category: 'skin' | 'hair' | 'eyes' | 'brows' | 'mouth' | 'facial_hair' | 'glasses' | 'outfit' | 'accessories' | 'bg';
  assetKey: string;
  sparksCost: number;
  isDefaultUnlocked: boolean;
  isPaywallExclusive: boolean;
  forGender: 'all' | 'male' | 'female';
  rarity: 'common' | 'rare' | 'epic' | 'legendary';
  equipCount: number;
  createdAt: string;
}

let memoryAvatarAssets: AvatarAssetDTO[] = [
  // Hair Styles - Male
  { id: 'male_slick_flick', title: 'Slick Back Flick', category: 'hair', assetKey: 'male_slick_flick', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 1, createdAt: '2026-09-01' },
  { id: 'male_side_part', title: 'Executive Side Part', category: 'hair', assetKey: 'male_side_part', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 0, createdAt: '2026-09-01' },
  { id: 'male_afro_curly', title: 'Natural Textured Afro', category: 'hair', assetKey: 'male_afro_curly', sparksCost: 100, isDefaultUnlocked: false, isPaywallExclusive: false, forGender: 'male', rarity: 'rare', equipCount: 0, createdAt: '2026-09-01' },
  { id: 'male_buzz_fade', title: 'Sharp Buzz Fade', category: 'hair', assetKey: 'male_buzz_fade', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 0, createdAt: '2026-09-05' },

  // Hair Styles - Female
  { id: 'female_long_wave', title: 'Botanical Waves', category: 'hair', assetKey: 'female_long_wave', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'female', rarity: 'common', equipCount: 0, createdAt: '2026-09-01' },
  { id: 'female_high_ponytail', title: 'Braided High Ponytail', category: 'hair', assetKey: 'female_high_ponytail', sparksCost: 120, isDefaultUnlocked: false, isPaywallExclusive: false, forGender: 'female', rarity: 'rare', equipCount: 0, createdAt: '2026-09-02' },
  { id: 'female_ribbon_bob', title: 'Polka Ribbon Bob', category: 'hair', assetKey: 'female_ribbon_bob', sparksCost: 150, isDefaultUnlocked: false, isPaywallExclusive: false, forGender: 'female', rarity: 'epic', equipCount: 0, createdAt: '2026-09-03' },
  { id: 'female_pixie_cut', title: 'Modern Chic Pixie', category: 'hair', assetKey: 'female_pixie_cut', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'female', rarity: 'common', equipCount: 0, createdAt: '2026-09-04' },

  // Facial Hair (Male Only)
  { id: 'short_beard', title: 'Trimmed Executive Beard', category: 'facial_hair', assetKey: 'short_beard', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 1, createdAt: '2026-09-01' },
  { id: 'classic_mustache', title: 'Distinguished Chevron Stache', category: 'facial_hair', assetKey: 'classic_mustache', sparksCost: 80, isDefaultUnlocked: false, isPaywallExclusive: false, forGender: 'male', rarity: 'rare', equipCount: 0, createdAt: '2026-09-01' },
  { id: 'full_scholar_beard', title: 'Full Academic Beard', category: 'facial_hair', assetKey: 'full_scholar_beard', sparksCost: 150, isDefaultUnlocked: false, isPaywallExclusive: false, forGender: 'male', rarity: 'epic', equipCount: 0, createdAt: '2026-09-10' },

  // Spectacles & Eyewear
  { id: 'glasses_round_retro', title: 'Round Retro Wireframes', category: 'glasses', assetKey: 'glasses_round_retro', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'all', rarity: 'common', equipCount: 1, createdAt: '2026-09-01' },
  { id: 'glasses_thick_square', title: 'Square Architect Frames', category: 'glasses', assetKey: 'glasses_thick_square', sparksCost: 120, isDefaultUnlocked: false, isPaywallExclusive: false, forGender: 'all', rarity: 'rare', equipCount: 0, createdAt: '2026-09-10' },
  { id: 'glasses_aviator_dark', title: 'Midnight Aviator Shades', category: 'glasses', assetKey: 'glasses_aviator_dark', sparksCost: 200, isDefaultUnlocked: false, isPaywallExclusive: true, forGender: 'all', rarity: 'legendary', equipCount: 0, createdAt: '2026-09-15' },

  // Outfits
  { id: 'outfit_varsity_matcha', title: 'Matcha Varsity Jacket', category: 'outfit', assetKey: 'outfit_varsity_matcha', sparksCost: 150, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'all', rarity: 'epic', equipCount: 1, createdAt: '2026-09-01' },
  { id: 'outfit_oxford_blazer', title: 'Oxford Scholar Blazer', category: 'outfit', assetKey: 'outfit_oxford_blazer', sparksCost: 250, isDefaultUnlocked: false, isPaywallExclusive: true, forGender: 'all', rarity: 'legendary', equipCount: 0, createdAt: '2026-09-05' },
  { id: 'outfit_hoodie_purple', title: 'Lavender Focus Hoodie', category: 'outfit', assetKey: 'outfit_hoodie_purple', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'all', rarity: 'common', equipCount: 0, createdAt: '2026-09-01' },
  { id: 'outfit_polo_cyan', title: 'Electric Cyan Summer Polo', category: 'outfit', assetKey: 'outfit_polo_cyan', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'all', rarity: 'common', equipCount: 0, createdAt: '2026-09-01' },
  { id: 'outfit_tech_lab_coat', title: 'Cybernetics Lab Coat', category: 'outfit', assetKey: 'outfit_tech_lab_coat', sparksCost: 300, isDefaultUnlocked: false, isPaywallExclusive: true, forGender: 'all', rarity: 'legendary', equipCount: 0, createdAt: '2026-09-20' },
];

export class AvatarService {
  private static async syncWithDb() {
    try {
      await connectToDatabase();
      const count = await AvatarItem.countDocuments();
      if (count === 0) {
        for (const item of memoryAvatarAssets) {
          await AvatarItem.create({
            itemId: item.id,
            category: item.category,
            name: item.title,
            gender: item.forGender,
            sparksPrice: item.sparksCost,
            rarityTier: item.rarity,
            isDefaultUnlocked: item.isDefaultUnlocked,
            isExclusivePaywall: item.isPaywallExclusive,
          });
        }
      }
    } catch {
      // Fallback
    }
  }

  static async getAllAssets(params?: {
    category?: string;
    rarity?: string;
    gender?: string;
    search?: string;
  }): Promise<AvatarAssetDTO[]> {
    await this.syncWithDb();

    let list = [...memoryAvatarAssets];

    if (params?.category && params.category !== 'All') {
      list = list.filter((a) => a.category === params.category);
    }

    if (params?.rarity && params.rarity !== 'All') {
      list = list.filter((a) => a.rarity === params.rarity);
    }

    if (params?.gender && params.gender !== 'All') {
      list = list.filter((a) => a.forGender === params.gender || a.forGender === 'all');
    }

    if (params?.search) {
      const q = params.search.toLowerCase();
      list = list.filter(
        (a) => a.title.toLowerCase().includes(q) || a.id.toLowerCase().includes(q)
      );
    }

    return list;
  }

  static async getAssetById(id: string): Promise<AvatarAssetDTO | null> {
    await this.syncWithDb();
    return memoryAvatarAssets.find((a) => a.id === id) || null;
  }

  static async syncAvatarToStudent(studentId: string, avatarConfig: any): Promise<boolean> {
    const student = await StudentService.getStudentById(studentId);
    if (!student) return false;

    const styleKey = avatarConfig.hairStyle || student.avatarStyle;
    await StudentService.updateStudent(studentId, {
      avatarStyle: styleKey,
    });
    return true;
  }

  static async createAsset(data: Partial<AvatarAssetDTO>): Promise<AvatarAssetDTO> {
    const newAsset: AvatarAssetDTO = {
      id: data.id || `asset_${Date.now()}`,
      title: data.title || 'New Avatar Asset',
      category: data.category || 'outfit',
      assetKey: data.assetKey || `key_${Date.now()}`,
      sparksCost: data.sparksCost ?? 0,
      isDefaultUnlocked: data.isDefaultUnlocked ?? true,
      isPaywallExclusive: data.isPaywallExclusive ?? false,
      forGender: data.forGender || 'all',
      rarity: data.rarity || 'common',
      equipCount: 0,
      createdAt: new Date().toISOString().split('T')[0],
    };

    memoryAvatarAssets.unshift(newAsset);

    try {
      await connectToDatabase();
      await AvatarItem.create({
        itemId: newAsset.id,
        category: newAsset.category,
        name: newAsset.title,
        gender: newAsset.forGender,
        sparksPrice: newAsset.sparksCost,
        rarityTier: newAsset.rarity,
        isDefaultUnlocked: newAsset.isDefaultUnlocked,
        isExclusivePaywall: newAsset.isPaywallExclusive,
      });
    } catch {
      // Fallback
    }

    return newAsset;
  }

  static async updateAsset(
    id: string,
    updates: Partial<AvatarAssetDTO>
  ): Promise<AvatarAssetDTO | null> {
    const idx = memoryAvatarAssets.findIndex((a) => a.id === id);
    if (idx === -1) return null;

    memoryAvatarAssets[idx] = {
      ...memoryAvatarAssets[idx],
      ...updates,
    };

    try {
      await connectToDatabase();
      await AvatarItem.findOneAndUpdate(
        { itemId: memoryAvatarAssets[idx].id },
        {
          name: memoryAvatarAssets[idx].title,
          sparksPrice: memoryAvatarAssets[idx].sparksCost,
          rarityTier: memoryAvatarAssets[idx].rarity,
          isExclusivePaywall: memoryAvatarAssets[idx].isPaywallExclusive,
        }
      );
    } catch {
      // Fallback
    }

    return memoryAvatarAssets[idx];
  }

  static async deleteAsset(id: string): Promise<boolean> {
    const initialLen = memoryAvatarAssets.length;
    const target = memoryAvatarAssets.find((a) => a.id === id);
    memoryAvatarAssets = memoryAvatarAssets.filter((a) => a.id !== id);

    if (target) {
      try {
        await connectToDatabase();
        await AvatarItem.findOneAndDelete({ itemId: target.id });
      } catch {
        // Fallback
      }
    }

    return memoryAvatarAssets.length < initialLen;
  }
}
