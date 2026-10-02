'use client';

import React, { useState, useEffect } from 'react';
import Link from 'next/link';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import {
  Users,
  Flame,
  Clock,
  Sparkles,
  ShieldCheck,
  Zap,
  ArrowUpRight,
  TrendingUp,
  Activity,
  CheckCircle2,
  AlertCircle,
} from 'lucide-react';

export default function ExecutiveOverviewPage() {
  const [metrics, setMetrics] = useState<any>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);

  const fetchMetrics = async () => {
    setIsRefreshing(true);
    try {
      const res = await fetch('/api/admin/overview');
      const json = await res.json();
      if (json.success) {
        setMetrics(json.data);
      }
    } catch (err) {
      console.error('Failed to load overview metrics:', err);
    } finally {
      setIsRefreshing(false);
    }
  };

  useEffect(() => {
    fetchMetrics();
  }, []);

  return (
    <AdminShell
      title="Executive Command Overview"
      subtitle="Multi-Tenant Academic Telemetry & Real-Time Operational Controls"
      onRefresh={fetchMetrics}
      isRefreshing={isRefreshing}
    >
      <div className="space-y-8">
        {/* 1. Top KPI Bento Grid */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
          <MetricCard
            title="Verified Scholars"
            value={metrics ? metrics.verifiedStudents.toLocaleString() : '1,285'}
            change="+14.2%"
            changeType="positive"
            subtitle="from last week"
            icon={Users}
            iconColor="#8EB665"
          />
          <MetricCard
            title="Active Streaks"
            value={metrics ? metrics.activeStreaks.toLocaleString() : '984'}
            change="89.4%"
            changeType="positive"
            subtitle="Streak Retention"
            icon={Flame}
            iconColor="#FF9500"
          />
          <MetricCard
            title="Focus Hours"
            value={metrics ? `${metrics.totalStudyHours.toLocaleString()}h` : '4,280h'}
            change="+18.5%"
            changeType="positive"
            subtitle="Deep Work Sprints"
            icon={Clock}
            iconColor="#32ADE6"
          />
          <MetricCard
            title="Sparks Economy"
            value={metrics ? metrics.sparksInCirculation.toLocaleString() : '184,500'}
            change="100%"
            changeType="positive"
            subtitle="Ledger Balance"
            icon={Sparkles}
            iconColor="#5856D6"
          />
        </div>

        {/* 2. Charts & Live Telemetry Bento Grid */}
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
          {/* Weekly Study Velocity Chart (2 cols) */}
          <div className="rounded-3xl border border-[#2E3B32] bg-[#1B231D] p-6 lg:col-span-2">
            <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
              <div>
                <h2 className="font-bubble text-lg font-bold text-[#F0F4E8]">
                  Weekly Study Hours Velocity
                </h2>
                <p className="text-xs text-[#9BAE9A]">
                  Aggregated Pomodoro sprints & deep focus duration
                </p>
              </div>
              <div className="flex items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#222B25] px-3 py-1.5 text-xs font-bold text-[#8EB665]">
                <TrendingUp className="h-3.5 w-3.5" />
                <span>+21.4% Target Met</span>
              </div>
            </div>

            {/* Custom Bar Visualization */}
            <div className="mt-6 flex h-48 items-end justify-between gap-3 px-2">
              {metrics?.weeklyVelocityChart?.map((item: any, idx: number) => {
                const maxVal = 900;
                const heightPercent = Math.min(100, Math.round((item.hours / maxVal) * 100));
                const isHighlight = idx === 3; // Thu highest

                return (
                  <div key={item.day} className="flex flex-1 flex-col items-center gap-2">
                    <span className="text-[10.5px] font-bold text-[#9BAE9A]">
                      {item.hours.toFixed(0)}h
                    </span>
                    <div className="relative w-full rounded-xl bg-[#222B25] h-32 overflow-hidden flex items-end">
                      <div
                        className={`w-full rounded-t-xl transition-all duration-500 ${
                          isHighlight
                            ? 'bg-gradient-to-t from-[#5B8A3C] to-[#8EB665]'
                            : 'bg-gradient-to-t from-[#2D5A34] to-[#5B8A3C]'
                        }`}
                        style={{ height: `${heightPercent}%` }}
                      />
                    </div>
                    <span
                      className={`text-xs font-semibold ${
                        isHighlight ? 'text-[#8EB665] font-bold' : 'text-[#9BAE9A]'
                      }`}
                    >
                      {item.day}
                    </span>
                  </div>
                );
              }) || (
                <div className="flex w-full items-center justify-center text-xs text-[#9BAE9A]">
                  Loading velocity telemetry...
                </div>
              )}
            </div>

            <div className="mt-4 flex items-center justify-between border-t border-[#2E3B32] pt-3 text-xs text-[#9BAE9A]">
              <span>Daily Target Velocity: 500h across network</span>
              <span className="font-semibold text-[#8EB665]">Daily Average: 611.5h</span>
            </div>
          </div>

          {/* Live OTP & Session Queue (1 col) */}
          <div className="rounded-3xl border border-[#2E3B32] bg-[#1B231D] p-6">
            <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
              <div>
                <h2 className="font-bubble text-lg font-bold text-[#F0F4E8]">Live OTP Monitor</h2>
                <p className="text-xs text-[#9BAE9A]">Real-time student authentication stream</p>
              </div>
              <span className="flex items-center gap-1.5 rounded-full border border-[#2E3B32] bg-[#222B25] px-2.5 py-0.5 text-[10.5px] font-bold text-[#34C759]">
                <Activity className="h-3 w-3 animate-pulse" />
                <span>LIVE</span>
              </span>
            </div>

            <div className="mt-4 space-y-3">
              {metrics?.recentOtpChallenges?.map((otp: any, idx: number) => (
                <div
                  key={idx}
                  className="rounded-2xl border border-[#2E3B32] bg-[#222B25] p-3.5 transition-all hover:border-[#8EB665]/40"
                >
                  <div className="flex items-center justify-between">
                    <span className="font-mono text-sm font-extrabold tracking-widest text-[#8EB665]">
                      {otp.code}
                    </span>
                    <span
                      className={`text-[10px] font-bold ${
                        otp.isUsed
                          ? 'text-[#34C759]'
                          : otp.expiresInSeconds < 60
                          ? 'text-[#FF453A]'
                          : 'text-[#FF9500]'
                      }`}
                    >
                      {otp.isUsed ? '[VERIFIED]' : `${otp.expiresInSeconds}s left`}
                    </span>
                  </div>
                  <p className="mt-1 truncate text-xs text-[#F0F4E8]">{otp.email}</p>
                  {!otp.isUsed && (
                    <button className="mt-2.5 w-full rounded-xl bg-[#8EB665] py-1.5 text-xs font-bold text-[#131715] transition-all hover:bg-[#A8CF80]">
                      One-Click Manual Verify
                    </button>
                  )}
                </div>
              ))}
            </div>

            <div className="mt-4 border-t border-[#2E3B32] pt-3">
              <Link
                href="/audit-logs"
                className="flex items-center justify-center gap-1.5 text-xs font-semibold text-[#8EB665] hover:underline"
              >
                <span>Inspect full auth challenges</span>
                <ArrowUpRight className="h-3.5 w-3.5" />
              </Link>
            </div>
          </div>
        </div>

        {/* 3. Coursework Split & Recent Activity Row */}
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
          {/* Subject Distribution */}
          <div className="rounded-3xl border border-[#2E3B32] bg-[#1B231D] p-6">
            <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
              <div>
                <h2 className="font-bubble text-lg font-bold text-[#F0F4E8]">
                  Coursework Split
                </h2>
                <p className="text-xs text-[#9BAE9A]">Active academic sprint allocation</p>
              </div>
              <span className="text-xs font-bold text-[#8EB665]">5 Subjects</span>
            </div>

            <div className="mt-4 space-y-3">
              {metrics?.categoryBreakdown?.map((cat: any, idx: number) => {
                const colors = ['#8EB665', '#5856D6', '#FF9500', '#32ADE6', '#FF6B6B'];
                const color = colors[idx % colors.length];

                return (
                  <div key={cat.category} className="space-y-1">
                    <div className="flex items-center justify-between text-xs">
                      <span className="font-medium text-[#F0F4E8] truncate max-w-[180px]">
                        {cat.category}
                      </span>
                      <span className="font-bold text-[#9BAE9A]">{cat.percentage}%</span>
                    </div>
                    <div className="h-2 w-full rounded-full bg-[#222B25] overflow-hidden">
                      <div
                        className="h-full rounded-full transition-all duration-500"
                        style={{ width: `${cat.percentage}%`, backgroundColor: color }}
                      />
                    </div>
                  </div>
                );
              })}
            </div>
          </div>

          {/* Recent Operational Activity (2 cols) */}
          <div className="rounded-3xl border border-[#2E3B32] bg-[#1B231D] p-6 lg:col-span-2">
            <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
              <div>
                <h2 className="font-bubble text-lg font-bold text-[#F0F4E8]">
                  Recent Operational Activity
                </h2>
                <p className="text-xs text-[#9BAE9A]">Live events across students & economy</p>
              </div>
              <Link
                href="/audit-logs"
                className="text-xs font-semibold text-[#8EB665] hover:underline"
              >
                View Audit Trail
              </Link>
            </div>

            <div className="mt-4 space-y-3">
              {metrics?.recentActivity?.map((act: any) => (
                <div
                  key={act.id}
                  className="flex items-center justify-between rounded-2xl border border-[#2E3B32] bg-[#222B25] p-3.5 transition-all hover:border-[#8EB665]/40"
                >
                  <div className="flex items-center gap-3">
                    <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-[#1B231D] border border-[#2E3B32] text-[#8EB665]">
                      {act.type === 'student' ? (
                        <Users className="h-4 w-4" />
                      ) : act.type === 'store' ? (
                        <Sparkles className="h-4 w-4" />
                      ) : act.type === 'squad' ? (
                        <Zap className="h-4 w-4" />
                      ) : (
                        <ShieldCheck className="h-4 w-4" />
                      )}
                    </div>
                    <div>
                      <p className="text-xs font-bold text-[#F0F4E8]">{act.actor}</p>
                      <p className="text-[11px] text-[#9BAE9A]">{act.action}</p>
                    </div>
                  </div>
                  <span className="text-[10.5px] font-medium text-[#9BAE9A]">{act.timeAgo}</span>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* 4. Quick Action Launcher */}
        <div className="rounded-3xl border border-[#2E3B32] bg-gradient-to-r from-[#1B231D] via-[#222B25] to-[#1B231D] p-6">
          <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
            <div>
              <h2 className="font-bubble text-lg font-bold text-[#F0F4E8]">
                Quick Management Actions
              </h2>
              <p className="text-xs text-[#9BAE9A]">
                Direct administrative shortcuts for scholar support & curriculum drops
              </p>
            </div>
            <div className="flex flex-wrap gap-2.5">
              <Link
                href="/students"
                className="rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] transition-all hover:bg-[#A8CF80]"
              >
                + Register Student
              </Link>
              <Link
                href="/store"
                className="rounded-xl border border-[#2E3B32] bg-[#222B25] px-4 py-2 text-xs font-bold text-[#F0F4E8] transition-all hover:border-[#8EB665]"
              >
                + Create Store Item
              </Link>
              <Link
                href="/institutions"
                className="rounded-xl border border-[#2E3B32] bg-[#222B25] px-4 py-2 text-xs font-bold text-[#F0F4E8] transition-all hover:border-[#8EB665]"
              >
                + Add University Campus
              </Link>
              <Link
                href="/avatar-studio"
                className="rounded-xl border border-[#2E3B32] bg-[#222B25] px-4 py-2 text-xs font-bold text-[#F0F4E8] transition-all hover:border-[#8EB665]"
              >
                + Deploy Avatar Drop
              </Link>
            </div>
          </div>
        </div>
      </div>
    </AdminShell>
  );
}
