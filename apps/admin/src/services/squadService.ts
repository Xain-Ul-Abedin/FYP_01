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
    name: 'Binary Beasts',
    tagline: 'Software Architecture & System Velocity',
    university: 'FAST-NUCES Lahore',
    department: 'Computer Science',
    leaderName: 'Alex Mercer',
    membersCount: 8,
    maxMembers: 8,
    weeklyTargetHours: 50,
    completedHoursThisWeek: 64.5,
    totalSparksEarned: 8400,
    rank: 1,
    createdAt: '2026-09-01',
  },
  {
    id: 'sq_002',
    name: 'Code Alchemists',
    tagline: 'Deep Work & Algorithmic Problem Solving',
    university: 'PTUT Lahore',
    department: 'Software Engineering Technology',
    leaderName: 'Zain Ul Abedin',
    membersCount: 6,
    maxMembers: 8,
    weeklyTargetHours: 45,
    completedHoursThisWeek: 52.0,
    totalSparksEarned: 6950,
    rank: 2,
    createdAt: '2026-09-02',
  },
  {
    id: 'sq_003',
    name: 'Data Mavericks',
    tagline: 'Data Science & Neural Architectures',
    university: 'NUST Islamabad',
    department: 'Software Engineering',
    leaderName: 'Sarah Khan',
    membersCount: 7,
    maxMembers: 8,
    weeklyTargetHours: 40,
    completedHoursThisWeek: 44.2,
    totalSparksEarned: 5800,
    rank: 3,
    createdAt: '2026-09-05',
  },
  {
    id: 'sq_004',
    name: 'Logic & Loops',
    tagline: 'Discrete Math & Theoretical Computing',
    university: 'LUMS Lahore',
    department: 'Computer Science',
    leaderName: 'Ayesha Siddiqui',
    membersCount: 5,
    maxMembers: 8,
    weeklyTargetHours: 35,
    completedHoursThisWeek: 31.0,
    totalSparksEarned: 4200,
    rank: 4,
    createdAt: '2026-09-10',
  },
  {
    id: 'sq_005',
    name: 'Terminal Titans',
    tagline: 'Operating Systems & Kernel Modules',
    university: 'GIKI Swabi',
    department: 'Artificial Intelligence',
    leaderName: 'Hamza Tariq',
    membersCount: 4,
    maxMembers: 8,
    weeklyTargetHours: 30,
    completedHoursThisWeek: 22.5,
    totalSparksEarned: 2900,
    rank: 5,
    createdAt: '2026-09-15',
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
      leaderName: data.leaderName || 'Squad Leader',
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
