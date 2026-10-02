import { connectToDatabase } from '@/lib/db';
import StoreItem from '@/models/StoreItem';

export interface StoreItemDTO {
  id: string;
  title: string;
  subtitle: string;
  category: 'boosters' | 'themes' | 'badges' | 'perks' | 'avatar';
  sparksCost: number;
  iconType: string;
  description: string;
  perks: string[];
  isAvailable: boolean;
  isPaywallExclusive: boolean;
  salesCount: number;
  createdAt: string;
}

let memoryStoreItems: StoreItemDTO[] = [
  {
    id: 'booster_shield',
    title: 'Streak Freeze Shield',
    subtitle: '1-Day Grace Protection',
    category: 'boosters',
    sparksCost: 50,
    iconType: 'shield',
    description: 'Guarantees that your daily streak is protected if an academic sprint is missed.',
    perks: ['Preserves active momentum', 'Automatic trigger on midnight cutoff'],
    isAvailable: true,
    isPaywallExclusive: false,
    salesCount: 1420,
    createdAt: '2026-09-01',
  },
  {
    id: 'booster_2x_sparks',
    title: 'Double Sparks Elixir',
    subtitle: '24-Hour 2x Multiplier',
    category: 'boosters',
    sparksCost: 80,
    iconType: 'elixir',
    description: 'Doubles all Sparks earned from Pomodoro focus sessions and completed habits.',
    perks: ['2x Sparks on all 25m/50m timers', 'Stackable with squad milestones'],
    isAvailable: true,
    isPaywallExclusive: false,
    salesCount: 890,
    createdAt: '2026-09-05',
  },
  {
    id: 'theme_matcha_noir',
    title: 'Matcha Noir Dark Theme',
    subtitle: 'High-Contrast Charcoal & Jade',
    category: 'themes',
    sparksCost: 150,
    iconType: 'palette',
    description: 'Exclusive soothing dark-mode aesthetic engineered for late night research sprints.',
    perks: ['OLED True Black elements', 'Soothing matcha jade highlights'],
    isAvailable: true,
    isPaywallExclusive: false,
    salesCount: 650,
    createdAt: '2026-09-10',
  },
  {
    id: 'badge_deans_crest',
    title: "Dean's Honor Crest",
    subtitle: 'Verified Academic Merit Badge',
    category: 'badges',
    sparksCost: 200,
    iconType: 'honor',
    description: 'Displays a prestigious botanical gold seal next to your student scholar profile.',
    perks: ['Featured in squad rankings', '+10% bonus squad influence'],
    isAvailable: true,
    isPaywallExclusive: false,
    salesCount: 310,
    createdAt: '2026-09-12',
  },
  {
    id: 'perk_cafe_voucher',
    title: 'Campus Cafe Voucher',
    subtitle: 'Free Matcha Green Tea / Latte',
    category: 'perks',
    sparksCost: 500,
    iconType: 'coffee',
    description: 'Real-world physical reward redeemable at participating campus cafeterias.',
    perks: ['Instant QR verification token', 'Single use coupon'],
    isAvailable: true,
    isPaywallExclusive: true,
    salesCount: 180,
    createdAt: '2026-09-15',
  },
  {
    id: 'outfit_varsity_matcha',
    title: 'Matcha Varsity Jacket',
    subtitle: 'Scholar Edition Vector Wear',
    category: 'avatar',
    sparksCost: 150,
    iconType: 'checkroom',
    description: 'Custom emerald green varsity jacket with dual-stripe details for your vector avatar.',
    perks: ['Equippable across all avatar studios', 'Exclusive scholar crest emblem'],
    isAvailable: true,
    isPaywallExclusive: false,
    salesCount: 420,
    createdAt: '2026-09-18',
  },
];

export class StoreService {
  private static async syncWithDb() {
    try {
      await connectToDatabase();
      const count = await StoreItem.countDocuments();
      if (count === 0) {
        for (const item of memoryStoreItems) {
          await StoreItem.create({
            title: item.title,
            description: item.description,
            sparksPrice: item.sparksCost,
            category: item.category,
            iconKey: item.iconType,
            badge: item.subtitle,
            isActive: item.isAvailable,
          });
        }
      }
    } catch {
      // Fallback
    }
  }

  static async getAllItems(params?: {
    category?: string;
    search?: string;
  }): Promise<StoreItemDTO[]> {
    await this.syncWithDb();

    let list = [...memoryStoreItems];

    if (params?.category && params.category !== 'All') {
      list = list.filter((item) => item.category === params.category);
    }

    if (params?.search) {
      const q = params.search.toLowerCase();
      list = list.filter(
        (item) =>
          item.title.toLowerCase().includes(q) ||
          item.description.toLowerCase().includes(q)
      );
    }

    return list;
  }

  static async getItemById(id: string): Promise<StoreItemDTO | null> {
    await this.syncWithDb();
    return memoryStoreItems.find((i) => i.id === id) || null;
  }

  static async createItem(data: Partial<StoreItemDTO>): Promise<StoreItemDTO> {
    const newItem: StoreItemDTO = {
      id: data.id || `item_${Date.now()}`,
      title: data.title || 'New Store Perk',
      subtitle: data.subtitle || 'Special Student Booster',
      category: data.category || 'boosters',
      sparksCost: data.sparksCost ?? 100,
      iconType: data.iconType || 'bolt',
      description: data.description || 'Description of this academic store item.',
      perks: data.perks || ['Boosts academic productivity'],
      isAvailable: data.isAvailable ?? true,
      isPaywallExclusive: data.isPaywallExclusive ?? false,
      salesCount: 0,
      createdAt: new Date().toISOString().split('T')[0],
    };

    memoryStoreItems.unshift(newItem);

    try {
      await connectToDatabase();
      await StoreItem.create({
        title: newItem.title,
        description: newItem.description,
        sparksPrice: newItem.sparksCost,
        category: newItem.category,
        iconKey: newItem.iconType,
        badge: newItem.subtitle,
        isActive: newItem.isAvailable,
      });
    } catch {
      // Fallback
    }

    return newItem;
  }

  static async updateItem(
    id: string,
    updates: Partial<StoreItemDTO>
  ): Promise<StoreItemDTO | null> {
    const idx = memoryStoreItems.findIndex((i) => i.id === id);
    if (idx === -1) return null;

    memoryStoreItems[idx] = {
      ...memoryStoreItems[idx],
      ...updates,
    };

    try {
      await connectToDatabase();
      await StoreItem.findOneAndUpdate(
        { title: memoryStoreItems[idx].title },
        {
          description: memoryStoreItems[idx].description,
          sparksPrice: memoryStoreItems[idx].sparksCost,
          isActive: memoryStoreItems[idx].isAvailable,
        }
      );
    } catch {
      // Fallback
    }

    return memoryStoreItems[idx];
  }

  static async toggleAvailability(id: string): Promise<StoreItemDTO | null> {
    const item = await this.getItemById(id);
    if (!item) return null;

    return this.updateItem(id, { isAvailable: !item.isAvailable });
  }

  static async deleteItem(id: string): Promise<boolean> {
    const initialLen = memoryStoreItems.length;
    const target = memoryStoreItems.find((i) => i.id === id);
    memoryStoreItems = memoryStoreItems.filter((i) => i.id !== id);

    if (target) {
      try {
        await connectToDatabase();
        await StoreItem.findOneAndDelete({ title: target.title });
      } catch {
        // Fallback
      }
    }

    return memoryStoreItems.length < initialLen;
  }
}
