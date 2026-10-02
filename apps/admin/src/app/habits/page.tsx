'use client';

import React, { useState, useEffect } from 'react';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import { HabitMetricDTO } from '@/services/habitService';
import {
  CheckSquare,
  Search,
  Plus,
  Flame,
  Clock,
  Users,
  BarChart3,
  BookOpen,
  Code2,
  HeartPulse,
  Brain,
  Trash2,
  RefreshCw,
  X,
} from 'lucide-react';

export default function HabitsPage() {
  const [habits, setHabits] = useState<HabitMetricDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All');
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);

  const [formData, setFormData] = useState<{
    title: string;
    category: HabitMetricDTO['category'];
    targetDurationMinutes: number;
  }>({
    title: '',
    category: 'Study',
    targetDurationMinutes: 30,
  });

  const fetchHabits = async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      if (search) params.append('search', search);
      if (categoryFilter !== 'All') params.append('category', categoryFilter);

      const res = await fetch(`/api/admin/habits?${params.toString()}`);
      const json = await res.json();
      if (json.success) {
        setHabits(json.data);
      }
    } catch (err) {
      console.error('Failed to load habits', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchHabits();
  }, [categoryFilter]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    fetchHabits();
  };

  const handleCreateHabit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const res = await fetch('/api/admin/habits', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(formData),
      });
      const json = await res.json();
      if (json.success) {
        setHabits((prev) => [json.data, ...prev]);
        setIsAddModalOpen(false);
        setFormData({
          title: '',
          category: 'Study',
          targetDurationMinutes: 30,
        });
      }
    } catch (err) {
      console.error('Error creating habit blueprint', err);
    }
  };

  const handleDeleteHabit = async (id: string) => {
    if (!window.confirm('Delete this habit blueprint template from global syllabus?')) return;
    try {
      const res = await fetch(`/api/admin/habits?id=${id}`, {
        method: 'DELETE',
      });
      const json = await res.json();
      if (json.success) {
        setHabits((prev) => prev.filter((h) => h.id !== id));
      }
    } catch (err) {
      console.error('Error deleting habit', err);
    }
  };

  const totalBlueprints = habits.length;
  const totalEnrolledSprints = habits.reduce((sum, h) => sum + h.activeStudentsCount, 0);
  const avgCompletion = totalBlueprints > 0
    ? (habits.reduce((sum, h) => sum + h.globalCompletionRate, 0) / totalBlueprints).toFixed(1)
    : '0';

  const categoryMeta: Record<string, { icon: any; color: string }> = {
    Study: { icon: BookOpen, color: '#8EB665' },
    Coding: { icon: Code2, color: '#64D2FF' },
    Revision: { icon: Brain, color: '#BF5AF2' },
    Assignment: { icon: CheckSquare, color: '#FF9F0A' },
    Wellness: { icon: HeartPulse, color: '#30D158' },
    Research: { icon: BarChart3, color: '#FFD60A' },
  };

  return (
    <AdminShell>
      <div className="space-y-6">
        {/* Header */}
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 className="font-bubble text-2xl font-bold tracking-tight text-[#F0F4E8] sm:text-3xl">
              Habit Sprints & Velocity Telemetry
            </h1>
            <p className="text-xs text-[#9BAE9A]">
              Standardized syllabus blueprints, completion velocity analytics, and student adherence rates.
            </p>
          </div>
          <div className="flex items-center gap-3">
            <button
              onClick={() => fetchHabits()}
              className="flex items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#1B231D] px-3.5 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${loading ? 'animate-spin' : ''}`} />
              <span>Refresh</span>
            </button>
            <button
              onClick={() => setIsAddModalOpen(true)}
              className="flex items-center gap-2 rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] shadow-md shadow-[#8EB665]/20 hover:bg-[#7ea457]"
            >
              <Plus className="h-4 w-4" />
              <span>Add Blueprint</span>
            </button>
          </div>
        </div>

        {/* KPIs */}
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <MetricCard
            title="Active Blueprints"
            value={totalBlueprints.toString()}
            subtitle="Curated university templates"
            icon={CheckSquare}
            badge="Global Catalog"
            badgeType="neutral"
          />
          <MetricCard
            title="Tracked Sprints"
            value={totalEnrolledSprints.toLocaleString()}
            subtitle="Scholars currently enrolled"
            icon={Users}
            badge="+24% vs last week"
            badgeType="positive"
          />
          <MetricCard
            title="Global Completion Rate"
            value={`${avgCompletion}%`}
            subtitle="Average daily check-in fidelity"
            icon={Flame}
            badge="High Adherence"
            badgeType="positive"
          />
          <MetricCard
            title="Top Velocity Category"
            value="Coding & Dev"
            subtitle="91.2% completion average"
            icon={Code2}
            badge="Leader"
            badgeType="positive"
          />
        </div>

        {/* Search & Filter Bar */}
        <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-4 shadow-sm">
          <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <form onSubmit={handleSearchSubmit} className="relative flex-1">
              <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
              <input
                type="text"
                placeholder="Search blueprints by title or subject..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="w-full rounded-xl border border-[#2E3B32] bg-[#131715] py-2.5 pl-10 pr-4 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/60 focus:border-[#8EB665] focus:outline-none"
              />
            </form>

            <div className="flex items-center gap-2">
              <span className="text-[11px] font-semibold text-[#9BAE9A]">Category:</span>
              <select
                value={categoryFilter}
                onChange={(e) => setCategoryFilter(e.target.value)}
                className="rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
              >
                <option value="All">All Categories</option>
                <option value="Study">Study</option>
                <option value="Coding">Coding</option>
                <option value="Revision">Revision</option>
                <option value="Assignment">Assignment</option>
                <option value="Wellness">Wellness</option>
                <option value="Research">Research</option>
              </select>
            </div>
          </div>
        </div>

        {/* Blueprints Table */}
        <div className="overflow-hidden rounded-2xl border border-[#2E3B32] bg-[#1B231D] shadow-sm">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="border-b border-[#2E3B32] bg-[#131715] text-[11px] font-semibold uppercase tracking-wider text-[#9BAE9A]">
                <tr>
                  <th className="px-5 py-3.5">Habit Blueprint</th>
                  <th className="px-5 py-3.5">Category</th>
                  <th className="px-5 py-3.5">Target Duration</th>
                  <th className="px-5 py-3.5">Active Scholars</th>
                  <th className="px-5 py-3.5">Global Completion Rate</th>
                  <th className="px-5 py-3.5 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#2E3B32]/60">
                {habits.map((habit) => {
                  const CategoryIcon = categoryMeta[habit.category]?.icon || BookOpen;
                  const catColor = categoryMeta[habit.category]?.color || '#8EB665';

                  return (
                    <tr
                      key={habit.id}
                      className="group transition-colors hover:bg-[#222B25]/60"
                    >
                      <td className="px-5 py-3.5">
                        <div className="flex items-center gap-3">
                          <div
                            className="flex h-9 w-9 items-center justify-center rounded-xl"
                            style={{ backgroundColor: `${catColor}15`, border: `1px solid ${catColor}40` }}
                          >
                            <CategoryIcon className="h-4 w-4" style={{ color: catColor }} />
                          </div>
                          <div>
                            <p className="font-bold text-[#F0F4E8]">{habit.title}</p>
                            <p className="text-[10.5px] text-[#9BAE9A]">ID: {habit.id}</p>
                          </div>
                        </div>
                      </td>

                      <td className="px-5 py-3.5">
                        <span
                          className="rounded-full px-2.5 py-1 text-[10.5px] font-bold"
                          style={{ backgroundColor: `${catColor}20`, color: catColor }}
                        >
                          {habit.category}
                        </span>
                      </td>

                      <td className="px-5 py-3.5">
                        <div className="flex items-center gap-1.5 font-semibold text-[#F0F4E8]">
                          <Clock className="h-3.5 w-3.5 text-[#8EB665]" />
                          <span>{habit.targetDurationMinutes} Minutes</span>
                        </div>
                      </td>

                      <td className="px-5 py-3.5">
                        <div className="flex items-center gap-1.5 font-semibold text-[#F0F4E8]">
                          <Users className="h-3.5 w-3.5 text-[#9BAE9A]" />
                          <span>{habit.activeStudentsCount.toLocaleString()}</span>
                        </div>
                      </td>

                      <td className="px-5 py-3.5">
                        <div className="w-36 space-y-1">
                          <div className="flex justify-between text-[11px]">
                            <span className="font-bold text-[#F0F4E8]">{habit.globalCompletionRate}%</span>
                          </div>
                          <div className="h-1.5 w-full overflow-hidden rounded-full bg-[#131715]">
                            <div
                              className="h-full rounded-full bg-gradient-to-r from-[#8EB665] to-[#5B8A3C]"
                              style={{ width: `${habit.globalCompletionRate}%` }}
                            />
                          </div>
                        </div>
                      </td>

                      <td className="px-5 py-3.5 text-right">
                        <button
                          onClick={() => handleDeleteHabit(habit.id)}
                          className="rounded-lg border border-[#2E3B32] p-1.5 text-[#FF453A] hover:border-[#FF453A] hover:bg-[#FF453A]/10"
                          title="Delete Blueprint"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        </div>

        {/* Add Blueprint Modal */}
        {isAddModalOpen && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
            <div className="w-full max-w-md rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-6 shadow-2xl">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
                <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">
                  Add Standardized Habit Blueprint
                </h3>
                <button
                  onClick={() => setIsAddModalOpen(false)}
                  className="rounded-lg border border-[#2E3B32] p-1 text-[#9BAE9A] hover:text-[#F0F4E8]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={handleCreateHabit} className="mt-4 space-y-3.5">
                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Blueprint Title</label>
                  <input
                    type="text"
                    placeholder="e.g. Distributed Systems Paper Review"
                    value={formData.title}
                    onChange={(e) => setFormData({ ...formData, title: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    required
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Category</label>
                    <select
                      value={formData.category}
                      onChange={(e) => setFormData({ ...formData, category: e.target.value as any })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    >
                      <option value="Study">Study</option>
                      <option value="Coding">Coding</option>
                      <option value="Revision">Revision</option>
                      <option value="Assignment">Assignment</option>
                      <option value="Wellness">Wellness</option>
                      <option value="Research">Research</option>
                    </select>
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Target Minutes</label>
                    <input
                      type="number"
                      value={formData.targetDurationMinutes}
                      onChange={(e) => setFormData({ ...formData, targetDurationMinutes: Number(e.target.value) })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                </div>

                <div className="flex items-center justify-end gap-3 pt-3">
                  <button
                    type="button"
                    onClick={() => setIsAddModalOpen(false)}
                    className="rounded-xl border border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] hover:bg-[#7ea457]"
                  >
                    Publish Blueprint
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
