'use client';

import React, { useState, useEffect } from 'react';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import { AuditLogDTO } from '@/services/auditService';
import {
  ShieldAlert,
  Search,
  Filter,
  ShieldCheck,
  AlertTriangle,
  Info,
  Terminal,
  Download,
  RefreshCw,
  X,
  FileCode,
  UserCheck,
  Lock,
} from 'lucide-react';

export default function AuditLogsPage() {
  const [logs, setLogs] = useState<AuditLogDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [moduleFilter, setModuleFilter] = useState('All');
  const [severityFilter, setSeverityFilter] = useState('All');

  // Payload Inspector Modal
  const [selectedLog, setSelectedLog] = useState<AuditLogDTO | null>(null);

  const fetchLogs = async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      if (search) params.append('search', search);
      if (moduleFilter !== 'All') params.append('module', moduleFilter);
      if (severityFilter !== 'All') params.append('severity', severityFilter);

      const res = await fetch(`/api/admin/audit-logs?${params.toString()}`);
      const json = await res.json();
      if (json.success) {
        setLogs(json.data);
      }
    } catch (err) {
      console.error('Failed to load audit logs', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchLogs();
  }, [moduleFilter, severityFilter]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    fetchLogs();
  };

  const handleExportCSV = () => {
    if (logs.length === 0) return;
    const headers = ['ID', 'Timestamp', 'Severity', 'Module', 'Action', 'Actor', 'IP Address', 'Details'];
    const csvContent = [
      headers.join(','),
      ...logs.map((l) =>
        [
          l.id,
          `"${l.timestamp}"`,
          l.severity.toUpperCase(),
          l.module.toUpperCase(),
          l.action,
          `"${l.actor}"`,
          l.ipAddress,
          `"${l.details.replace(/"/g, '""')}"`,
        ].join(',')
      ),
    ].join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.setAttribute('href', url);
    link.setAttribute('download', `syncra_audit_logs_${Date.now()}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  // KPIs
  const totalLogs = logs.length;
  const criticalCount = logs.filter((l) => l.severity === 'critical').length;
  const warnCount = logs.filter((l) => l.severity === 'warning').length;
  const infoCount = logs.filter((l) => l.severity === 'info').length;

  return (
    <AdminShell>
      <div className="space-y-6">
        {/* Header */}
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 className="font-bubble text-2xl font-bold tracking-tight text-[#F0F4E8] sm:text-3xl">
              System Audit Logs & Security Telemetry
            </h1>
            <p className="text-xs text-[#9BAE9A]">
              Immutable event streams, role-based administrative audits, OTP rate limits, and security enforcement.
            </p>
          </div>
          <div className="flex items-center gap-3">
            <button
              onClick={() => fetchLogs()}
              className="flex items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#1B231D] px-3.5 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${loading ? 'animate-spin' : ''}`} />
              <span>Refresh</span>
            </button>
            <button
              onClick={handleExportCSV}
              className="flex items-center gap-2 rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] shadow-md shadow-[#8EB665]/20 hover:bg-[#7ea457]"
            >
              <Download className="h-4 w-4" />
              <span>Export CSV</span>
            </button>
          </div>
        </div>

        {/* KPIs */}
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <MetricCard
            title="Total Events"
            value={totalLogs.toString()}
            subtitle="Logged telemetry actions"
            icon={Terminal}
            badge="Real-Time"
            badgeType="neutral"
          />
          <MetricCard
            title="Info Logs"
            value={infoCount.toString()}
            subtitle="Standard operations"
            icon={Info}
            badge="Healthy"
            badgeType="positive"
          />
          <MetricCard
            title="Warnings"
            value={warnCount.toString()}
            subtitle="Rate limits & throttles"
            icon={AlertTriangle}
            badge={warnCount > 0 ? 'Review Needed' : 'Zero Warning'}
            badgeType={warnCount > 0 ? 'negative' : 'positive'}
          />
          <MetricCard
            title="Critical Alerts"
            value={criticalCount.toString()}
            subtitle="Suspensions & security blocks"
            icon={ShieldAlert}
            badge={criticalCount > 0 ? 'Action Required' : 'Secure'}
            badgeType={criticalCount > 0 ? 'negative' : 'positive'}
          />
        </div>

        {/* Filter Bar */}
        <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-4 shadow-sm">
          <div className="flex flex-col gap-3 lg:flex-row lg:items-center lg:justify-between">
            <form onSubmit={handleSearchSubmit} className="relative flex-1">
              <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
              <input
                type="text"
                placeholder="Search audit logs by actor, action, or details..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="w-full rounded-xl border border-[#2E3B32] bg-[#131715] py-2.5 pl-10 pr-4 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/60 focus:border-[#8EB665] focus:outline-none"
              />
            </form>

            <div className="flex flex-wrap items-center gap-3">
              <div className="flex items-center gap-2">
                <Filter className="h-3.5 w-3.5 text-[#8EB665]" />
                <span className="text-[11px] font-semibold text-[#9BAE9A]">Module:</span>
                <select
                  value={moduleFilter}
                  onChange={(e) => setModuleFilter(e.target.value)}
                  className="rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                >
                  <option value="All">All Modules</option>
                  <option value="students">Students</option>
                  <option value="institutions">Institutions</option>
                  <option value="habits">Habits</option>
                  <option value="store">Store</option>
                  <option value="avatar">Avatar</option>
                  <option value="squads">Squads</option>
                  <option value="auth">Auth Gateway</option>
                  <option value="system">System Core</option>
                </select>
              </div>

              <div className="flex items-center gap-2">
                <span className="text-[11px] font-semibold text-[#9BAE9A]">Severity:</span>
                <select
                  value={severityFilter}
                  onChange={(e) => setSeverityFilter(e.target.value)}
                  className="rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                >
                  <option value="All">All Severities</option>
                  <option value="info">[INFO]</option>
                  <option value="warning">[WARNING]</option>
                  <option value="critical">[CRITICAL]</option>
                </select>
              </div>
            </div>
          </div>
        </div>

        {/* Audit Logs Table */}
        <div className="overflow-hidden rounded-2xl border border-[#2E3B32] bg-[#1B231D] shadow-sm">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="border-b border-[#2E3B32] bg-[#131715] text-[11px] font-semibold uppercase tracking-wider text-[#9BAE9A]">
                <tr>
                  <th className="px-5 py-3.5">Severity</th>
                  <th className="px-5 py-3.5">Timestamp</th>
                  <th className="px-5 py-3.5">Module & Action</th>
                  <th className="px-5 py-3.5">Actor</th>
                  <th className="px-5 py-3.5">Event Details</th>
                  <th className="px-5 py-3.5">IP Address</th>
                  <th className="px-5 py-3.5 text-right">Inspect</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#2E3B32]/60">
                {logs.map((log) => (
                  <tr
                    key={log.id}
                    className="group transition-colors hover:bg-[#222B25]/60"
                  >
                    <td className="px-5 py-3.5">
                      <span
                        className={`font-mono text-[10.5px] font-bold ${
                          log.severity === 'critical'
                            ? 'text-[#FF453A]'
                            : log.severity === 'warning'
                            ? 'text-[#FF9F0A]'
                            : 'text-[#8EB665]'
                        }`}
                      >
                        [{log.severity.toUpperCase()}]
                      </span>
                    </td>

                    <td className="px-5 py-3.5">
                      <span className="font-mono text-[11px] text-[#9BAE9A]">{log.timestamp}</span>
                    </td>

                    <td className="px-5 py-3.5">
                      <p className="font-mono font-bold text-[#F0F4E8]">{log.action}</p>
                      <span className="rounded-md border border-[#2E3B32] bg-[#131715] px-1.5 py-0.5 text-[9.5px] uppercase font-bold text-[#8EB665]">
                        {log.module}
                      </span>
                    </td>

                    <td className="px-5 py-3.5">
                      <p className="font-semibold text-[#F0F4E8]">{log.actor}</p>
                      <p className="text-[10px] text-[#9BAE9A] capitalize">{log.actorRole}</p>
                    </td>

                    <td className="px-5 py-3.5 max-w-xs truncate">
                      <span className="text-[#F0F4E8]">{log.details}</span>
                    </td>

                    <td className="px-5 py-3.5">
                      <span className="font-mono text-[11px] text-[#9BAE9A]">{log.ipAddress}</span>
                    </td>

                    <td className="px-5 py-3.5 text-right">
                      <button
                        onClick={() => setSelectedLog(log)}
                        className="rounded-lg border border-[#2E3B32] p-1.5 text-[#9BAE9A] hover:border-[#8EB665] hover:text-[#8EB665]"
                        title="View Full JSON Payload"
                      >
                        <FileCode className="h-3.5 w-3.5" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Payload Inspector Modal */}
        {selectedLog && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
            <div className="w-full max-w-lg rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-6 shadow-2xl">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
                <div className="flex items-center gap-2">
                  <Terminal className="h-4 w-4 text-[#8EB665]" />
                  <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">Audit Log Payload Dossier</h3>
                </div>
                <button
                  onClick={() => setSelectedLog(null)}
                  className="rounded-lg border border-[#2E3B32] p-1 text-[#9BAE9A] hover:text-[#F0F4E8]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <div className="mt-4 space-y-3 text-xs">
                <div className="rounded-xl border border-[#2E3B32] bg-[#131715] p-3 space-y-1.5">
                  <p><strong className="text-[#9BAE9A]">Log ID:</strong> <span className="font-mono text-[#8EB665]">{selectedLog.id}</span></p>
                  <p><strong className="text-[#9BAE9A]">Timestamp:</strong> <span className="text-[#F0F4E8]">{selectedLog.timestamp}</span></p>
                  <p><strong className="text-[#9BAE9A]">Action:</strong> <span className="font-mono font-bold text-[#F0F4E8]">{selectedLog.action}</span></p>
                  <p><strong className="text-[#9BAE9A]">Severity:</strong> <span className="font-mono text-[#8EB665]">[{selectedLog.severity.toUpperCase()}]</span></p>
                  <p><strong className="text-[#9BAE9A]">Actor:</strong> <span className="text-[#F0F4E8]">{selectedLog.actor} ({selectedLog.actorRole})</span></p>
                  <p><strong className="text-[#9BAE9A]">IP Origin:</strong> <span className="font-mono text-[#F0F4E8]">{selectedLog.ipAddress}</span></p>
                </div>

                <div>
                  <label className="block text-[11px] font-bold uppercase tracking-wider text-[#9BAE9A]">
                    Structured JSON Telemetry
                  </label>
                  <pre className="mt-1.5 max-h-48 overflow-y-auto rounded-xl border border-[#2E3B32] bg-[#131715] p-3 font-mono text-[11px] text-[#8EB665]">
                    {JSON.stringify(selectedLog, null, 2)}
                  </pre>
                </div>

                <div className="flex justify-end pt-2">
                  <button
                    onClick={() => setSelectedLog(null)}
                    className="rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] hover:bg-[#7ea457]"
                  >
                    Close Inspector
                  </button>
                </div>
              </div>
            </div>
          </div>
        )}
      </div>
    </AdminShell>
  );
}
