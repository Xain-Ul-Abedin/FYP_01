'use client';

import React, { useState, useEffect } from 'react';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import { AuditLogDTO } from '@/services/auditService';
import {
  ShieldAlert,
  Search,
  Filter,
  Download,
  AlertTriangle,
  Info,
  CheckCircle2,
  Lock,
  UserCheck,
  Server,
  Activity,
  X,
  FileCode,
} from 'lucide-react';

export default function AuditLogsPage() {
  const [logs, setLogs] = useState<AuditLogDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [severityFilter, setSeverityFilter] = useState('All');
  const [selectedLog, setSelectedLog] = useState<AuditLogDTO | null>(null);

  const fetchLogs = async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      if (search) params.append('search', search);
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
  }, [severityFilter]);

  const exportCSV = () => {
    const headers = ['Timestamp', 'Actor', 'Action', 'Module', 'Severity', 'Details', 'IP Address'];
    const rows = logs.map((l) => [
      `"${l.timestamp}"`,
      `"${l.actor}"`,
      `"${l.action}"`,
      `"${l.module}"`,
      `"${l.severity}"`,
      `"${l.details.replace(/"/g, '""')}"`,
      `"${l.ipAddress}"`,
    ]);

    const csvContent = 'data:text/csv;charset=utf-8,' + [headers.join(','), ...rows.map((e) => e.join(','))].join('\n');
    const encodedUri = encodeURI(csvContent);
    const link = document.createElement('a');
    link.setAttribute('href', encodedUri);
    link.setAttribute('download', `syncra_audit_logs_${new Date().toISOString().split('T')[0]}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  const getSeverityBadge = (severity: string) => {
    switch (severity) {
      case 'critical':
        return (
          <span className="inline-flex items-center gap-1 rounded-full bg-[#FFF1F0] dark:bg-[#3B2220] px-2.5 py-0.5 text-[10.5px] font-bold text-[#FF453A] border border-[#FF453A]/30">
            <AlertTriangle className="h-3 w-3" />
            <span>[CRITICAL]</span>
          </span>
        );
      case 'warning':
        return (
          <span className="inline-flex items-center gap-1 rounded-full bg-[#FFF9F2] dark:bg-[#2B231A] px-2.5 py-0.5 text-[10.5px] font-bold text-[#FF9500] border border-[#FF9500]/30">
            <AlertTriangle className="h-3 w-3" />
            <span>[WARN]</span>
          </span>
        );
      default:
        return (
          <span className="inline-flex items-center gap-1 rounded-full bg-[#E8F2D8] dark:bg-[#222B25] px-2.5 py-0.5 text-[10.5px] font-bold text-[#5B8A3C] dark:text-[#8EB665] border border-[#5B8A3C]/30">
            <CheckCircle2 className="h-3 w-3" />
            <span>[INFO]</span>
          </span>
        );
    }
  };

  return (
    <AdminShell
      title="System Activity & Audit Logs"
      subtitle="Cryptographic Audit Trail, Operational Telemetry & Administrative Activity"
      onRefresh={fetchLogs}
      isRefreshing={loading}
    >
      <div className="space-y-8">
        {/* Top Metric Cards */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-3">
          <MetricCard
            title="Total Events Logged"
            value={logs.length.toString()}
            subtitle="Immutable Audit Trail"
            isImportant={true}
            icon={ShieldAlert}
            iconColor="#5B8A3C"
          />
          <MetricCard
            title="Security Air-Gap"
            value="Enforced"
            subtitle="JWT Token Guard"
            icon={Lock}
            iconColor="#34C759"
          />
          <MetricCard
            title="Primary Administrator"
            value="Xain Wolf"
            subtitle="SuperAdmin Operator"
            icon={UserCheck}
            iconColor="#5856D6"
          />
        </div>

        {/* Action Controls */}
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-4 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-4 shadow-sm">
          <div className="relative flex-1">
            <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search audit trail by actor, action keyword, or details..."
              className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] pl-10 pr-4 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/60 dark:placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#5B8A3C]"
            />
          </div>

          <div className="flex items-center gap-3">
            <select
              value={severityFilter}
              onChange={(e) => setSeverityFilter(e.target.value)}
              className="h-10 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 text-xs font-semibold text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
            >
              <option value="All">All Severities</option>
              <option value="info">Info Logs Only</option>
              <option value="warning">Warnings Only</option>
              <option value="critical">Critical Events Only</option>
            </select>

            <button
              onClick={exportCSV}
              className="flex h-10 items-center gap-2 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] px-4 text-xs font-bold text-[#151C16] dark:text-[#F0F4E8] hover:border-[#5B8A3C] transition-colors shadow-sm"
            >
              <Download className="h-4 w-4 text-[#5B8A3C]" />
              <span>Export CSV</span>
            </button>
          </div>
        </div>

        {/* Audit Logs Table */}
        <div className="overflow-hidden rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] shadow-sm">
          <table className="w-full text-left text-xs">
            <thead className="border-b border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
              <tr>
                <th className="px-6 py-3.5">Timestamp</th>
                <th className="px-6 py-3.5">Actor</th>
                <th className="px-6 py-3.5">Action</th>
                <th className="px-6 py-3.5">Module</th>
                <th className="px-6 py-3.5">Severity</th>
                <th className="px-6 py-3.5">Details</th>
                <th className="px-6 py-3.5 text-right">Payload</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#E2E8DF] dark:divide-[#2E3B32]">
              {logs.map((log) => (
                <tr
                  key={log.id}
                  className="hover:bg-[#F6F8F5] dark:hover:bg-[#222B25]/40 transition-colors"
                >
                  <td className="px-6 py-4 font-mono text-[11px] text-[#5F7362] dark:text-[#9BAE9A] whitespace-nowrap">
                    {log.timestamp}
                  </td>
                  <td className="px-6 py-4 font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    {log.actor}
                  </td>
                  <td className="px-6 py-4 font-mono font-semibold text-[#5B8A3C] dark:text-[#8EB665]">
                    {log.action}
                  </td>
                  <td className="px-6 py-4 capitalize text-[#5F7362] dark:text-[#9BAE9A]">
                    {log.module}
                  </td>
                  <td className="px-6 py-4">{getSeverityBadge(log.severity)}</td>
                  <td className="px-6 py-4 text-[#151C16] dark:text-[#F0F4E8] max-w-md truncate">
                    {log.details}
                  </td>
                  <td className="px-6 py-4 text-right">
                    <button
                      onClick={() => setSelectedLog(log)}
                      className="rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#5B8A3C] hover:text-[#5B8A3C]"
                      title="Inspect Log Payload"
                    >
                      <FileCode className="h-3.5 w-3.5" />
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Modal: Log JSON Inspector */}
        {selectedLog && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-lg rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  Audit Log Telemetry Payload
                </h3>
                <button
                  onClick={() => setSelectedLog(null)}
                  className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <div className="mt-4 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#131715] p-4 font-mono text-xs text-[#151C16] dark:text-[#8EB665] overflow-auto max-h-80">
                <pre>{JSON.stringify(selectedLog, null, 2)}</pre>
              </div>

              <div className="mt-5 flex justify-end border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                <button
                  onClick={() => setSelectedLog(null)}
                  className="rounded-xl bg-[#5B8A3C] px-4 py-2 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors"
                >
                  Close Inspector
                </button>
              </div>
            </div>
          </div>
        )}
      </div>
    </AdminShell>
  );
}
