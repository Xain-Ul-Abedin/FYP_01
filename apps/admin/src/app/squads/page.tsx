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
  Sparkles,
  Clock,
  Building2,
  Flame,
  Edit,
  Trash2,
  CheckCircle2,
  RefreshCw,
  X,
  Shield,
} from 'lucide-react';

export default function SquadsPage() {
  const [squads, setSquads] = useState<SquadDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [universityFilter, setUniversityFilter] = useState('All');

  // Modals
  const [selectedSquad, setSelectedSquad] = useState<SquadDTO | null>(null);
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);

  // Form State
  const [formData, setFormData] = useState({
    name: '',
    tagline: '',
    university: 'Punjab Tianjin University of Technology',
    department: 'Software Engineering Technology',
    leaderName: '',
    maxMembers: 8,
    weeklyTargetHours: 40,
  });

  const fetchSquads = async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      if (search) params.append('search', search);
      if (universityFilter !== 'All') params.append('university', universityFilter);

      const res = await fetch(`/api/admin/squads?${params.toString()}`);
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
  }, [universityFilter]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    fetchSquads();
  };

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

  const handleUpdateSquad = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedSquad) return;
    try {
      const res = await fetch('/api/admin/squads', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: selectedSquad.id, ...formData }),
      });
      const json = await res.json();
      if (json.success) {
        setSquads((prev) =>
          prev.map((s) => (s.id === selectedSquad.id ? json.data : s))
        );
        setIsEditModalOpen(false);
      }
    } catch (err) {
      console.error('Error updating squad', err);
    }
  };

  const handleDeleteSquad = async (id: string) => {
    if (!window.confirm('Are you sure you want to disband this study squad?')) return;
    try {
      const res = await fetch(`/api/admin/squads?id=${id}`, {
        method: 'DELETE',
      });
      const json = await res.json();
      if (json.success) {
        setSquads((prev) => prev.filter((s) => s.id !== id));
      }
    } catch (err) {
      console.error('Error deleting squad', err);
    }
  };

  const totalSquads = squads.length;
  const totalScholarsInSquads = squads.reduce((sum, s) => sum + s.membersCount, 0);
  const totalFocusHours = squads.reduce((sum, s) => sum + s.completedHoursThisWeek, 0);

  // Top 3 Podium
  const topSquads = squads.slice(0, 3);

  const getPodiumBadge = (rank: number) => {
    if (rank === 1) return { color: '#FFD60A', label: 'GOLD #1' };
    if (rank === 2) return { color: '#D1D5DB', label: 'SILVER #2' };
    if (rank === 3) return { color: '#CD7F32', label: 'BRONZE #3' };
    return { color: '#8EB665', label: `#${rank}` };
  };

  return (
    <AdminShell>
      <div className="space-y-6">
        {/* Header */}
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 className="font-bubble text-2xl font-bold tracking-tight text-[#F0F4E8] sm:text-3xl">
              Study Squads & Rank Leaderboards
            </h1>
            <p className="text-xs text-[#9BAE9A]">
              Collaborative student study cohorts, weekly focus velocity targets, and campus leaderboard standing.
            </p>
          </div>
          <div className="flex items-center gap-3">
            <button
              onClick={() => fetchSquads()}
              className="flex items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#1B231D] px-3.5 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${loading ? 'animate-spin' : ''}`} />
              <span>Refresh</span>
            </button>
            <button
              onClick={() => {
                setFormData({
                  name: '',
                  tagline: 'Deep work & syllabus mastery sprint',
                  university: 'Punjab Tianjin University of Technology',
                  department: 'Software Engineering Technology',
                  leaderName: '',
                  maxMembers: 8,
                  weeklyTargetHours: 40,
                });
                setIsAddModalOpen(true);
              }}
              className="flex items-center gap-2 rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] shadow-md shadow-[#8EB665]/20 hover:bg-[#7ea457]"
            >
              <Plus className="h-4 w-4" />
              <span>Charter Squad</span>
            </button>
          </div>
        </div>

        {/* KPIs */}
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
          <MetricCard
            title="Active Study Squads"
            value={totalSquads.toString()}
            subtitle="Cross-campus cohorts"
            icon={Users2}
            badge="Chartered"
            badgeType="neutral"
          />
          <MetricCard
            title="Scholars in Squads"
            value={totalScholarsInSquads.toString()}
            subtitle="Accountability members"
            icon={Shield}
            badge="+22% this month"
            badgeType="positive"
          />
          <MetricCard
            title="Weekly Focus Logged"
            value={`${totalFocusHours.toFixed(1)} hrs`}
            subtitle="Pomodoro focus time"
            icon={Clock}
            badge="Leader: 64.5 hrs"
            badgeType="positive"
          />
        </div>

        {/* Podium Showcase (Top 3) */}
        <div className="space-y-3">
          <div className="flex items-center gap-2">
            <Trophy className="h-4 w-4 text-[#FFD60A]" />
            <h2 className="font-bubble text-base font-bold text-[#F0F4E8]">Campus Leaderboard Podium</h2>
          </div>

          <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
            {topSquads.map((squad) => {
              const badge = getPodiumBadge(squad.rank);
              const progressPct = Math.round((squad.completedHoursThisWeek / squad.weeklyTargetHours) * 100);

              return (
                <div
                  key={squad.id}
                  className="relative flex flex-col justify-between rounded-2xl border bg-[#1B231D] p-5 shadow-sm transition-all hover:scale-[1.01]"
                  style={{ borderColor: `${badge.color}60` }}
                >
                  <div>
                    {/* Top Row */}
                    <div className="flex items-center justify-between">
                      <span
                        className="rounded-full px-2.5 py-1 text-[10px] font-bold"
                        style={{ backgroundColor: `${badge.color}20`, color: badge.color }}
                      >
                        {badge.label}
                      </span>
                      <div className="flex items-center gap-1 text-xs font-bold text-[#FFD60A]">
                        <Sparkles className="h-3.5 w-3.5" />
                        <span>{squad.totalSparksEarned.toLocaleString()}</span>
                      </div>
                    </div>

                    <div className="mt-3">
                      <h3 className="font-bubble text-lg font-bold text-[#F0F4E8]">{squad.name}</h3>
                      <p className="text-xs text-[#8EB665] font-medium">{squad.tagline}</p>
                    </div>

                    <div className="mt-3 space-y-1 text-xs text-[#9BAE9A]">
                      <p className="flex items-center gap-1">
                        <Building2 className="h-3 w-3 text-[#8EB665]" />
                        {squad.university}
                      </p>
                      <p>Leader: <strong className="text-[#F0F4E8]">{squad.leaderName}</strong></p>
                      <p>Members: <strong className="text-[#F0F4E8]">{squad.membersCount} / {squad.maxMembers}</strong></p>
                    </div>
                  </div>

                  {/* Weekly Progress Bar */}
                  <div className="mt-4 space-y-1 border-t border-[#2E3B32]/60 pt-3">
                    <div className="flex justify-between text-xs">
                      <span className="text-[#9BAE9A]">Weekly Target:</span>
                      <span className="font-bold text-[#F0F4E8]">
                        {squad.completedHoursThisWeek}h / {squad.weeklyTargetHours}h ({progressPct}%)
                      </span>
                    </div>
                    <div className="h-1.5 w-full overflow-hidden rounded-full bg-[#131715]">
                      <div
                        className="h-full rounded-full transition-all duration-500"
                        style={{ width: `${Math.min(100, progressPct)}%`, backgroundColor: badge.color }}
                      />
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>

        {/* Filter Bar */}
        <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-4 shadow-sm">
          <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <form onSubmit={handleSearchSubmit} className="relative flex-1">
              <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
              <input
                type="text"
                placeholder="Search squads by name, leader, or motto..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="w-full rounded-xl border border-[#2E3B32] bg-[#131715] py-2.5 pl-10 pr-4 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/60 focus:border-[#8EB665] focus:outline-none"
              />
            </form>

            <div className="flex items-center gap-2">
              <span className="text-[11px] font-semibold text-[#9BAE9A]">University:</span>
              <select
                value={universityFilter}
                onChange={(e) => setUniversityFilter(e.target.value)}
                className="rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
              >
                <option value="All">All Campuses</option>
                <option value="Punjab Tianjin University of Technology">PTUT</option>
                <option value="FAST-NUCES Lahore">FAST-NUCES</option>
                <option value="NUST Islamabad">NUST</option>
                <option value="LUMS Lahore">LUMS</option>
                <option value="GIKI Swabi">GIKI</option>
              </select>
            </div>
          </div>
        </div>

        {/* Squads Directory Table */}
        <div className="overflow-hidden rounded-2xl border border-[#2E3B32] bg-[#1B231D] shadow-sm">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="border-b border-[#2E3B32] bg-[#131715] text-[11px] font-semibold uppercase tracking-wider text-[#9BAE9A]">
                <tr>
                  <th className="px-5 py-3.5">Rank</th>
                  <th className="px-5 py-3.5">Study Squad</th>
                  <th className="px-5 py-3.5">Campus & Major</th>
                  <th className="px-5 py-3.5">Leader</th>
                  <th className="px-5 py-3.5">Capacity</th>
                  <th className="px-5 py-3.5">Weekly Progress</th>
                  <th className="px-5 py-3.5">Sparks Earned</th>
                  <th className="px-5 py-3.5 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#2E3B32]/60">
                {squads.map((sq) => {
                  const progress = Math.round((sq.completedHoursThisWeek / sq.weeklyTargetHours) * 100);

                  return (
                    <tr
                      key={sq.id}
                      className="group transition-colors hover:bg-[#222B25]/60"
                    >
                      <td className="px-5 py-3.5">
                        <span className="font-mono text-xs font-bold text-[#8EB665]">#{sq.rank}</span>
                      </td>

                      <td className="px-5 py-3.5">
                        <p className="font-bold text-[#F0F4E8]">{sq.name}</p>
                        <p className="text-[11px] text-[#9BAE9A]">{sq.tagline}</p>
                      </td>

                      <td className="px-5 py-3.5">
                        <p className="text-[#F0F4E8]">{sq.university}</p>
                        <p className="text-[11px] text-[#9BAE9A]">{sq.department}</p>
                      </td>

                      <td className="px-5 py-3.5">
                        <span className="font-semibold text-[#F0F4E8]">{sq.leaderName}</span>
                      </td>

                      <td className="px-5 py-3.5">
                        <span className="rounded-lg border border-[#2E3B32] bg-[#131715] px-2 py-0.5 text-[10.5px] font-medium text-[#F0F4E8]">
                          {sq.membersCount} / {sq.maxMembers}
                        </span>
                      </td>

                      <td className="px-5 py-3.5">
                        <div className="w-32 space-y-1">
                          <div className="flex justify-between text-[10.5px]">
                            <span className="font-bold text-[#F0F4E8]">{sq.completedHoursThisWeek}h</span>
                            <span className="text-[#9BAE9A]">/ {sq.weeklyTargetHours}h</span>
                          </div>
                          <div className="h-1.5 w-full overflow-hidden rounded-full bg-[#131715]">
                            <div
                              className="h-full rounded-full bg-gradient-to-r from-[#8EB665] to-[#5B8A3C]"
                              style={{ width: `${Math.min(100, progress)}%` }}
                            />
                          </div>
                        </div>
                      </td>

                      <td className="px-5 py-3.5">
                        <div className="flex items-center gap-1 font-bold text-[#FFD60A]">
                          <Sparkles className="h-3.5 w-3.5" />
                          <span>{sq.totalSparksEarned.toLocaleString()}</span>
                        </div>
                      </td>

                      <td className="px-5 py-3.5 text-right">
                        <div className="flex items-center justify-end gap-1.5">
                          <button
                            onClick={() => {
                              setSelectedSquad(sq);
                              setFormData({
                                name: sq.name,
                                tagline: sq.tagline,
                                university: sq.university,
                                department: sq.department,
                                leaderName: sq.leaderName,
                                maxMembers: sq.maxMembers,
                                weeklyTargetHours: sq.weeklyTargetHours,
                              });
                              setIsEditModalOpen(true);
                            }}
                            className="rounded-lg border border-[#2E3B32] p-1.5 text-[#9BAE9A] hover:border-[#8EB665] hover:text-[#8EB665]"
                            title="Edit Squad"
                          >
                            <Edit className="h-3.5 w-3.5" />
                          </button>
                          <button
                            onClick={() => handleDeleteSquad(sq.id)}
                            className="rounded-lg border border-[#2E3B32] p-1.5 text-[#FF453A] hover:border-[#FF453A] hover:bg-[#FF453A]/10"
                            title="Disband Squad"
                          >
                            <Trash2 className="h-3.5 w-3.5" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        </div>

        {/* Add / Edit Squad Modal */}
        {(isAddModalOpen || isEditModalOpen) && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
            <div className="w-full max-w-md rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-6 shadow-2xl">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
                <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">
                  {isAddModalOpen ? 'Charter Study Squad' : 'Edit Squad Settings'}
                </h3>
                <button
                  onClick={() => {
                    setIsAddModalOpen(false);
                    setIsEditModalOpen(false);
                  }}
                  className="rounded-lg border border-[#2E3B32] p-1 text-[#9BAE9A] hover:text-[#F0F4E8]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={isAddModalOpen ? handleCreateSquad : handleUpdateSquad} className="mt-4 space-y-3.5">
                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Squad Name</label>
                  <input
                    type="text"
                    value={formData.name}
                    onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    placeholder="e.g. System Dynamics"
                    required
                  />
                </div>

                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Tagline / Objective</label>
                  <input
                    type="text"
                    value={formData.tagline}
                    onChange={(e) => setFormData({ ...formData, tagline: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    placeholder="e.g. Daily focus sprints & past paper review"
                    required
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">University</label>
                    <select
                      value={formData.university}
                      onChange={(e) => setFormData({ ...formData, university: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    >
                      <option value="Punjab Tianjin University of Technology">PTUT</option>
                      <option value="FAST-NUCES Lahore">FAST-NUCES</option>
                      <option value="NUST Islamabad">NUST</option>
                      <option value="LUMS Lahore">LUMS</option>
                      <option value="GIKI Swabi">GIKI</option>
                    </select>
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Department</label>
                    <input
                      type="text"
                      value={formData.department}
                      onChange={(e) => setFormData({ ...formData, department: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                </div>

                <div className="grid grid-cols-3 gap-3">
                  <div className="col-span-1">
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Leader Name</label>
                    <input
                      type="text"
                      value={formData.leaderName}
                      onChange={(e) => setFormData({ ...formData, leaderName: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Max Members</label>
                    <input
                      type="number"
                      value={formData.maxMembers}
                      onChange={(e) => setFormData({ ...formData, maxMembers: Number(e.target.value) })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Target Hours</label>
                    <input
                      type="number"
                      value={formData.weeklyTargetHours}
                      onChange={(e) => setFormData({ ...formData, weeklyTargetHours: Number(e.target.value) })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                </div>

                <div className="flex items-center justify-end gap-3 pt-3">
                  <button
                    type="button"
                    onClick={() => {
                      setIsAddModalOpen(false);
                      setIsEditModalOpen(false);
                    }}
                    className="rounded-xl border border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] hover:bg-[#7ea457]"
                  >
                    {isAddModalOpen ? 'Charter Squad' : 'Update Squad'}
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
