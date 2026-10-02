export interface InstitutionDTO {
  id: string;
  code: string;
  name: string;
  campusCity: string;
  domain: string;
  departments: string[];
  enrolledStudentsCount: number;
  maxCapacity: number;
  status: 'active' | 'pending' | 'suspended';
  contactEmail: string;
  createdAt: string;
}

let institutionsStore: InstitutionDTO[] = [
  {
    id: 'inst_001',
    code: 'PTUT',
    name: 'Punjab Tianjin University of Technology',
    campusCity: 'Lahore',
    domain: 'students.ptut.edu.pk',
    departments: ['Software Engineering Technology', 'Computer Science', 'Automotive Engineering', 'Mechanical Engineering'],
    enrolledStudentsCount: 540,
    maxCapacity: 3000,
    status: 'active',
    contactEmail: 'admin@ptut.edu.pk',
    createdAt: '2026-08-01',
  },
  {
    id: 'inst_002',
    code: 'FAST-NUCES',
    name: 'National University of Computer & Emerging Sciences',
    campusCity: 'Lahore',
    domain: 'fast.edu.pk',
    departments: ['Computer Science', 'Software Engineering', 'Artificial Intelligence', 'Data Science', 'Cyber Security'],
    enrolledStudentsCount: 380,
    maxCapacity: 4500,
    status: 'active',
    contactEmail: 'registrar@fast.edu.pk',
    createdAt: '2026-08-15',
  },
  {
    id: 'inst_003',
    code: 'NUST',
    name: 'National University of Sciences & Technology',
    campusCity: 'Islamabad',
    domain: 'nust.edu.pk',
    departments: ['SEECS - Software Engineering', 'Computer Engineering', 'Information Technology'],
    enrolledStudentsCount: 290,
    maxCapacity: 5000,
    status: 'active',
    contactEmail: 'academic@nust.edu.pk',
    createdAt: '2026-08-20',
  },
  {
    id: 'inst_004',
    code: 'LUMS',
    name: 'Lahore University of Management Sciences',
    campusCity: 'Lahore',
    domain: 'lums.edu.pk',
    departments: ['Computer Science', 'Data Analytics', 'Management Sciences'],
    enrolledStudentsCount: 160,
    maxCapacity: 2500,
    status: 'active',
    contactEmail: 'admissions@lums.edu.pk',
    createdAt: '2026-09-01',
  },
  {
    id: 'inst_005',
    code: 'GIKI',
    name: 'Ghulam Ishaq Khan Institute of Engineering Sciences',
    campusCity: 'Topi, Swabi',
    domain: 'giki.edu.pk',
    departments: ['Artificial Intelligence', 'Computer Systems Engineering'],
    enrolledStudentsCount: 50,
    maxCapacity: 1500,
    status: 'pending',
    contactEmail: 'dean@giki.edu.pk',
    createdAt: '2026-09-25',
  },
];

export class InstitutionService {
  static async getAllInstitutions(): Promise<InstitutionDTO[]> {
    return [...institutionsStore];
  }

  static async getInstitutionByCode(code: string): Promise<InstitutionDTO | null> {
    return institutionsStore.find((i) => i.code.toUpperCase() === code.toUpperCase()) || null;
  }

  static async createInstitution(data: Partial<InstitutionDTO>): Promise<InstitutionDTO> {
    const newInst: InstitutionDTO = {
      id: `inst_${Date.now()}`,
      code: data.code?.toUpperCase() || 'NEW_INST',
      name: data.name || 'New University',
      campusCity: data.campusCity || 'Lahore',
      domain: data.domain || 'university.edu.pk',
      departments: data.departments || ['Software Engineering', 'Computer Science'],
      enrolledStudentsCount: 0,
      maxCapacity: data.maxCapacity || 3000,
      status: data.status || 'active',
      contactEmail: data.contactEmail || 'admin@university.edu.pk',
      createdAt: new Date().toISOString().split('T')[0],
    };

    institutionsStore.push(newInst);
    return newInst;
  }

  static async updateInstitution(
    id: string,
    updates: Partial<InstitutionDTO>
  ): Promise<InstitutionDTO | null> {
    const idx = institutionsStore.findIndex((i) => i.id === id);
    if (idx === -1) return null;

    institutionsStore[idx] = {
      ...institutionsStore[idx],
      ...updates,
    };

    return institutionsStore[idx];
  }

  static async deleteInstitution(id: string): Promise<boolean> {
    const initialLen = institutionsStore.length;
    institutionsStore = institutionsStore.filter((i) => i.id !== id);
    return institutionsStore.length < initialLen;
  }
}
