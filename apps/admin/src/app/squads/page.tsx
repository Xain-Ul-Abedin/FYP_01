'use client';

import React, { useState, useEffect } from 'react';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import { SquadDTO } from '@/services/squadService';
import {
  Users2,
  Search,
  Plus,
  Trophy,
  Crown,
  Clock,
  Sparkles,
  Flame,
  Target,
  Trash2,
  CheckCircle2,
  X,
  Building2,
} from 'lucide-react';

export default function SquadsPage() {
  const [squads, setSquads] = useState<SquadDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);

  const [formData, setFormData] = useState<{
    name: string;
    tagline: string;
    university: string;
    department: string;
    leaderName: string;
    weeklyTargetHours: number;
    maxMembers: number;
  }>({
    name: '',
    tagline: '',
    university: 'Punjab Tianjin University of Technology',
    department: 'Software Engineering Technology',
    leaderName: 'Zain Ul Abedin',
    weeklyTargetHours: 40,
    maxMembers: 8,
  });

  const fetchSquads = async () => {
    setLoading(true);
    try {
      const res = await fetch('/api/admin/squads');
      const json = await res.json();
      if (json.success) {
        setSquads(json.data);
      }
    } catch (err) {
      console.error('Failed to load squads', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchSquads();
  }, []);

  const handleCreateSquad = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const res = await fetch('/api/admin/squads', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(formData),
      });
      const json = await res.json();
      if (json.success) {
        setSquads((prev) => [...prev, json.data]);
        setIsAddModalOpen(false);
      }
    } catch (err) {
      console.error('Error creating squad', err);
    }
  };

  const handleDeleteSquad = async (id: string) => {
    if (!confirm('Disband this study squad room?')) return;
    try {
      const res = await fetch(`/api/admin/squads?id=${id}`, { method: 'DELETE' });
      const json = await res.json();
      if (json.success) {
        setSquads((prev) => prev.filter((s) => s.id !== id));
      }
    } catch (err) {
      console.error('Error deleting squad', err);
    }
  };

  const filteredSquads = squads.filter(
    (sq) =>
      sq.name.toLowerCase().includes(search.toLowerCase()) ||
      sq.leaderName.toLowerCase().includes(search.toLowerCase()) ||
      sq.tagline.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <AdminShell
      title="Study Squads & Campus Leaderboard"
      subtitle="Collaborative Focus Pods, Weekly Target Telemetry & Sparks Bounty Pools"
      onRefresh={fetchSquads}
      isRefreshing={loading}
    >
      <div className="space-y-8">
        {/* KPI Strip */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-3">
          <MetricCard
            title="Active Study Squads"
            value={squads.length.toString()}
            subtitle="Campus Study Pods"
            isImportant={true}
            icon={Users2}
            iconColor="#5B8A3C"
          />
          <MetricCard
            title="Avg Target Hours"
            value="45h / week"
            subtitle="Study Commitment"
            icon={Target}
            iconColor="#FF9500"
          />
          <MetricCard
            title="Top Ranking Leader"
            value="Zain Ul Abedin"
            subtitle="Code Alchemists (PTUT)"
            icon={Trophy}
            iconColor="#32ADE6"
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
              placeholder="Search squads by name, leader, or study focus..."
              className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] pl-10 pr-4 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/60 dark:placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#5B8A3C]"
            />
          </div>

          <button
            onClick={() => {
              setFormData({
                name: '',
                tagline: '',
                university: 'Punjab Tianjin University of Technology',
                department: 'Software Engineering Technology',
                leaderName: 'Zain Ul Abedin',
                weeklyTargetHours: 40,
                maxMembers: 8,
              });
              setIsAddModalOpen(true);
            }}
            className="flex h-10 items-center gap-2 rounded-xl bg-[#5B8A3C] px-4 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
          >
            <Plus className="h-4 w-4" />
            <span>Create Squad Pod</span>
          </button>
        </div>

        {/* Squads Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          {filteredSquads.map((squad) => (
            <div
              key={squad.id}
              className={`rounded-3xl bg-white dark:bg-[#1B231D] p-6 shadow-sm flex flex-col justify-between transition-all ${
                squad.rank === 1
                  ? 'border-2 border-[#5B8A3C] dark:border-[#8EB665]'
                  : 'border border-[#E2E8DF] dark:border-[#2E3B32]'
              }`}
            >
              <div>
                <div className="flex items-start justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
                  <div className="flex items-center gap-3">
                    <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-[#5B8A3C] text-sm font-bold text-white shadow-sm">
                      #{squad.rank}
                    </div>
                    <div>
                      <div className="flex items-center gap-2">
                        <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                          {squad.name}
                        </h3>
                        {squad.rank === 1 && (
                          <span className="flex items-center gap-1 rounded-full bg-[#FF9500]/10 px-2 py-0.5 text-[10.5px] font-bold text-[#FF9500] border border-[#FF9500]/30">
                            <Crown className="h-3 w-3" />
                            <span>Rank #1 Podium</span>
                          </span>
                        )}
                      </div>
                      <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                        Leader: {squad.leaderName} · {squad.university}
                      </p>
                    </div>
                  </div>

                  <button
                    onClick={() => handleDeleteSquad(squad.id)}
                    className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A] hover:text-[#FF453A]"
                    title="Disband Squad"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>

                <p className="mt-3 text-xs text-[#5F7362] dark:text-[#9BAE9A] italic">
                  "{squad.tagline}"
                </p>

                {/* Squad Metrics */}
                <div className="mt-4 grid grid-cols-3 gap-2 text-center text-xs">
                  <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5">
                    <p className="text-[10.5px] font-bold text-[#5F7362] dark:text-[#9BAE9A]">Scholars</p>
                    <p className="mt-0.5 font-bold text-[#151C16] dark:text-[#F0F4E8]">
                      {squad.membersCount} / {squad.maxMembers}
                    </p>
                  </div>
                  <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5">
                    <p className="text-[10.5px] font-bold text-[#5F7362] dark:text-[#9BAE9A]">Weekly Goal</p>
                    <p className="mt-0.5 font-bold text-[#5B8A3C] dark:text-[#8EB665]">
                      {squad.completedHoursThisWeek}h / {squad.weeklyTargetHours}h
                    </p>
                  </div>
                  <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5">
                    <p className="text-[10.5px] font-bold text-[#5F7362] dark:text-[#9BAE9A]">Bounty Pool</p>
                    <p className="mt-0.5 font-bold text-[#5856D6]">
                      {squad.totalSparksEarned}
                    </p>
                  </div>
                </div>
              </div>

              {/* Progress */}
              <div className="mt-5 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-3">
                <div className="flex items-center justify-between text-xs">
                  <span className="text-[#5F7362] dark:text-[#9BAE9A]">Weekly Focus Target</span>
                  <span className="font-bold text-[#5B8A3C] dark:text-[#8EB665]">
                    {Math.round((squad.completedHoursThisWeek / squad.weeklyTargetHours) * 100)}% Complete
                  </span>
                </div>
                <div className="mt-1.5 h-2 w-full rounded-full bg-[#F6F8F5] dark:bg-[#222B25] overflow-hidden border border-[#E2E8DF] dark:border-[#2E3B32]">
                  <div
                    className="h-full rounded-full bg-[#5B8A3C] dark:bg-[#8EB665]"
                    style={{
                      width: `${Math.min(
                        100,
                        Math.round((squad.completedHoursThisWeek / squad.weeklyTargetHours) * 100)
                      )}%`,
                    }}
                  />
                </div>
              </div>
            </div>
          ))}
        </div>

        {/* Modal: Add Squad */}
        {isAddModalOpen && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-lg rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  Create Study Squad Pod
                </h3>
                <button
                  onClick={() => setIsAddModalOpen(false)}
                  className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={handleCreateSquad} className="mt-4 space-y-4 text-xs">
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Squad Name</label>
                  <input
                    type="text"
                    required
                    placeholder="e.g. Code Alchemists"
                    value={formData.name}
                    onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Squad Motto / Tagline</label>
                  <input
                    type="text"
                    required
                    placeholder="e.g. Deep Work & Algorithmic Problem Solving"
                    value={formData.tagline}
                    onChange={(e) => setFormData({ ...formData, tagline: e.target.value })}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Leader Name</label>
                    <input
                      type="text"
                      required
                      value={formData.leaderName}
                      onChange={(e) => setFormData({ ...formData, leaderName: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Weekly Target (Hours)</label>
                    <input
                      type="number"
                      required
                      value={formData.weeklyTargetHours}
                      onChange={(e) =>
                        setFormData({ ...formData, weeklyTargetHours: parseInt(e.target.value) || 40 })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                <div className="flex items-center justify-end gap-3 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                  <button
                    type="button"
                    onClick={() => setIsAddModalOpen(false)}
                    className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#5B8A3C] px-5 py-2 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
                  >
                    Launch Squad
                  </button>
                </div>
              </form>
            </div>
          </div>
        )}
      </div>
    </AdminShell>
  );
}
