import { connectToDatabase } from '@/lib/db';
import Squad from '@/models/Squad';

export interface SquadDTO {
  id: string;
  name: string;
  motto: string;
  tagline: string;
  institutionCode: string;
  university: string;
  department: string;
  leaderStudentName: string;
  leaderName: string;
  leaderRollNo: string;
  membersCount: number;
  maxMembers: number;
  totalWeeklyHours: number;
  completedHoursThisWeek: number;
  weeklyTargetHours: number;
  totalSparksEarned: number;
  currentRank: number;
  rank: number;
  status: 'active' | 'recruiting' | 'archived';
  avatarPreset: string;
  createdAt: string;
}

let memorySquads: SquadDTO[] = [
  {
    id: 'sq_001',
    name: 'ByteCrafters Studio',
    motto: 'Architecting Clean Code & Cracking Distributed Systems',
    tagline: 'Architecting Clean Code & Cracking Distributed Systems',
    institutionCode: 'PTUT',
    university: 'Punjab Tianjin University of Technology',
    department: 'Software Engineering Technology',
    leaderStudentName: 'Zain Ul Abedin',
    leaderName: 'Zain Ul Abedin',
    leaderRollNo: '24-ST-038',
    membersCount: 4,
    maxMembers: 6,
    totalWeeklyHours: 48.5,
    completedHoursThisWeek: 48.5,
    weeklyTargetHours: 50.0,
    totalSparksEarned: 1250,
    currentRank: 1,
    rank: 1,
    status: 'active',
    avatarPreset: 'squad_botanical_terminal',
    createdAt: '2026-09-01',
  },
];

export class SquadService {
  private static async syncWithDb() {
    try {
      await connectToDatabase();
      const count = await Squad.countDocuments();
      if (count === 0) {
        for (const sq of memorySquads) {
          await Squad.create({
            name: sq.name,
            motto: sq.motto,
            institutionCode: sq.institutionCode,
            leaderRollNo: sq.leaderRollNo,
            weeklyTargetHours: sq.weeklyTargetHours,
            totalWeeklyHours: sq.totalWeeklyHours,
            currentRank: sq.currentRank,
            isActive: sq.status === 'active',
          });
        }
      }
    } catch {
      // Fallback
    }
  }

  static async getAllSquads(params?: {
    university?: string;
    search?: string;
  }): Promise<SquadDTO[]> {
    await this.syncWithDb();

    let list = [...memorySquads];

    if (params?.university && params.university !== 'All') {
      list = list.filter(
        (sq) =>
          sq.institutionCode === params.university ||
          sq.university === params.university
      );
    }

    if (params?.search) {
      const q = params.search.toLowerCase();
      list = list.filter(
        (sq) =>
          sq.name.toLowerCase().includes(q) ||
          sq.tagline.toLowerCase().includes(q) ||
          sq.leaderName.toLowerCase().includes(q)
      );
    }

    return list;
  }

  static async getSquadById(id: string): Promise<SquadDTO | null> {
    await this.syncWithDb();
    return memorySquads.find((s) => s.id === id) || null;
  }

  static async createSquad(data: Partial<SquadDTO>): Promise<SquadDTO> {
    const name = data.name || 'New Study Squad';
    const tagline = data.tagline || data.motto || 'Collaborative Focus & Sprint Momentum';
    const leaderName = data.leaderName || data.leaderStudentName || 'Zain Ul Abedin';
    const university = data.university || 'Punjab Tianjin University of Technology';
    const department = data.department || 'Software Engineering Technology';
    const weeklyTargetHours = data.weeklyTargetHours || 40;
    const maxMembers = data.maxMembers || 6;

    const newSquad: SquadDTO = {
      id: `sq_${Date.now()}`,
      name,
      motto: tagline,
      tagline,
      institutionCode: data.institutionCode || 'PTUT',
      university,
      department,
      leaderStudentName: leaderName,
      leaderName,
      leaderRollNo: data.leaderRollNo || '24-ST-038',
      membersCount: 1,
      maxMembers,
      totalWeeklyHours: 0,
      completedHoursThisWeek: 0,
      weeklyTargetHours,
      totalSparksEarned: 0,
      currentRank: memorySquads.length + 1,
      rank: memorySquads.length + 1,
      status: 'active',
      avatarPreset: 'squad_botanical_terminal',
      createdAt: new Date().toISOString().split('T')[0],
    };

    memorySquads.push(newSquad);

    try {
      await connectToDatabase();
      await Squad.create({
        name: newSquad.name,
        motto: newSquad.motto,
        institutionCode: newSquad.institutionCode,
        leaderRollNo: newSquad.leaderRollNo,
        weeklyTargetHours: newSquad.weeklyTargetHours,
        totalWeeklyHours: newSquad.totalWeeklyHours,
        currentRank: newSquad.currentRank,
        isActive: true,
      });
    } catch {
      // Fallback
    }

    return newSquad;
  }

  static async updateSquad(
    id: string,
    updates: Partial<SquadDTO>
  ): Promise<SquadDTO | null> {
    const idx = memorySquads.findIndex((s) => s.id === id);
    if (idx === -1) return null;

    memorySquads[idx] = {
      ...memorySquads[idx],
      ...updates,
    };

    try {
      await connectToDatabase();
      await Squad.findOneAndUpdate(
        { name: memorySquads[idx].name },
        {
          motto: memorySquads[idx].motto,
          weeklyTargetHours: memorySquads[idx].weeklyTargetHours,
        }
      );
    } catch {
      // Fallback
    }

    return memorySquads[idx];
  }

  static async deleteSquad(id: string): Promise<boolean> {
    const initialLen = memorySquads.length;
    const target = memorySquads.find((s) => s.id === id);
    memorySquads = memorySquads.filter((s) => s.id !== id);

    if (target) {
      try {
        await connectToDatabase();
        await Squad.findOneAndDelete({ name: target.name });
      } catch {
        // Fallback
      }
    }

    return memorySquads.length < initialLen;
  }
}
