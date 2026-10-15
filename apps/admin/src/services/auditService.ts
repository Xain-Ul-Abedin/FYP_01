import { connectToDatabase } from '@/lib/db';
import AuditLog from '@/models/AuditLog';

export interface AuditLogDTO {
  id: string;
  adminEmail: string;
  actor: string;
  actionType: string;
  action: string;
  targetModule: 'students' | 'habits' | 'store' | 'squads' | 'institutions' | 'security' | 'notifications' | string;
  module: string;
  details: string;
  ipAddress: string;
  severity: 'info' | 'warning' | 'critical' | string;
  timestamp: string;
}

let memoryAuditLogs: AuditLogDTO[] = [
  {
    id: 'log_001',
    adminEmail: 'superadmin@syncra.edu',
    actor: 'Xain Wolf',
    actionType: 'ADMIN_SESSION_INIT',
    action: 'ADMIN_SESSION_INIT',
    targetModule: 'security',
    module: 'security',
    details: 'SuperAdmin Xain Wolf authenticated via Root Dual-Custody Key',
    ipAddress: '127.0.0.1 (Localhost Gateway)',
    severity: 'info',
    timestamp: '2026-10-03T03:45:00.000Z',
  },
  {
    id: 'log_002',
    adminEmail: 'superadmin@syncra.edu',
    actor: 'Xain Wolf',
    actionType: 'VERIFIED_PRIMARY_SCHOLAR',
    action: 'VERIFIED_PRIMARY_SCHOLAR',
    targetModule: 'students',
    module: 'students',
    details: 'Verified Zain Ul Abedin (24-ST-038) academic credentials for PTUT Software Engineering',
    ipAddress: '127.0.0.1 (Localhost Gateway)',
    severity: 'info',
    timestamp: '2026-10-03T03:50:00.000Z',
  },
  {
    id: 'log_003',
    adminEmail: 'superadmin@syncra.edu',
    actor: 'Xain Wolf',
    actionType: 'CATALOG_DROP_PUBLISH',
    action: 'CATALOG_DROP_PUBLISH',
    targetModule: 'store',
    module: 'store',
    details: 'Published Matcha Varsity Jacket vector apparel drop to mobile store',
    ipAddress: '127.0.0.1 (Localhost Gateway)',
    severity: 'info',
    timestamp: '2026-10-03T04:00:00.000Z',
  },
];

export class AuditService {
  private static async syncWithDb() {
    try {
      await connectToDatabase();
      const count = await AuditLog.countDocuments();
      if (count === 0) {
        for (const log of memoryAuditLogs) {
          await AuditLog.create({
            adminEmail: log.adminEmail,
            action: log.actionType,
            targetModule: log.targetModule,
            details: log.details,
            ipAddress: log.ipAddress,
            severity: log.severity,
          });
        }
      }
    } catch {
      // Fallback
    }
  }

  static async getAllLogs(params?: {
    severity?: string;
    module?: string;
    search?: string;
  }): Promise<AuditLogDTO[]> {
    await this.syncWithDb();

    let list = [...memoryAuditLogs];

    if (params?.severity && params.severity !== 'All') {
      list = list.filter((l) => l.severity.toLowerCase() === params.severity?.toLowerCase());
    }

    if (params?.module && params.module !== 'All') {
      list = list.filter((l) => l.targetModule === params.module || l.module === params.module);
    }

    if (params?.search) {
      const q = params.search.toLowerCase();
      list = list.filter(
        (l) =>
          l.details.toLowerCase().includes(q) ||
          l.actionType.toLowerCase().includes(q) ||
          l.action.toLowerCase().includes(q) ||
          l.actor.toLowerCase().includes(q) ||
          l.adminEmail.toLowerCase().includes(q)
      );
    }

    return list;
  }

  static async logAction(
    adminEmail: string,
    actionType: string,
    targetModule: any = 'security',
    details: string = '',
    severity: 'info' | 'warning' | 'critical' = 'info',
    ipAddress: string = '127.0.0.1'
  ): Promise<AuditLogDTO> {
    const actorName = adminEmail === 'superadmin@syncra.edu' ? 'Xain Wolf' : adminEmail;
    const newLog: AuditLogDTO = {
      id: `log_${Date.now()}`,
      adminEmail: adminEmail || 'superadmin@syncra.edu',
      actor: actorName,
      actionType,
      action: actionType,
      targetModule: targetModule || 'security',
      module: targetModule || 'security',
      details,
      ipAddress,
      severity,
      timestamp: new Date().toISOString(),
    };

    memoryAuditLogs.unshift(newLog);

    try {
      await connectToDatabase();
      await AuditLog.create({
        adminEmail: newLog.adminEmail,
        action: newLog.actionType,
        targetModule: newLog.targetModule,
        details: newLog.details,
        ipAddress: newLog.ipAddress,
        severity: newLog.severity,
      });
    } catch {
      // Fallback
    }

    return newLog;
  }

  static async createLog(params: {
    action: string;
    actor?: string;
    target?: string;
    details?: string;
    severity?: string;
    module?: string;
  }): Promise<AuditLogDTO> {
    return this.logAction(
      params.actor || 'superadmin@syncra.edu',
      params.action,
      params.module || 'store',
      `${params.target ? params.target + ' - ' : ''}${params.details || ''}`,
      (params.severity?.toLowerCase() as any) || 'info'
    );
  }
}
