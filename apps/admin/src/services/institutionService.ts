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
    departments: ['Software Engineering Technology', 'Computer Science', 'Automotive Engineering Technology', 'Mechanical Engineering Technology'],
    enrolledStudentsCount: 1,
    maxCapacity: 3000,
    status: 'active',
    contactEmail: 'admin@ptut.edu.pk',
    createdAt: '2026-08-01',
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
