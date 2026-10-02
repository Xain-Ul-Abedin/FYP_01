export interface SquadDTO {
  id: string;
  name: string;
  tagline: string;
  university: string;
  department: string;
  leaderName: string;
  membersCount: number;
  maxMembers: number;
  weeklyTargetHours: number;
  completedHoursThisWeek: number;
  totalSparksEarned: number;
  rank: number;
  createdAt: string;
}

let squadsStore: SquadDTO[] = [
  {
    id: 'sq_001',
    name: 'Code Alchemists',
    tagline: 'Deep Work, Software Architecture & Algorithmic Problem Solving',
    university: 'Punjab Tianjin University of Technology',
    department: 'Software Engineering Technology',
    leaderName: 'Zain Ul Abedin',
    membersCount: 1,
    maxMembers: 8,
    weeklyTargetHours: 45,
    completedHoursThisWeek: 48.5,
    totalSparksEarned: 2450,
    rank: 1,
    createdAt: '2026-09-01',
  },
];

export class SquadService {
  static async getAllSquads(params?: {
    university?: string;
    search?: string;
  }): Promise<SquadDTO[]> {
    let list = [...squadsStore];

    if (params?.university && params.university !== 'All') {
      list = list.filter((sq) => sq.university === params.university);
    }

    if (params?.search) {
      const q = params.search.toLowerCase();
      list = list.filter(
        (sq) =>
          sq.name.toLowerCase().includes(q) ||
          sq.leaderName.toLowerCase().includes(q) ||
          sq.tagline.toLowerCase().includes(q)
      );
    }

    // Sort by rank
    return list.sort((a, b) => a.rank - b.rank);
  }

  static async getSquadById(id: string): Promise<SquadDTO | null> {
    return squadsStore.find((sq) => sq.id === id) || null;
  }

  static async createSquad(data: Partial<SquadDTO>): Promise<SquadDTO> {
    const newSquad: SquadDTO = {
      id: `sq_${Date.now()}`,
      name: data.name || 'New Study Squad',
      tagline: data.tagline || 'Collaborative focus and syllabus accountability',
      university: data.university || 'Punjab Tianjin University of Technology',
      department: data.department || 'Software Engineering Technology',
      leaderName: data.leaderName || 'Zain Ul Abedin',
      membersCount: data.membersCount ?? 1,
      maxMembers: data.maxMembers ?? 8,
      weeklyTargetHours: data.weeklyTargetHours ?? 40,
      completedHoursThisWeek: 0,
      totalSparksEarned: 0,
      rank: squadsStore.length + 1,
      createdAt: new Date().toISOString().split('T')[0],
    };

    squadsStore.push(newSquad);
    return newSquad;
  }

  static async updateSquad(
    id: string,
    updates: Partial<SquadDTO>
  ): Promise<SquadDTO | null> {
    const idx = squadsStore.findIndex((sq) => sq.id === id);
    if (idx === -1) return null;

    squadsStore[idx] = {
      ...squadsStore[idx],
      ...updates,
    };

    return squadsStore[idx];
  }

  static async deleteSquad(id: string): Promise<boolean> {
    const initialLen = squadsStore.length;
    squadsStore = squadsStore.filter((sq) => sq.id !== id);
    return squadsStore.length < initialLen;
  }
}
