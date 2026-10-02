export interface AuditLogDTO {
  id: string;
  actor: string;
  actorRole: string;
  action: string;
  module: 'students' | 'institutions' | 'habits' | 'store' | 'avatar' | 'squads' | 'auth' | 'system' | 'notifications' | 'security';
  severity: 'info' | 'warning' | 'critical';
  details: string;
  ipAddress: string;
  timestamp: string;
}

let auditLogsStore: AuditLogDTO[] = [
  {
    id: 'log_001',
    actor: 'Xain Wolf',
    actorRole: 'superadmin',
    action: 'VERIFY_STUDENT',
    module: 'students',
    severity: 'info',
    details: 'Validated academic scholar profile for Zain Ul Abedin (PTUT-24-ST-038)',
    ipAddress: '127.0.0.1',
    timestamp: '2026-10-03 03:20:14',
  },
  {
    id: 'log_002',
    actor: 'Xain Wolf',
    actorRole: 'superadmin',
    action: 'GRANT_SPARKS',
    module: 'store',
    severity: 'info',
    details: 'Allocated 2,450 Sparks to Zain Ul Abedin (PTUT) for 14-Day Focus streak',
    ipAddress: '127.0.0.1',
    timestamp: '2026-10-03 02:45:02',
  },
  {
    id: 'log_003',
    actor: 'System Telemetry',
    actorRole: 'system',
    action: 'DAILY_STREAK_SYNC',
    module: 'system',
    severity: 'info',
    details: 'Daily streak preservation job executed for student records [PASS]',
    ipAddress: 'internal-cron',
    timestamp: '2026-10-03 00:00:01',
  },
  {
    id: 'log_004',
    actor: 'Xain Wolf',
    actorRole: 'superadmin',
    action: 'CREATE_AVATAR_DROP',
    module: 'avatar',
    severity: 'info',
    details: 'Deployed Matcha Varsity Jacket asset to Avatar Customizer fitting room',
    ipAddress: '127.0.0.1',
    timestamp: '2026-10-02 22:15:00',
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
