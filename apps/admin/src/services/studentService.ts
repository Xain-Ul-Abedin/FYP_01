import { connectToDatabase } from '@/lib/db';
import StudentProfile from '@/models/StudentProfile';
import User from '@/models/User';

export interface StudentDTO {
  id: string;
  name: string;
  email: string;
  rollNo: string;
  university: string;
  major: string;
  academicYear: string;
  gender?: 'male' | 'female' | 'other';
  phoneNumber?: string;
  dob?: string;
  avatarMode: 'vector' | 'pfp' | 'custom';
  selectedPfp: string;
  avatarConfig: string;
  unlockedPfps: string[];
  inventory: string[];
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

// Single primary authentic student account by default: Zain Ul Abedin (PTUT)
let memoryStudentsStore: StudentDTO[] = [
  {
    id: 'std_001',
    name: 'Zain Ul Abedin',
    email: '24-st-038@students.ptut.edu.pk',
    rollNo: '24-ST-038',
    university: 'Punjab Tianjin University of Technology',
    major: 'Software Engineering Technology',
    academicYear: '2024-2028',
    gender: 'male',
    phoneNumber: '+92 300 1234567',
    dob: '2004-06-15',
    avatarMode: 'pfp',
    selectedPfp: 'pfp_glass_bubble_01',
    avatarConfig: JSON.stringify({
      gender: 'male',
      skinTone: '#F0C49F',
      hairStyle: 'male_slick_flick',
      hairColor: '#2C1D11',
      facialHair: 'short_beard',
      glasses: 'glasses_round_retro',
      outfit: 'outfit_varsity_matcha',
      expression: 'smile',
      bgDiscColor: '#E8F2D8',
    }),
    unlockedPfps: [
      'pfp_glass_bubble_01',
      'pfp_glass_bubble_02',
      'pfp_glass_bubble_03',
      'pfp_glass_bubble_04',
      'pfp_glass_bubble_05',
    ],
    inventory: ['shield_booster', 'focus_elixir'],
    sparksBalance: 2450,
    currentStreak: 14,
    streakShields: 2,
    longestStreak: 28,
    isVerified: true,
    isPro: true,
    status: 'active',
    avatarStyle: 'pfp_glass_bubble_01',
    lastActiveAt: 'Active now',
    createdAt: '2026-09-01',
    totalStudyHours: 48.5,
    completedTasksCount: 36,
  },
];

export class StudentService {
  private static async syncWithDb() {
    try {
      await connectToDatabase();
      const count = await StudentProfile.countDocuments();
      if (count === 0) {
        const seed = memoryStudentsStore[0];
        const profile = await StudentProfile.create({
          name: seed.name,
          rollNo: seed.rollNo,
          university: seed.university,
          major: seed.major,
          academicYear: seed.academicYear,
          gender: seed.gender,
          phoneNumber: seed.phoneNumber,
          dob: seed.dob,
          avatarMode: seed.avatarMode,
          selectedPfp: seed.selectedPfp,
          avatarConfig: seed.avatarConfig,
          unlockedPfps: seed.unlockedPfps,
          inventory: seed.inventory,
          sparksBalance: seed.sparksBalance,
          currentStreak: seed.currentStreak,
          longestStreak: seed.longestStreak,
          streakShields: seed.streakShields,
          isPro: seed.isPro,
          isVerified: seed.isVerified,
          avatarUrl: seed.avatarStyle,
        });

        await User.create({
          email: seed.email,
          passwordHash: '$2b$10$EpRnTzVlqHNP0.fUbXUwSOyuiXe/QLSUG6x8ecJm2fO41uM3p7qCq',
          role: 'student',
          isVerified: true,
          studentProfile: profile._id,
        });
      }
    } catch {
      // Graceful fallback
    }
  }

  static async getAllStudents(params?: {
    search?: string;
    university?: string;
    major?: string;
    status?: string;
  }): Promise<StudentDTO[]> {
    await this.syncWithDb();

    let list = [...memoryStudentsStore];

    if (params?.search) {
      const q = params.search.toLowerCase();
      list = list.filter(
        (s) =>
          s.name.toLowerCase().includes(q) ||
          s.rollNo.toLowerCase().includes(q) ||
          s.email.toLowerCase().includes(q) ||
          (s.phoneNumber && s.phoneNumber.includes(q))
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
    await this.syncWithDb();
    return memoryStudentsStore.find((s) => s.id === id) || null;
  }

  static async getStudentByEmail(email: string): Promise<StudentDTO | null> {
    await this.syncWithDb();
    return memoryStudentsStore.find((s) => s.email.toLowerCase() === email.toLowerCase()) || null;
  }

  static async getPrimaryStudent(): Promise<StudentDTO> {
    await this.syncWithDb();
    return memoryStudentsStore[0];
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
      gender: data.gender || 'male',
      phoneNumber: data.phoneNumber || '+92 300 0000000',
      dob: data.dob || '2004-01-01',
      avatarMode: data.avatarMode || 'pfp',
      selectedPfp: data.selectedPfp || 'pfp_glass_bubble_01',
      avatarConfig:
        data.avatarConfig ||
        JSON.stringify({
          gender: 'male',
          skinTone: '#F0C49F',
          hairStyle: 'male_slick_flick',
          hairColor: '#2C1D11',
          facialHair: 'short_beard',
          glasses: 'glasses_round_retro',
          outfit: 'outfit_varsity_matcha',
          expression: 'smile',
          bgDiscColor: '#E8F2D8',
        }),
      unlockedPfps: data.unlockedPfps || [
        'pfp_glass_bubble_01',
        'pfp_glass_bubble_02',
        'pfp_glass_bubble_03',
        'pfp_glass_bubble_04',
        'pfp_glass_bubble_05',
      ],
      inventory: data.inventory || ['shield_booster'],
      sparksBalance: data.sparksBalance ?? 250,
      currentStreak: data.currentStreak ?? 1,
      streakShields: data.streakShields ?? 2,
      longestStreak: data.longestStreak ?? 1,
      isVerified: data.isVerified ?? true,
      isPro: data.isPro ?? false,
      status: data.status || 'active',
      avatarStyle: data.avatarStyle || data.selectedPfp || 'pfp_glass_bubble_01',
      lastActiveAt: 'Just now',
      createdAt: new Date().toISOString().split('T')[0],
      totalStudyHours: data.totalStudyHours ?? 0,
      completedTasksCount: data.completedTasksCount ?? 0,
    };

    memoryStudentsStore.unshift(newStudent);

    try {
      await connectToDatabase();
      const profile = await StudentProfile.create({
        name: newStudent.name,
        rollNo: newStudent.rollNo,
        university: newStudent.university,
        major: newStudent.major,
        academicYear: newStudent.academicYear,
        gender: newStudent.gender,
        phoneNumber: newStudent.phoneNumber,
        dob: newStudent.dob,
        avatarMode: newStudent.avatarMode,
        selectedPfp: newStudent.selectedPfp,
        avatarConfig: newStudent.avatarConfig,
        unlockedPfps: newStudent.unlockedPfps,
        inventory: newStudent.inventory,
        sparksBalance: newStudent.sparksBalance,
        currentStreak: newStudent.currentStreak,
        longestStreak: newStudent.longestStreak,
        streakShields: newStudent.streakShields,
        isPro: newStudent.isPro,
        isVerified: newStudent.isVerified,
        avatarUrl: newStudent.avatarStyle,
      });

      await User.create({
        email: newStudent.email,
        passwordHash: '$2b$10$EpRnTzVlqHNP0.fUbXUwSOyuiXe/QLSUG6x8ecJm2fO41uM3p7qCq',
        role: 'student',
        isVerified: newStudent.isVerified,
        studentProfile: profile._id,
      });
    } catch {
      // Fallback
    }

    return newStudent;
  }

  static async updateStudent(
    id: string,
    updates: Partial<StudentDTO>
  ): Promise<StudentDTO | null> {
    const index = memoryStudentsStore.findIndex((s) => s.id === id || s.email === id);
    if (index === -1) return null;

    memoryStudentsStore[index] = {
      ...memoryStudentsStore[index],
      ...updates,
    };

    try {
      await connectToDatabase();
      const s = memoryStudentsStore[index];
      await StudentProfile.findOneAndUpdate(
        { rollNo: s.rollNo },
        {
          name: s.name,
          gender: s.gender,
          phoneNumber: s.phoneNumber,
          dob: s.dob,
          avatarMode: s.avatarMode,
          selectedPfp: s.selectedPfp,
          avatarConfig: s.avatarConfig,
          unlockedPfps: s.unlockedPfps,
          inventory: s.inventory,
          sparksBalance: s.sparksBalance,
          currentStreak: s.currentStreak,
          streakShields: s.streakShields,
          longestStreak: s.longestStreak,
          isPro: s.isPro,
          isVerified: s.isVerified,
          avatarUrl: s.avatarStyle,
        }
      );
    } catch {
      // Fallback
    }

    return memoryStudentsStore[index];
  }

  static async updateAvatarConfig(
    studentId: string,
    avatarMode: 'vector' | 'pfp' | 'custom',
    selectedPfp: string,
    avatarConfig?: string
  ): Promise<StudentDTO | null> {
    const updates: Partial<StudentDTO> = {
      avatarMode,
      selectedPfp,
      avatarStyle: avatarMode === 'pfp' ? selectedPfp : 'custom_vector',
    };
    if (avatarConfig) {
      updates.avatarConfig = avatarConfig;
    }
    return this.updateStudent(studentId, updates);
  }

  static async unlockPfp(studentId: string, pfpId: string): Promise<StudentDTO | null> {
    const student = await this.getStudentById(studentId) || await this.getPrimaryStudent();
    if (!student) return null;

    if (!student.unlockedPfps.includes(pfpId)) {
      const updatedPfps = [...student.unlockedPfps, pfpId];
      return this.updateStudent(student.id, { unlockedPfps: updatedPfps });
    }
    return student;
  }

  static async adjustSparks(
    id: string,
    amount: number,
    _reason?: string
  ): Promise<StudentDTO | null> {
    const student = await this.getStudentById(id) || await this.getPrimaryStudent();
    if (!student) return null;

    const newBalance = Math.max(0, student.sparksBalance + amount);
    return this.updateStudent(student.id, { sparksBalance: newBalance });
  }

  static async adjustStreak(
    id: string,
    newStreak: number,
    newShields?: number
  ): Promise<StudentDTO | null> {
    const student = await this.getStudentById(id) || await this.getPrimaryStudent();
    if (!student) return null;

    const updates: Partial<StudentDTO> = {
      currentStreak: Math.max(0, newStreak),
      longestStreak: Math.max(student.longestStreak, newStreak),
    };
    if (newShields !== undefined) {
      updates.streakShields = Math.max(0, newShields);
    }
    return this.updateStudent(student.id, updates);
  }

  static async toggleProStatus(id: string): Promise<StudentDTO | null> {
    const student = await this.getStudentById(id) || await this.getPrimaryStudent();
    if (!student) return null;

    return this.updateStudent(student.id, { isPro: !student.isPro });
  }

  static async toggleVerification(id: string): Promise<StudentDTO | null> {
    const student = await this.getStudentById(id) || await this.getPrimaryStudent();
    if (!student) return null;

    return this.updateStudent(student.id, { isVerified: !student.isVerified });
  }

  static async deleteStudent(id: string): Promise<boolean> {
    const initialLen = memoryStudentsStore.length;
    const target = memoryStudentsStore.find((s) => s.id === id);
    memoryStudentsStore = memoryStudentsStore.filter((s) => s.id !== id);

    if (target) {
      try {
        await connectToDatabase();
        await StudentProfile.findOneAndDelete({ rollNo: target.rollNo });
        await User.findOneAndDelete({ email: target.email });
      } catch {
        // Fallback
      }
    }

    return memoryStudentsStore.length < initialLen;
  }
}
