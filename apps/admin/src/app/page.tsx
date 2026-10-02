import React from 'react';

export default function AdminDashboardPage() {
  return (
    <main className="min-h-screen bg-[#121415] p-8 text-[#f5f5f5]">
      {/* Top Header */}
      <header className="mb-8 flex items-center justify-between border-b border-[#2e3235] pb-6">
        <div className="flex items-center gap-3">
          <div className="h-4 w-4 rounded bg-[#b8eb46]" />
          <div>
            <h1 className="text-2xl font-bold tracking-tight">Syncra SuperAdmin CRM</h1>
            <p className="text-sm text-[#9e9e9e]">Multi-Tenant Student Telemetry & Operational Control Center</p>
          </div>
        </div>
        <div className="flex items-center gap-4">
          <span className="rounded-full border border-[#2e3235] bg-[#1b1d1e] px-3 py-1 text-xs font-semibold text-[#b8eb46]">
            [SYSTEM ONLINE]
          </span>
          <span className="text-sm text-[#9e9e9e]">PTUT Software Engineering</span>
        </div>
      </header>

      {/* Metrics Bento Grid */}
      <div className="mb-8 grid grid-cols-1 gap-6 md:grid-cols-4">
        <div className="rounded-2xl border border-[#2e3235] bg-[#1b1d1e] p-5">
          <p className="text-xs font-semibold uppercase tracking-wider text-[#9e9e9e]">Verified Students</p>
          <p className="mt-2 text-3xl font-bold text-[#f5f5f5]">1,248</p>
          <p className="mt-1 text-xs text-[#b8eb46]">+12% this week</p>
        </div>
        <div className="rounded-2xl border border-[#2e3235] bg-[#1b1d1e] p-5">
          <p className="text-xs font-semibold uppercase tracking-wider text-[#9e9e9e]">Active Streaks</p>
          <p className="mt-2 text-3xl font-bold text-[#f5f5f5]">984</p>
          <p className="mt-1 text-xs text-[#d6eaa8]">88% Streak Health</p>
        </div>
        <div className="rounded-2xl border border-[#2e3235] bg-[#1b1d1e] p-5">
          <p className="text-xs font-semibold uppercase tracking-wider text-[#9e9e9e]">Syncra Plus Subscribers</p>
          <p className="mt-2 text-3xl font-bold text-[#b8eb46]">312</p>
          <p className="mt-1 text-xs text-[#9e9e9e]">Tier 1 Monetization</p>
        </div>
        <div className="rounded-2xl border border-[#2e3235] bg-[#1b1d1e] p-5">
          <p className="text-xs font-semibold uppercase tracking-wider text-[#9e9e9e]">Sync Queue Health</p>
          <p className="mt-2 text-3xl font-bold text-[#f5f5f5]">99.98%</p>
          <p className="mt-1 text-xs text-[#b8eb46]">Zero Latency FIFO</p>
        </div>
      </div>

      {/* Live OTP Terminal & Student Roster */}
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        {/* Live OTP Terminal */}
        <div className="rounded-2xl border border-[#2e3235] bg-[#1b1d1e] p-6 lg:col-span-1">
          <div className="mb-4 flex items-center justify-between">
            <h2 className="text-lg font-bold text-[#f5f5f5]">Live OTP Monitor</h2>
            <span className="text-xs font-mono text-[#b8eb46]">[LIVE FEED]</span>
          </div>
          <div className="space-y-3">
            <div className="rounded-xl border border-[#2e3235] bg-[#222527] p-4">
              <div className="flex items-center justify-between">
                <span className="font-mono text-sm font-bold text-[#b8eb46]">849201</span>
                <span className="text-xs text-[#9e9e9e]">4m 52s left</span>
              </div>
              <p className="mt-1 text-xs text-[#f5f5f5]">24-st-038@students.ptut.edu.pk</p>
              <button className="mt-3 w-full rounded-lg bg-[#b8eb46] py-2 text-xs font-bold text-[#121415] hover:opacity-90">
                One-Click Manual Verify
              </button>
            </div>
          </div>
        </div>

        {/* Student Roster Table */}
        <div className="rounded-2xl border border-[#2e3235] bg-[#1b1d1e] p-6 lg:col-span-2">
          <div className="mb-4 flex items-center justify-between">
            <h2 className="text-lg font-bold text-[#f5f5f5]">Verified Student Roster</h2>
            <span className="text-xs text-[#9e9e9e]">Showing recent entries</span>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead>
                <tr className="border-b border-[#2e3235] text-xs uppercase text-[#9e9e9e]">
                  <th className="pb-3">Student Name</th>
                  <th className="pb-3">Roll No</th>
                  <th className="pb-3">Major</th>
                  <th className="pb-3">Streak</th>
                  <th className="pb-3">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#2e3235] text-xs">
                <tr>
                  <td className="py-3 font-medium text-[#f5f5f5]">Zain-Ul-Abedin</td>
                  <td className="py-3 font-mono text-[#9e9e9e]">24-ST-038</td>
                  <td className="py-3 text-[#9e9e9e]">Software Engineering</td>
                  <td className="py-3 font-bold text-[#b8eb46]">14 Days</td>
                  <td className="py-3 text-[#b8eb46]">[VERIFIED]</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </main>
  );
}
