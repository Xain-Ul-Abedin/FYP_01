export interface StudentDTO {
  id: string;
  name: string;
  email: string;
  rollNo: string;
  university: string;
  major: string;
  academicYear: string;
  sparksBalance: number;
  currentStreak: number;
  streakShields: number;
  longestStreak: number;
  isVerified: boolean;
  status: 'active' | 'suspended' | 'graduated';
  avatarStyle: string;
  lastActiveAt: string;
  createdAt: string;
}

// In-Memory Seed Storage for Instant Zero-Cost Fast Local Runs
let studentsStore: StudentDTO[] = [
  {
    id: 'std_001',
    name: 'Zain Ul Abedin',
    email: '24-st-038@students.ptut.edu.pk',
    rollNo: '24-ST-038',
    university: 'Punjab Tianjin University of Technology',
    major: 'Software Engineering Technology',
    academicYear: '2024-2028',
    sparksBalance: 450,
    currentStreak: 14,
    streakShields: 2,
    longestStreak: 28,
    isVerified: true,
    status: 'active',
    avatarStyle: 'male_slick_flick',
    lastActiveAt: 'Just now',
    createdAt: '2026-09-01',
  },
  {
    id: 'std_002',
    name: 'Alex Mercer',
    email: 'alex.mercer@fast.edu.pk',
    rollNo: '21F-BSE-019',
    university: 'FAST-NUCES Lahore',
    major: 'Computer Science',
    academicYear: '2021-2025',
    sparksBalance: 620,
    currentStreak: 12,
    streakShields: 1,
    longestStreak: 34,
    isVerified: true,
    status: 'active',
    avatarStyle: 'male_afro_curly',
    lastActiveAt: '12m ago',
    createdAt: '2026-09-03',
  },
  {
    id: 'std_003',
    name: 'Sarah Khan',
    email: 'sarah.khan@nust.edu.pk',
    rollNo: '22-NUST-SE-044',
    university: 'NUST Islamabad',
    major: 'Software Engineering',
    academicYear: '2022-2026',
    sparksBalance: 310,
    currentStreak: 8,
    streakShields: 0,
    longestStreak: 15,
    isVerified: true,
    status: 'active',
    avatarStyle: 'female_long_wave',
    lastActiveAt: '1h ago',
    createdAt: '2026-09-10',
  },
  {
    id: 'std_004',
    name: 'Hamza Tariq',
    email: 'hamza.t@giki.edu.pk',
    rollNo: '23-GIKI-AI-012',
    university: 'GIKI Swabi',
    major: 'Artificial Intelligence',
    academicYear: '2023-2027',
    sparksBalance: 180,
    currentStreak: 3,
    streakShields: 1,
    longestStreak: 9,
    isVerified: false,
    status: 'active',
    avatarStyle: 'male_side_part',
    lastActiveAt: '5h ago',
    createdAt: '2026-09-15',
  },
  {
    id: 'std_005',
    name: 'Ayesha Siddiqui',
    email: 'ayesha.s@lums.edu.pk',
    rollNo: '22-LUMS-CS-088',
    university: 'LUMS Lahore',
    major: 'Data Science',
    academicYear: '2022-2026',
    sparksBalance: 850,
    currentStreak: 21,
    streakShields: 3,
    longestStreak: 40,
    isVerified: true,
    status: 'active',
    avatarStyle: 'female_polka_dots',
    lastActiveAt: 'Yesterday',
    createdAt: '2026-09-02',
  },
  {
    id: 'std_006',
    name: 'Bilal Chaudhry',
    email: 'bilal.c@itu.edu.pk',
    rollNo: '24-ITU-CS-031',
    university: 'Information Technology University',
    major: 'Computer Science',
    academicYear: '2024-2028',
    sparksBalance: 90,
    currentStreak: 0,
    streakShields: 0,
    longestStreak: 4,
    isVerified: false,
    status: 'suspended',
    avatarStyle: 'male_bald',
    lastActiveAt: '3 days ago',
    createdAt: '2026-09-20',
  },
];

export class StudentService {
  static async getAllStudents(params?: {
    search?: string;
    university?: string;
    major?: string;
    status?: string;
  }): Promise<StudentDTO[]> {
    let list = [...studentsStore];

    if (params?.search) {
      const q = params.search.toLowerCase();
      list = list.filter(
        (s) =>
          s.name.toLowerCase().includes(q) ||
          s.rollNo.toLowerCase().includes(q) ||
          s.email.toLowerCase().includes(q)
      );
    }

    if (params?.university && params.university !== 'All') {
      list = list.filter((s) => s.university === params.university);
    }

    if (params?.major && params.major !== 'All') {
      list = list.filter((s) => s.major === params.major);
    }

    if (params?.status && params.status !== 'All') {
      list = list.filter((s) => s.status === params.status);
    }

    return list;
  }

  static async getStudentById(id: string): Promise<StudentDTO | null> {
    return studentsStore.find((s) => s.id === id) || null;
  }

  static async createStudent(data: Partial<StudentDTO>): Promise<StudentDTO> {
    const newStudent: StudentDTO = {
      id: `std_${Date.now()}`,
      name: data.name || 'New Student',
      email: data.email || 'student@syncra.edu',
      rollNo: data.rollNo || `ROLL-${Math.floor(1000 + Math.random() * 9000)}`,
      university: data.university || 'Punjab Tianjin University of Technology',
      major: data.major || 'Software Engineering Technology',
      academicYear: data.academicYear || '2024-2028',
      sparksBalance: data.sparksBalance ?? 100,
      currentStreak: data.currentStreak ?? 1,
      streakShields: data.streakShields ?? 1,
      longestStreak: data.longestStreak ?? 1,
      isVerified: data.isVerified ?? true,
      status: data.status || 'active',
      avatarStyle: data.avatarStyle || 'male_slick_flick',
      lastActiveAt: 'Just now',
      createdAt: new Date().toISOString().split('T')[0],
    };

    studentsStore.unshift(newStudent);
    return newStudent;
  }

  static async updateStudent(
    id: string,
    updates: Partial<StudentDTO>
  ): Promise<StudentDTO | null> {
    const index = studentsStore.findIndex((s) => s.id === id);
    if (index === -1) return null;

    studentsStore[index] = {
      ...studentsStore[index],
      ...updates,
    };

    return studentsStore[index];
  }

  static async adjustSparks(
    id: string,
    amount: number,
    reason: string
  ): Promise<StudentDTO | null> {
    const student = await this.getStudentById(id);
    if (!student) return null;

    const newBalance = Math.max(0, student.sparksBalance + amount);
    return this.updateStudent(id, { sparksBalance: newBalance });
  }

  static async toggleVerification(id: string): Promise<StudentDTO | null> {
    const student = await this.getStudentById(id);
    if (!student) return null;

    return this.updateStudent(id, { isVerified: !student.isVerified });
  }

  static async deleteStudent(id: string): Promise<boolean> {
    const initialLen = studentsStore.length;
    studentsStore = studentsStore.filter((s) => s.id !== id);
    return studentsStore.length < initialLen;
  }
}
