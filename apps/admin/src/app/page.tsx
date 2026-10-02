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
  TrendingUp,
  ShieldCheck,
  Send,
  UserCheck,
  Award,
  ArrowRight,
  Info,
  CheckCircle2,
  Calendar,
} from 'lucide-react';

export default function ExecutiveOverviewPage() {
  const [metrics, setMetrics] = useState<any>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [hoveredDay, setHoveredDay] = useState<string | null>(null);
  const [activeRange, setActiveRange] = useState<'7d' | '30d' | 'semester'>('7d');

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
      title="Executive Overview"
      subtitle="Academic Operations, Student Momentum & Sparks Economy"
      onRefresh={fetchMetrics}
      isRefreshing={isRefreshing}
    >
      <div className="space-y-8">
        {/* 1. Top Metric Cards */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
          <MetricCard
            title="Enrolled Scholars"
            value={metrics ? metrics.totalStudents.toString() : '1'}
            subtitle="Verified Student (PTUT)"
            change="100% Active"
            changeType="positive"
            tooltip="Total verified students currently enrolled in the academic network"
            isImportant={true}
            icon={Users}
            iconColor="#5B8A3C"
            href="/students"
            sparkline={[1, 1, 1, 1, 1, 1, 1]}
          />
          <MetricCard
            title="Active Streaks"
            value={metrics ? `${metrics.activeStreaks}` : '1'}
            subtitle="14-Day Velocity"
            change="100% Retention"
            changeType="positive"
            tooltip="Active habit streaks currently maintained without breaking"
            icon={Flame}
            iconColor="#FF9500"
            href="/habits"
            sparkline={[8, 10, 11, 12, 13, 14, 14]}
          />
          <MetricCard
            title="Total Study Hours"
            value={metrics ? `${metrics.totalStudyHours}h` : '48.5h'}
            subtitle="Pomodoro Deep Work"
            change="+6.5h today"
            changeType="positive"
            tooltip="Aggregated deep work study sessions tracked via the Pomodoro timer"
            icon={Clock}
            iconColor="#32ADE6"
            href="/audit-logs"
            sparkline={[6.5, 8.2, 7.0, 9.4, 7.5, 5.0, 4.9]}
          />
          <MetricCard
            title="Sparks Economy"
            value={metrics ? metrics.sparksInCirculation.toLocaleString() : '2,450'}
            subtitle="In Student Ledgers"
            change="Active Balance"
            changeType="neutral"
            tooltip="Total in-app Sparks currently held in student accounts"
            icon={Sparkles}
            iconColor="#5856D6"
            href="/store"
            sparkline={[1800, 1950, 2100, 2250, 2350, 2400, 2450]}
          />
        </div>

        {/* 2. Interactive Charts Section */}
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
          {/* Weekly Study Hours Velocity (2 cols) */}
          <div className="rounded-3xl border-2 border-[#5B8A3C] dark:border-[#8EB665] bg-white dark:bg-[#1B231D] p-6 shadow-sm lg:col-span-2">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4 gap-3">
              <div>
                <div className="flex items-center gap-2">
                  <h2 className="text-lg font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    Study Hours Velocity
                  </h2>
                  <span title="Daily logged focus time across study modules" className="text-[#5F7362] dark:text-[#9BAE9A] cursor-help">
                    <Info className="h-4 w-4" />
                  </span>
                </div>
                <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                  Daily deep focus sprints tracked on mobile companion
                </p>
              </div>

              {/* Time Range Toggle */}
              <div className="flex items-center rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-1 text-xs font-semibold">
                <button
                  onClick={() => setActiveRange('7d')}
                  className={`rounded-lg px-3 py-1 transition-all ${
                    activeRange === '7d'
                      ? 'bg-white dark:bg-[#131715] text-[#5B8A3C] dark:text-[#8EB665] shadow-xs font-bold'
                      : 'text-[#5F7362] dark:text-[#9BAE9A]'
                  }`}
                >
                  7 Days
                </button>
                <button
                  onClick={() => setActiveRange('30d')}
                  className={`rounded-lg px-3 py-1 transition-all ${
                    activeRange === '30d'
                      ? 'bg-white dark:bg-[#131715] text-[#5B8A3C] dark:text-[#8EB665] shadow-xs font-bold'
                      : 'text-[#5F7362] dark:text-[#9BAE9A]'
                  }`}
                >
                  30 Days
                </button>
                <button
                  onClick={() => setActiveRange('semester')}
                  className={`rounded-lg px-3 py-1 transition-all ${
                    activeRange === 'semester'
                      ? 'bg-white dark:bg-[#131715] text-[#5B8A3C] dark:text-[#8EB665] shadow-xs font-bold'
                      : 'text-[#5F7362] dark:text-[#9BAE9A]'
                  }`}
                >
                  Semester
                </button>
              </div>
            </div>

            {/* Interactive Bar Chart */}
            <div className="mt-6">
              <div className="flex h-52 items-end justify-between gap-3 px-2">
                {metrics?.weeklyVelocityChart?.map((item: any) => {
                  const maxVal = 12;
                  const heightPercent = Math.min(100, Math.max(15, Math.round((item.hours / maxVal) * 100)));
                  const isHovered = hoveredDay === item.day;

                  return (
                    <div
                      key={item.day}
                      onMouseEnter={() => setHoveredDay(item.day)}
                      onMouseLeave={() => setHoveredDay(null)}
                      className="group flex flex-1 flex-col items-center gap-2 cursor-pointer"
                    >
                      {/* Hover Tooltip Value */}
                      <div
                        className={`rounded-md px-2 py-0.5 text-[11px] font-bold transition-all ${
                          isHovered
                            ? 'bg-[#5B8A3C] text-white shadow-sm scale-110'
                            : 'bg-[#F6F8F5] dark:bg-[#222B25] text-[#5F7362] dark:text-[#9BAE9A]'
                        }`}
                      >
                        {item.hours}h
                      </div>

                      {/* Bar Column */}
                      <div className="relative w-full rounded-xl bg-[#F6F8F5] dark:bg-[#222B25] h-36 overflow-hidden flex items-end border border-[#E2E8DF] dark:border-[#2E3B32]">
                        <div
                          className={`w-full rounded-t-lg transition-all duration-300 ${
                            isHovered
                              ? 'bg-[#5B8A3C] dark:bg-[#8EB665]'
                              : 'bg-[#8EB665] dark:bg-[#5B8A3C]'
                          }`}
                          style={{ height: `${heightPercent}%` }}
                        />
                      </div>

                      {/* Day Label */}
                      <span
                        className={`text-xs font-semibold ${
                          isHovered
                            ? 'text-[#5B8A3C] dark:text-[#8EB665] font-bold'
                            : 'text-[#5F7362] dark:text-[#9BAE9A]'
                        }`}
                      >
                        {item.day}
                      </span>
                    </div>
                  );
                }) || (
                  <div className="flex w-full items-center justify-center text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                    Loading study velocity...
                  </div>
                )}
              </div>

              {/* Chart Summary Footer */}
              <div className="mt-4 flex items-center justify-between border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-3 text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                <span>Daily Average: 6.9 hours/day</span>
                <span className="font-semibold text-[#5B8A3C] dark:text-[#8EB665]">
                  Peak Focus: Thursday (9.4h)
                </span>
              </div>
            </div>
          </div>

          {/* Academic Coursework Split (1 col) */}
          <div className="rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-sm flex flex-col justify-between">
            <div>
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
                <div>
                  <h2 className="text-lg font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    Subject Distribution
                  </h2>
                  <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                    Study time allocated by academic course
                  </p>
                </div>
              </div>

              {/* Progress Breakdown */}
              <div className="mt-5 space-y-4">
                {metrics?.categoryBreakdown?.map((item: any, idx: number) => {
                  const colors = ['#5B8A3C', '#32ADE6', '#FF9500', '#5856D6'];
                  const color = colors[idx % colors.length];

                  return (
                    <div key={item.category} className="space-y-1.5">
                      <div className="flex items-center justify-between text-xs">
                        <span className="font-semibold text-[#151C16] dark:text-[#F0F4E8] truncate max-w-[180px]">
                          {item.category}
                        </span>
                        <span className="font-bold" style={{ color }}>
                          {item.percentage}% ({item.count} sessions)
                        </span>
                      </div>
                      <div className="h-2.5 w-full rounded-full bg-[#F6F8F5] dark:bg-[#222B25] overflow-hidden border border-[#E2E8DF] dark:border-[#2E3B32]">
                        <div
                          className="h-full rounded-full transition-all duration-500"
                          style={{ width: `${item.percentage}%`, backgroundColor: color }}
                        />
                      </div>
                    </div>
                  );
                }) || (
                  <div className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                    Loading course distribution...
                  </div>
                )}
              </div>
            </div>

            <div className="mt-6 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3 text-xs flex items-center justify-between">
              <span className="text-[#5F7362] dark:text-[#9BAE9A]">Primary Focus</span>
              <span className="font-bold text-[#5B8A3C] dark:text-[#8EB665]">
                Software Architecture
              </span>
            </div>
          </div>
        </div>

        {/* 3. Primary Student Scholar Card & Quick Actions */}
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
          {/* Primary Student Hero Card (2 cols) */}
          <div className="rounded-3xl border-2 border-[#5B8A3C] dark:border-[#8EB665] bg-white dark:bg-[#1B231D] p-6 shadow-sm lg:col-span-2">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4 gap-3">
              <div>
                <span className="rounded-full bg-[#E8F2D8] dark:bg-[#222B25] px-3 py-1 text-[11px] font-bold text-[#5B8A3C] dark:text-[#8EB665] border border-[#5B8A3C]/30">
                  Primary Scholar Profile
                </span>
                <h3 className="mt-2 text-xl font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  Zain Ul Abedin
                </h3>
                <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                  Roll No: 24-ST-038 · Punjab Tianjin University of Technology
                </p>
              </div>

              <Link
                href="/students"
                className="inline-flex items-center gap-2 rounded-xl bg-[#5B8A3C] px-4 py-2.5 text-xs font-bold text-white transition-colors hover:bg-[#4d7532] shadow-sm"
              >
                <UserCheck className="h-4 w-4" />
                <span>Manage Student</span>
                <ArrowRight className="h-3.5 w-3.5" />
              </Link>
            </div>

            {/* Scholar Attributes Grid */}
            <div className="mt-5 grid grid-cols-2 sm:grid-cols-4 gap-3">
              <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3 text-center">
                <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                  Current Streak
                </p>
                <p className="mt-1 text-xl font-extrabold text-[#FF9500]">14 Days</p>
              </div>
              <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3 text-center">
                <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                  Sparks Wallet
                </p>
                <p className="mt-1 text-xl font-extrabold text-[#5856D6]">2,450</p>
              </div>
              <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3 text-center">
                <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                  Streak Shields
                </p>
                <p className="mt-1 text-xl font-extrabold text-[#34C759]">2 / 2</p>
              </div>
              <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3 text-center">
                <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                  Membership
                </p>
                <p className="mt-1 text-xl font-extrabold text-[#5B8A3C] dark:text-[#8EB665]">Pro VIP</p>
              </div>
            </div>

            <div className="mt-4 flex items-center justify-between border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-3 text-xs text-[#5F7362] dark:text-[#9BAE9A]">
              <span className="flex items-center gap-1.5">
                <CheckCircle2 className="h-4 w-4 text-[#34C759]" />
                <span>Academic credentials verified by PTUT administration</span>
              </span>
              <span>Major: Software Engineering Technology (2024-2028)</span>
            </div>
          </div>

          {/* System Telemetry & Quick Notification Dispatch (1 col) */}
          <div className="rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-sm flex flex-col justify-between">
            <div>
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  System Status
                </h3>
                <span className="flex items-center gap-1.5 rounded-full bg-[#E8F2D8] dark:bg-[#222B25] px-2.5 py-0.5 text-[11px] font-bold text-[#5B8A3C] dark:text-[#8EB665] border border-[#5B8A3C]/30">
                  [SYSTEM ONLINE]
                </span>
              </div>

              <div className="mt-4 space-y-2.5 text-xs">
                <div className="flex items-center justify-between rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5">
                  <span className="text-[#5F7362] dark:text-[#9BAE9A]">API Response Latency</span>
                  <span className="font-bold text-[#5B8A3C] dark:text-[#8EB665]">12.4 ms</span>
                </div>
                <div className="flex items-center justify-between rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5">
                  <span className="text-[#5F7362] dark:text-[#9BAE9A]">Database Gateway</span>
                  <span className="font-bold text-[#34C759]">[CONNECTED]</span>
                </div>
                <div className="flex items-center justify-between rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5">
                  <span className="text-[#5F7362] dark:text-[#9BAE9A]">Security Layer</span>
                  <span className="font-bold text-[#151C16] dark:text-[#F0F4E8]">JWT Edge Guard</span>
                </div>
              </div>
            </div>

            <div className="mt-6 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
              <Link
                href="/audit-logs"
                className="flex w-full items-center justify-center gap-2 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] py-2.5 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#5B8A3C] hover:text-[#151C16] dark:hover:text-[#F0F4E8] transition-colors shadow-sm"
              >
                <span>View Full Activity Log</span>
                <ArrowRight className="h-3.5 w-3.5" />
              </Link>
            </div>
          </div>
        </div>
      </div>
    </AdminShell>
  );
}
