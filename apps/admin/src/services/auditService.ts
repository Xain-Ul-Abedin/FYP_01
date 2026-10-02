export interface AuditLogDTO {
  id: string;
  actor: string;
  actorRole: string;
  action: string;
  module: 'students' | 'institutions' | 'habits' | 'store' | 'avatar' | 'squads' | 'auth' | 'system';
  severity: 'info' | 'warning' | 'critical';
  details: string;
  ipAddress: string;
  timestamp: string;
}

let auditLogsStore: AuditLogDTO[] = [
  {
    id: 'log_001',
    actor: 'SuperAdmin (Siesta)',
    actorRole: 'superadmin',
    action: 'VERIFY_STUDENT',
    module: 'students',
    severity: 'info',
    details: 'Manually verified scholar profile for Zain Ul Abedin (PTUT-24-ST-038)',
    ipAddress: '127.0.0.1',
    timestamp: '2026-10-02 19:20:14',
  },
  {
    id: 'log_002',
    actor: 'SuperAdmin (Siesta)',
    actorRole: 'superadmin',
    action: 'GRANT_SPARKS',
    module: 'store',
    severity: 'info',
    details: 'Awarded +150 Sparks bonus for weekly sprint achievement to Alex Mercer (FAST)',
    ipAddress: '127.0.0.1',
    timestamp: '2026-10-02 18:45:02',
  },
  {
    id: 'log_003',
    actor: 'System Telemetry',
    actorRole: 'system',
    action: 'DAILY_STREAK_SYNC',
    module: 'system',
    severity: 'info',
    details: 'Daily streak preservation job executed across 1,420 student records [PASS]',
    ipAddress: 'internal-cron',
    timestamp: '2026-10-02 00:00:01',
  },
  {
    id: 'log_004',
    actor: 'Auth Gateway',
    actorRole: 'system',
    action: 'RATE_LIMIT_WARNING',
    module: 'auth',
    severity: 'warning',
    details: 'Detected 5 rapid OTP dispatch requests from IP 192.168.1.45',
    ipAddress: '192.168.1.45',
    timestamp: '2026-10-02 16:12:33',
  },
  {
    id: 'log_005',
    actor: 'SuperAdmin (Siesta)',
    actorRole: 'superadmin',
    action: 'CREATE_AVATAR_DROP',
    module: 'avatar',
    severity: 'info',
    details: 'Deployed Matcha Varsity Jacket asset (outfit_varsity_matcha) to Sparks Store',
    ipAddress: '127.0.0.1',
    timestamp: '2026-10-01 22:15:00',
  },
  {
    id: 'log_006',
    actor: 'SuperAdmin (Siesta)',
    actorRole: 'superadmin',
    action: 'SUSPEND_STUDENT',
    module: 'students',
    severity: 'critical',
    details: 'Temporarily suspended account Bilal Chaudhry (24-ITU-CS-031) due to honor code audit',
    ipAddress: '127.0.0.1',
    timestamp: '2026-09-30 14:05:18',
  },
];

export class AuditService {
  static async getAllLogs(params?: {
    module?: string;
    severity?: string;
    search?: string;
  }): Promise<AuditLogDTO[]> {
    let list = [...auditLogsStore];

    if (params?.module && params.module !== 'All') {
      list = list.filter((l) => l.module === params.module);
    }

    if (params?.severity && params.severity !== 'All') {
      list = list.filter((l) => l.severity === params.severity);
    }

    if (params?.search) {
      const q = params.search.toLowerCase();
      list = list.filter(
        (l) =>
          l.actor.toLowerCase().includes(q) ||
          l.action.toLowerCase().includes(q) ||
          l.details.toLowerCase().includes(q)
      );
    }

    return list;
  }

  static async logAction(
    actor: string,
    action: string,
    module: AuditLogDTO['module'],
    details: string,
    severity: AuditLogDTO['severity'] = 'info'
  ): Promise<AuditLogDTO> {
    const newLog: AuditLogDTO = {
      id: `log_${Date.now()}`,
      actor,
      actorRole: 'admin',
      action,
      module,
      severity,
      details,
      ipAddress: '127.0.0.1',
      timestamp: new Date().toISOString().replace('T', ' ').substring(0, 19),
    };

    auditLogsStore.unshift(newLog);
    return newLog;
  }
}
