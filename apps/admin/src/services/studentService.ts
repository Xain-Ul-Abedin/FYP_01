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
  isPro: boolean;
  status: 'active' | 'suspended' | 'graduated';
  avatarStyle: string;
  lastActiveAt: string;
  createdAt: string;
  totalStudyHours: number;
  completedTasksCount: number;
}

// Single primary student account by default: Zain Ul Abedin (PTUT)
let studentsStore: StudentDTO[] = [
  {
    id: 'std_001',
    name: 'Zain Ul Abedin',
    email: '24-st-038@students.ptut.edu.pk',
    rollNo: '24-ST-038',
    university: 'Punjab Tianjin University of Technology',
    major: 'Software Engineering Technology',
    academicYear: '2024-2028',
    sparksBalance: 2450,
    currentStreak: 14,
    streakShields: 2,
    longestStreak: 28,
    isVerified: true,
    isPro: true,
    status: 'active',
    avatarStyle: 'male_slick_flick',
    lastActiveAt: 'Active now',
    createdAt: '2026-09-01',
    totalStudyHours: 48.5,
    completedTasksCount: 36,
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
      rollNo: data.rollNo || `24-ST-${Math.floor(100 + Math.random() * 900)}`,
      university: data.university || 'Punjab Tianjin University of Technology',
      major: data.major || 'Software Engineering Technology',
      academicYear: data.academicYear || '2024-2028',
      sparksBalance: data.sparksBalance ?? 500,
      currentStreak: data.currentStreak ?? 1,
      streakShields: data.streakShields ?? 2,
      longestStreak: data.longestStreak ?? 1,
      isVerified: data.isVerified ?? true,
      isPro: data.isPro ?? false,
      status: data.status || 'active',
      avatarStyle: data.avatarStyle || 'male_slick_flick',
      lastActiveAt: 'Just now',
      createdAt: new Date().toISOString().split('T')[0],
      totalStudyHours: data.totalStudyHours ?? 0,
      completedTasksCount: data.completedTasksCount ?? 0,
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
    _reason?: string
  ): Promise<StudentDTO | null> {
    const student = await this.getStudentById(id);
    if (!student) return null;

    const newBalance = Math.max(0, student.sparksBalance + amount);
    return this.updateStudent(id, { sparksBalance: newBalance });
  }

  static async adjustStreak(
    id: string,
    newStreak: number,
    newShields?: number
  ): Promise<StudentDTO | null> {
    const student = await this.getStudentById(id);
    if (!student) return null;

    const updates: Partial<StudentDTO> = {
      currentStreak: Math.max(0, newStreak),
      longestStreak: Math.max(student.longestStreak, newStreak),
    };
    if (newShields !== undefined) {
      updates.streakShields = Math.max(0, newShields);
    }
    return this.updateStudent(id, updates);
  }

  static async toggleProStatus(id: string): Promise<StudentDTO | null> {
    const student = await this.getStudentById(id);
    if (!student) return null;

    return this.updateStudent(id, { isPro: !student.isPro });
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
