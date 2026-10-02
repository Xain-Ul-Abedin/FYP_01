import { connectToDatabase } from '@/lib/db';
import Institution from '@/models/Institution';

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

let memoryInstitutions: InstitutionDTO[] = [
  {
    id: 'inst_001',
    code: 'PTUT',
    name: 'Punjab Tianjin University of Technology',
    campusCity: 'Lahore',
    domain: 'students.ptut.edu.pk',
    departments: [
      'Software Engineering Technology',
      'Computer Science',
      'Automotive Engineering Technology',
      'Mechanical Engineering Technology',
    ],
    enrolledStudentsCount: 1,
    maxCapacity: 3000,
    status: 'active',
    contactEmail: 'admin@ptut.edu.pk',
    createdAt: '2026-08-01',
  },
];

export class InstitutionService {
  private static async syncWithDb() {
    try {
      await connectToDatabase();
      const count = await Institution.countDocuments();
      if (count === 0) {
        for (const inst of memoryInstitutions) {
          await Institution.create({
            code: inst.code,
            name: inst.name,
            domain: inst.domain,
            city: inst.campusCity,
            allowedDepartments: inst.departments,
            studentCapacity: inst.maxCapacity,
            isActive: inst.status === 'active',
          });
        }
      }
    } catch {
      // Fallback
    }
  }

  static async getAllInstitutions(): Promise<InstitutionDTO[]> {
    await this.syncWithDb();
    return [...memoryInstitutions];
  }

  static async getInstitutionByCode(code: string): Promise<InstitutionDTO | null> {
    await this.syncWithDb();
    return memoryInstitutions.find((i) => i.code.toUpperCase() === code.toUpperCase()) || null;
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

    memoryInstitutions.push(newInst);

    try {
      await connectToDatabase();
      await Institution.create({
        code: newInst.code,
        name: newInst.name,
        domain: newInst.domain,
        city: newInst.campusCity,
        allowedDepartments: newInst.departments,
        studentCapacity: newInst.maxCapacity,
        isActive: newInst.status === 'active',
      });
    } catch {
      // Fallback
    }

    return newInst;
  }

  static async updateInstitution(
    id: string,
    updates: Partial<InstitutionDTO>
  ): Promise<InstitutionDTO | null> {
    const idx = memoryInstitutions.findIndex((i) => i.id === id);
    if (idx === -1) return null;

    memoryInstitutions[idx] = {
      ...memoryInstitutions[idx],
      ...updates,
    };

    try {
      await connectToDatabase();
      await Institution.findOneAndUpdate(
        { code: memoryInstitutions[idx].code },
        {
          name: memoryInstitutions[idx].name,
          city: memoryInstitutions[idx].campusCity,
          allowedDepartments: memoryInstitutions[idx].departments,
          studentCapacity: memoryInstitutions[idx].maxCapacity,
        }
      );
    } catch {
      // Fallback
    }

    return memoryInstitutions[idx];
  }

  static async deleteInstitution(id: string): Promise<boolean> {
    const initialLen = memoryInstitutions.length;
    const target = memoryInstitutions.find((i) => i.id === id);
    memoryInstitutions = memoryInstitutions.filter((i) => i.id !== id);

    if (target) {
      try {
        await connectToDatabase();
        await Institution.findOneAndDelete({ code: target.code });
      } catch {
        // Fallback
      }
    }

    return memoryInstitutions.length < initialLen;
  }
}
