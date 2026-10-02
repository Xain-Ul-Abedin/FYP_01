import { connectToDatabase } from '@/lib/db';
import Habit from '@/models/Habit';

export interface HabitMetricDTO {
  id: string;
  title: string;
  category: 'Study' | 'Coding' | 'Assignment' | 'Revision' | 'Wellness' | 'Research';
  targetDurationMinutes: number;
  activeStudentsCount: number;
  globalCompletionRate: number;
  isBlueprint: boolean;
  createdAt: string;
}

let memoryHabitsStore: HabitMetricDTO[] = [
  {
    id: 'hb_001',
    title: 'Algorithms: Dynamic Programming Set',
    category: 'Study',
    targetDurationMinutes: 45,
    activeStudentsCount: 1,
    globalCompletionRate: 84.5,
    isBlueprint: true,
    createdAt: '2026-09-01',
  },
  {
    id: 'hb_002',
    title: 'Software Architecture Review',
    category: 'Revision',
    targetDurationMinutes: 30,
    activeStudentsCount: 1,
    globalCompletionRate: 78.0,
    isBlueprint: true,
    createdAt: '2026-09-02',
  },
  {
    id: 'hb_003',
    title: 'Full Stack Sprint (MERN/Next.js)',
    category: 'Coding',
    targetDurationMinutes: 60,
    activeStudentsCount: 1,
    globalCompletionRate: 91.2,
    isBlueprint: true,
    createdAt: '2026-09-05',
  },
  {
    id: 'hb_004',
    title: 'Operating Systems Kernel Notes',
    category: 'Assignment',
    targetDurationMinutes: 40,
    activeStudentsCount: 1,
    globalCompletionRate: 69.4,
    isBlueprint: true,
    createdAt: '2026-09-10',
  },
  {
    id: 'hb_005',
    title: 'Mindful Focus Breathing & Rest',
    category: 'Wellness',
    targetDurationMinutes: 15,
    activeStudentsCount: 1,
    globalCompletionRate: 95.0,
    isBlueprint: true,
    createdAt: '2026-09-12',
  },
];

export class HabitService {
  private static async syncWithDb() {
    try {
      await connectToDatabase();
      const count = await Habit.countDocuments();
      if (count === 0) {
        for (const h of memoryHabitsStore) {
          await Habit.create({
            title: h.title,
            category: h.category,
            targetDurationMinutes: h.targetDurationMinutes,
            isCompleted: false,
            streakCount: 3,
          });
        }
      }
    } catch {
      // Fallback
    }
  }

  static async getAllHabitBlueprints(params?: {
    category?: string;
    search?: string;
  }): Promise<HabitMetricDTO[]> {
    await this.syncWithDb();

    let list = [...memoryHabitsStore];

    if (params?.category && params.category !== 'All') {
      list = list.filter((h) => h.category === params.category);
    }

    if (params?.search) {
      const q = params.search.toLowerCase();
      list = list.filter((h) => h.title.toLowerCase().includes(q));
    }

    return list;
  }

  static async getHabitById(id: string): Promise<HabitMetricDTO | null> {
    await this.syncWithDb();
    return memoryHabitsStore.find((h) => h.id === id) || null;
  }

  static async createHabitBlueprint(data: Partial<HabitMetricDTO>): Promise<HabitMetricDTO> {
    const newHabit: HabitMetricDTO = {
      id: `hb_${Date.now()}`,
      title: data.title || 'New Academic Habit Blueprint',
      category: data.category || 'Study',
      targetDurationMinutes: data.targetDurationMinutes ?? 30,
      activeStudentsCount: 1,
      globalCompletionRate: 100.0,
      isBlueprint: true,
      createdAt: new Date().toISOString().split('T')[0],
    };

    memoryHabitsStore.unshift(newHabit);

    try {
      await connectToDatabase();
      await Habit.create({
        title: newHabit.title,
        category: newHabit.category,
        targetDurationMinutes: newHabit.targetDurationMinutes,
        isCompleted: false,
      });
    } catch {
      // Fallback
    }

    return newHabit;
  }

  static async updateHabitBlueprint(
    id: string,
    updates: Partial<HabitMetricDTO>
  ): Promise<HabitMetricDTO | null> {
    const idx = memoryHabitsStore.findIndex((h) => h.id === id);
    if (idx === -1) return null;

    memoryHabitsStore[idx] = {
      ...memoryHabitsStore[idx],
      ...updates,
    };

    try {
      await connectToDatabase();
      await Habit.findOneAndUpdate(
        { title: memoryHabitsStore[idx].title },
        {
          category: memoryHabitsStore[idx].category,
          targetDurationMinutes: memoryHabitsStore[idx].targetDurationMinutes,
        }
      );
    } catch {
      // Fallback
    }

    return memoryHabitsStore[idx];
  }

  static async deleteHabitBlueprint(id: string): Promise<boolean> {
    const initialLen = memoryHabitsStore.length;
    const target = memoryHabitsStore.find((h) => h.id === id);
    memoryHabitsStore = memoryHabitsStore.filter((h) => h.id !== id);

    if (target) {
      try {
        await connectToDatabase();
        await Habit.findOneAndDelete({ title: target.title });
      } catch {
        // Fallback
      }
    }

    return memoryHabitsStore.length < initialLen;
  }
}
