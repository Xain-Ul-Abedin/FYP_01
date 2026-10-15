import { connectToDatabase } from '@/lib/db';
import StoreItem from '@/models/StoreItem';
import { StudentService } from '@/services/studentService';
import { AuditService } from '@/services/auditService';

export interface StoreItemDTO {
  id: string;
  title: string;
  subtitle: string;
  category: 'boosters' | 'themes' | 'badges' | 'perks' | 'avatar' | 'pfps';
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
  createdAt: string;
}

let memoryStoreItems: StoreItemDTO[] = [
  // 1. Boosters
  {
    id: 'booster_shield',
    title: 'Streak Freeze Shield',
    subtitle: '1-Day Grace Protection',
    category: 'boosters',
    sparksCost: 50,
    priceUsd: 0.99,
    iconType: 'shield',
    imageUrl: '/images/elements/shield_booster.png',
    description: 'Guarantees that your daily streak is protected if an academic sprint is missed.',
    perks: ['Preserves active momentum', 'Automatic trigger on midnight cutoff'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 500,
    salesCount: 1420,
    createdAt: '2026-09-01',
  },
  {
    id: 'booster_2x_sparks',
    title: 'Double Sparks Elixir',
    subtitle: '24-Hour 2x Multiplier',
    category: 'boosters',
    sparksCost: 80,
    priceUsd: 1.49,
    iconType: 'elixir',
    imageUrl: '/images/elements/elixir_potion.png',
    description: 'Doubles all Sparks earned from Pomodoro focus sessions and completed habits.',
    perks: ['2x Sparks on all 25m/50m timers', 'Stackable with squad milestones'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 450,
    salesCount: 890,
    createdAt: '2026-09-05',
  },

  // 2. Glass Bubble PFP Avatars (Curated Pinterest Aesthetic)
  {
    id: 'pfp_emerald_sage',
    title: 'Emerald Sage Glass Bubble',
    subtitle: 'Botanical Scholar Edition',
    category: 'pfps',
    sparksCost: 150,
    priceUsd: 1.99,
    iconType: 'sparkles',
    imageUrl: '/avatars/pfp_emerald_sage.png',
    description: 'Luminous sage green glass sphere with organic dewdrop reflections.',
    perks: ['Equippable across mobile and web profile', 'Unlocks Emerald Scholar badge'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 999,
    salesCount: 420,
    createdAt: '2026-10-01',
  },
  {
    id: 'pfp_amethyst_dream',
    title: 'Amethyst Dream Sphere',
    subtitle: 'Lavender Starlight Edition',
    category: 'pfps',
    sparksCost: 200,
    priceUsd: 2.49,
    iconType: 'sparkles',
    imageUrl: '/avatars/pfp_amethyst_dream.png',
    description: 'Deep violet translucent glass sphere with twinkling starbursts.',
    perks: ['Equippable profile portrait', 'Night study aesthetic highlight'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 999,
    salesCount: 310,
    createdAt: '2026-10-01',
  },
  {
    id: 'pfp_amber_sol',
    title: 'Amber Sol Glass Bubble',
    subtitle: 'Golden Hour Solar Flare',
    category: 'pfps',
    sparksCost: 200,
    priceUsd: 2.49,
    iconType: 'sparkles',
    imageUrl: '/avatars/pfp_amber_sol.png',
    description: 'Warm honey-amber glass sphere with solar flare refractions.',
    perks: ['Equippable profile portrait', 'Warm study aura'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 999,
    salesCount: 260,
    createdAt: '2026-10-01',
  },
  {
    id: 'pfp_obsidian_noir',
    title: 'Obsidian Noir Titanium',
    subtitle: 'Deep Void Matcha Glow',
    category: 'pfps',
    sparksCost: 250,
    priceUsd: 2.99,
    iconType: 'sparkles',
    imageUrl: '/avatars/pfp_obsidian_noir.png',
    description: 'Matte dark titanium sphere with neon matcha green highlight ring.',
    perks: ['Equippable profile portrait', 'OLED high-contrast aesthetic'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 999,
    salesCount: 580,
    createdAt: '2026-10-01',
  },
  {
    id: 'pfp_golden_monarch',
    title: '24K Golden Monarch',
    subtitle: 'Prestige Royal Crown Sphere',
    category: 'pfps',
    sparksCost: 400,
    priceUsd: 3.99,
    iconType: 'crown',
    imageUrl: '/avatars/pfp_golden_monarch.png',
    description: 'Pure 24K mirror-polished gold sphere crowned with an imperial diadem.',
    perks: ['Equippable profile portrait', 'Gold leader aura in squads'],
    isAvailable: true,
    isPaywallExclusive: true,
    stockQuantity: 100,
    salesCount: 140,
    createdAt: '2026-10-01',
  },
  {
    id: 'pfp_cat_celestial',
    title: 'Celestial Cat Sphere',
    subtitle: 'Sleepy Study Companion',
    category: 'pfps',
    sparksCost: 300,
    priceUsd: 2.99,
    iconType: 'sparkles',
    imageUrl: '/avatars/pfp_cat_celestial.png',
    description: 'Cozy lilac glass bubble featuring a sleeping cat companion perched on top.',
    perks: ['Equippable profile portrait', 'Animated purr effect on tap'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 999,
    salesCount: 780,
    createdAt: '2026-10-01',
  },
  {
    id: 'pfp_matcha_scholar',
    title: 'Matcha Scholar Specs',
    subtitle: 'Intellectual Glass Bubble',
    category: 'pfps',
    sparksCost: 200,
    priceUsd: 1.99,
    iconType: 'sparkles',
    imageUrl: '/avatars/pfp_matcha_scholar.png',
    description: 'Clean matcha-tinted glass sphere equipped with round study spectacles.',
    perks: ['Equippable profile portrait', 'Academic badge integration'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 999,
    salesCount: 390,
    createdAt: '2026-10-01',
  },
  {
    id: 'pfp_glacier_frost',
    title: 'Glacier Frost Crystal',
    subtitle: 'Sub-Zero Focus Bubble',
    category: 'pfps',
    sparksCost: 250,
    priceUsd: 2.49,
    iconType: 'sparkles',
    imageUrl: '/avatars/pfp_glacier_frost.png',
    description: 'Ice crystal azure glass sphere with crystalline frost highlights.',
    perks: ['Equippable profile portrait', 'Cool focus state'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 999,
    salesCount: 340,
    createdAt: '2026-10-01',
  },
  {
    id: 'pfp_galaxy_nebula',
    title: 'Galaxy Nebula Orbit',
    subtitle: 'Cosmic Stardust Sphere',
    category: 'pfps',
    sparksCost: 350,
    priceUsd: 3.49,
    iconType: 'sparkles',
    imageUrl: '/avatars/pfp_galaxy_nebula.png',
    description: 'Deep cosmic sphere infused with glowing stardust constellations.',
    perks: ['Equippable profile portrait', 'Constellation aura'],
    isAvailable: true,
    isPaywallExclusive: true,
    stockQuantity: 150,
    salesCount: 220,
    createdAt: '2026-10-01',
  },

  // 3. Themes & Badges
  {
    id: 'theme_matcha_noir',
    title: 'Matcha Noir Dark Theme',
    subtitle: 'High-Contrast Charcoal & Jade',
    category: 'themes',
    sparksCost: 150,
    priceUsd: 2.99,
    iconType: 'palette',
    imageUrl: '/images/elements/theme_sage.png',
    description: 'Exclusive soothing dark-mode aesthetic engineered for late night research sprints.',
    perks: ['OLED True Black elements', 'Soothing matcha jade highlights'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 999,
    salesCount: 650,
    createdAt: '2026-09-10',
  },
  {
    id: 'badge_deans_crest',
    title: "Dean's Honor Crest",
    subtitle: 'Verified Academic Merit Badge',
    category: 'badges',
    sparksCost: 200,
    priceUsd: 3.99,
    iconType: 'honor',
    imageUrl: '/images/elements/honor_crest.png',
    description: 'Displays a prestigious botanical gold seal next to your student scholar profile.',
    perks: ['Featured in squad rankings', '+10% bonus squad influence'],
    isAvailable: true,
    isPaywallExclusive: false,
    stockQuantity: 200,
    salesCount: 310,
    createdAt: '2026-09-12',
  },
  {
    id: 'perk_cafe_voucher',
    title: 'Campus Cafe Voucher',
    subtitle: 'Free Matcha Green Tea / Latte',
    category: 'perks',
    sparksCost: 500,
    priceUsd: 4.99,
    iconType: 'coffee',
    imageUrl: '/images/elements/cafe_voucher.png',
    description: 'Real-world physical reward redeemable at participating campus cafeterias.',
    perks: ['Instant QR verification token', 'Single use coupon'],
    isAvailable: true,
    isPaywallExclusive: true,
    stockQuantity: 50,
    salesCount: 180,
    createdAt: '2026-09-15',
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
            id: item.id,
            title: item.title,
            subtitle: item.subtitle,
            description: item.description,
            sparksCost: item.sparksCost,
            priceUsd: item.priceUsd,
            category: item.category,
            iconType: item.iconType,
            imageUrl: item.imageUrl,
            perks: item.perks,
            isAvailable: item.isAvailable,
            isPaywallExclusive: item.isPaywallExclusive,
            stockQuantity: item.stockQuantity,
            salesCount: item.salesCount,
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

  static async purchaseItem(
    itemId: string,
    studentId: string,
    paymentMethod: 'sparks' | 'card' | 'wallet'
  ): Promise<{ success: boolean; message: string; data?: any }> {
    const item = await this.getItemById(itemId);
    if (!item) {
      return { success: false, message: 'Store item not found' };
    }
    if (!item.isAvailable || item.stockQuantity <= 0) {
      return { success: false, message: 'Item is currently out of stock or unavailable' };
    }

    const student = await StudentService.getStudentById(studentId) || await StudentService.getPrimaryStudent();
    if (!student) {
      return { success: false, message: 'Student profile not found' };
    }

    if (paymentMethod === 'sparks') {
      if (student.sparksBalance < item.sparksCost) {
        return {
          success: false,
          message: `Insufficient Sparks balance. Required: ${item.sparksCost}, Available: ${student.sparksBalance}`,
        };
      }
      // Deduct Sparks
      await StudentService.adjustSparks(student.id, -item.sparksCost, `Purchased ${item.title}`);
    }

    // Handle PFP Unlock vs Regular Inventory Item
    if (item.category === 'pfps') {
      await StudentService.unlockPfp(student.id, item.id);
    } else if (item.id === 'booster_shield') {
      await StudentService.adjustStreak(student.id, student.currentStreak, student.streakShields + 1);
    }

    // Increment sales count
    await this.updateItem(item.id, {
      salesCount: item.salesCount + 1,
      stockQuantity: Math.max(0, item.stockQuantity - 1),
    });

    // Record audit log
    await AuditService.createLog({
      action: 'STORE_PURCHASE',
      actor: student.name,
      target: item.title,
      severity: 'INFO',
      details: `Purchased via ${paymentMethod} (Cost: ${paymentMethod === 'sparks' ? item.sparksCost + ' Sparks' : '$' + item.priceUsd})`,
    });

    const updatedStudent = await StudentService.getStudentById(student.id);

    return {
      success: true,
      message: `Successfully acquired ${item.title}!`,
      data: {
        item,
        student: updatedStudent,
      },
    };
  }

  static async createItem(data: Partial<StoreItemDTO>): Promise<StoreItemDTO> {
    const newItem: StoreItemDTO = {
      id: data.id || `item_${Date.now()}`,
      title: data.title || 'New Store Perk',
      subtitle: data.subtitle || 'Special Student Booster',
      category: data.category || 'boosters',
      sparksCost: data.sparksCost ?? 100,
      priceUsd: data.priceUsd ?? 0.99,
      iconType: data.iconType || 'bolt',
      imageUrl: data.imageUrl || '',
      description: data.description || 'Description of this academic store item.',
      perks: data.perks || ['Boosts academic productivity'],
      isAvailable: data.isAvailable ?? true,
      isPaywallExclusive: data.isPaywallExclusive ?? false,
      stockQuantity: data.stockQuantity ?? 100,
      salesCount: 0,
      createdAt: new Date().toISOString().split('T')[0],
    };

    memoryStoreItems.unshift(newItem);

    try {
      await connectToDatabase();
      await StoreItem.create({
        id: newItem.id,
        title: newItem.title,
        subtitle: newItem.subtitle,
        description: newItem.description,
        sparksCost: newItem.sparksCost,
        priceUsd: newItem.priceUsd,
        category: newItem.category,
        iconType: newItem.iconType,
        imageUrl: newItem.imageUrl,
        perks: newItem.perks,
        isAvailable: newItem.isAvailable,
        isPaywallExclusive: newItem.isPaywallExclusive,
        stockQuantity: newItem.stockQuantity,
        salesCount: 0,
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
        { id: memoryStoreItems[idx].id },
        {
          title: memoryStoreItems[idx].title,
          subtitle: memoryStoreItems[idx].subtitle,
          description: memoryStoreItems[idx].description,
          sparksCost: memoryStoreItems[idx].sparksCost,
          priceUsd: memoryStoreItems[idx].priceUsd,
          imageUrl: memoryStoreItems[idx].imageUrl,
          perks: memoryStoreItems[idx].perks,
          isAvailable: memoryStoreItems[idx].isAvailable,
          isPaywallExclusive: memoryStoreItems[idx].isPaywallExclusive,
          stockQuantity: memoryStoreItems[idx].stockQuantity,
          salesCount: memoryStoreItems[idx].salesCount,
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
        await StoreItem.findOneAndDelete({ id: target.id });
      } catch {
        // Fallback
      }
    }

    return memoryStoreItems.length < initialLen;
  }
}
