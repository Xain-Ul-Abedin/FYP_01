export interface AvatarAssetDTO {
  id: string;
  title: string;
  category: 'skin' | 'hair' | 'eyes' | 'brows' | 'mouth' | 'facial_hair' | 'glasses' | 'outfit' | 'bg';
  assetKey: string;
  sparksCost: number;
  isDefaultUnlocked: boolean;
  isPaywallExclusive: boolean;
  forGender: 'all' | 'male' | 'female';
  rarity: 'common' | 'rare' | 'epic' | 'legendary';
  equipCount: number;
  createdAt: string;
}

let avatarAssetsStore: AvatarAssetDTO[] = [
  // Hair
  { id: 'male_slick_flick', title: 'Slick Flick', category: 'hair', assetKey: 'male_slick_flick', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 420, createdAt: '2026-09-01' },
  { id: 'male_afro_curly', title: 'Curly Afro', category: 'hair', assetKey: 'male_afro_curly', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 380, createdAt: '2026-09-01' },
  { id: 'male_side_part', title: 'Neat Side Part', category: 'hair', assetKey: 'male_side_part', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 290, createdAt: '2026-09-01' },
  { id: 'female_long_wave', title: 'Long Waves', category: 'hair', assetKey: 'female_long_wave', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'female', rarity: 'common', equipCount: 510, createdAt: '2026-09-01' },
  { id: 'female_long_locks', title: 'Cascading Locks', category: 'hair', assetKey: 'female_long_locks', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'female', rarity: 'common', equipCount: 340, createdAt: '2026-09-01' },

  // Facial Hair (Male)
  { id: 'classic_mustache', title: 'Chevron Stache', category: 'facial_hair', assetKey: 'classic_mustache', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 160, createdAt: '2026-09-01' },
  { id: 'goatee', title: 'Artist Goatee', category: 'facial_hair', assetKey: 'goatee', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 190, createdAt: '2026-09-01' },
  { id: 'short_beard', title: 'Boxed Beard', category: 'facial_hair', assetKey: 'short_beard', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'male', rarity: 'common', equipCount: 220, createdAt: '2026-09-01' },

  // Glasses
  { id: 'glasses_round_retro', title: 'Retro Round Frames', category: 'glasses', assetKey: 'glasses_round_retro', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'all', rarity: 'common', equipCount: 460, createdAt: '2026-09-01' },
  { id: 'glasses_thick_square', title: 'Square Acetate Frames', category: 'glasses', assetKey: 'glasses_thick_square', sparksCost: 120, isDefaultUnlocked: false, isPaywallExclusive: false, forGender: 'all', rarity: 'rare', equipCount: 280, createdAt: '2026-09-10' },

  // Outfits
  { id: 'outfit_polo_cyan', title: 'Cyan Polo', category: 'outfit', assetKey: 'outfit_polo_cyan', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'all', rarity: 'common', equipCount: 410, createdAt: '2026-09-01' },
  { id: 'outfit_striped_jersey', title: 'Striped Crimson Jersey', category: 'outfit', assetKey: 'outfit_striped_jersey', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'all', rarity: 'common', equipCount: 390, createdAt: '2026-09-01' },
  { id: 'outfit_polka_turquoise', title: 'Turquoise Polka Dot Top', category: 'outfit', assetKey: 'outfit_polka_turquoise', sparksCost: 100, isDefaultUnlocked: false, isPaywallExclusive: false, forGender: 'all', rarity: 'rare', equipCount: 210, createdAt: '2026-09-12' },
  { id: 'outfit_varsity_matcha', title: 'Matcha Varsity Jacket', category: 'outfit', assetKey: 'outfit_varsity_matcha', sparksCost: 150, isDefaultUnlocked: false, isPaywallExclusive: false, forGender: 'all', rarity: 'epic', equipCount: 420, createdAt: '2026-09-18' },
  { id: 'outfit_hoodie_purple', title: 'Lavender Focus Hoodie', category: 'outfit', assetKey: 'outfit_hoodie_purple', sparksCost: 0, isDefaultUnlocked: true, isPaywallExclusive: false, forGender: 'all', rarity: 'common', equipCount: 330, createdAt: '2026-09-01' },
];

export class AvatarService {
  static async getAllAssets(params?: {
    category?: string;
    rarity?: string;
    gender?: string;
    search?: string;
  }): Promise<AvatarAssetDTO[]> {
    let list = [...avatarAssetsStore];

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

  static async createAsset(data: Partial<AvatarAssetDTO>): Promise<AvatarAssetDTO> {
    const newAsset: AvatarAssetDTO = {
      id: data.id || `asset_${Date.now()}`,
      title: data.title || 'New Avatar Asset',
      category: data.category || 'outfit',
      assetKey: data.assetKey || 'custom_key',
      sparksCost: data.sparksCost ?? 0,
      isDefaultUnlocked: data.isDefaultUnlocked ?? true,
      isPaywallExclusive: data.isPaywallExclusive ?? false,
      forGender: data.forGender || 'all',
      rarity: data.rarity || 'common',
      equipCount: 0,
      createdAt: new Date().toISOString().split('T')[0],
    };

    avatarAssetsStore.unshift(newAsset);
    return newAsset;
  }

  static async updateAsset(
    id: string,
    updates: Partial<AvatarAssetDTO>
  ): Promise<AvatarAssetDTO | null> {
    const idx = avatarAssetsStore.findIndex((a) => a.id === id);
    if (idx === -1) return null;

    avatarAssetsStore[idx] = {
      ...avatarAssetsStore[idx],
      ...updates,
    };

    return avatarAssetsStore[idx];
  }

  static async deleteAsset(id: string): Promise<boolean> {
    const initialLen = avatarAssetsStore.length;
    avatarAssetsStore = avatarAssetsStore.filter((a) => a.id !== id);
    return avatarAssetsStore.length < initialLen;
  }
}
