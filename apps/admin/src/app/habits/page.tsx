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
  BookOpen,
  Code2,
  HeartPulse,
  Brain,
  Trash2,
  X,
  TrendingUp,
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
      console.error('Error creating habit', err);
    }
  };

  const handleDeleteHabit = async (id: string) => {
    if (!confirm('Remove this habit template from the global syllabus?')) return;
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

  const getCategoryIcon = (category: string) => {
    switch (category) {
      case 'Coding':
        return <Code2 className="h-4 w-4 text-[#32ADE6]" />;
      case 'Study':
      case 'Revision':
        return <BookOpen className="h-4 w-4 text-[#5B8A3C] dark:text-[#8EB665]" />;
      case 'Wellness':
        return <HeartPulse className="h-4 w-4 text-[#FF6B6B]" />;
      default:
        return <Brain className="h-4 w-4 text-[#5856D6]" />;
    }
  };

  return (
    <AdminShell
      title="Habits & Coursework Management"
      subtitle="Standardized Academic Sprints, Habit Blueprints & Adherence Tracking"
      onRefresh={fetchHabits}
      isRefreshing={loading}
    >
      <div className="space-y-8">
        {/* Top Metric Cards */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-3">
          <MetricCard
            title="Active Blueprints"
            value={habits.length.toString()}
            subtitle="Syllabus Templates"
            isImportant={true}
            icon={CheckSquare}
            iconColor="#5B8A3C"
          />
          <MetricCard
            title="Average Adherence"
            value="83.6%"
            subtitle="Completion Rate"
            change="+4.2%"
            icon={TrendingUp}
            iconColor="#34C759"
          />
          <MetricCard
            title="Focus Target Time"
            value="38m"
            subtitle="Avg Sprint Length"
            icon={Clock}
            iconColor="#32ADE6"
          />
        </div>

        {/* Filter & Action Controls */}
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-4 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-4 shadow-sm">
          <form onSubmit={handleSearchSubmit} className="relative flex-1">
            <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search habit blueprint by title or category..."
              className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] pl-10 pr-4 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/60 dark:placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#5B8A3C]"
            />
          </form>

          <div className="flex items-center gap-3">
            <select
              value={categoryFilter}
              onChange={(e) => setCategoryFilter(e.target.value)}
              className="h-10 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 text-xs font-semibold text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
            >
              <option value="All">All Categories</option>
              <option value="Study">Study</option>
              <option value="Coding">Coding</option>
              <option value="Revision">Revision</option>
              <option value="Assignment">Assignment</option>
              <option value="Wellness">Wellness</option>
            </select>

            <button
              onClick={() => setIsAddModalOpen(true)}
              className="flex h-10 items-center gap-2 rounded-xl bg-[#5B8A3C] px-4 text-xs font-bold text-white transition-colors hover:bg-[#4d7532] shadow-sm"
            >
              <Plus className="h-4 w-4" />
              <span>Create Habit Blueprint</span>
            </button>
          </div>
        </div>

        {/* Habits Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
          {habits.map((habit) => (
            <div
              key={habit.id}
              className="rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-5 shadow-sm flex flex-col justify-between hover:border-[#5B8A3C] transition-all"
            >
              <div>
                <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                  <div className="flex items-center gap-2">
                    <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-[#F6F8F5] dark:bg-[#222B25] border border-[#E2E8DF] dark:border-[#2E3B32]">
                      {getCategoryIcon(habit.category)}
                    </div>
                    <span className="text-xs font-bold text-[#151C16] dark:text-[#F0F4E8]">
                      {habit.category}
                    </span>
                  </div>

                  <button
                    onClick={() => handleDeleteHabit(habit.id)}
                    className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A] hover:text-[#FF453A] transition-colors"
                    title="Delete Blueprint"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>

                <div className="mt-4">
                  <h3 className="text-sm font-bold text-[#151C16] dark:text-[#F0F4E8] leading-snug">
                    {habit.title}
                  </h3>
                  <div className="mt-3 flex items-center gap-4 text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                    <span className="flex items-center gap-1 font-semibold">
                      <Clock className="h-3.5 w-3.5 text-[#5B8A3C]" />
                      <span>{habit.targetDurationMinutes} Minutes</span>
                    </span>
                    <span className="flex items-center gap-1 font-semibold">
                      <Flame className="h-3.5 w-3.5 text-[#FF9500]" />
                      <span>Global Habit</span>
                    </span>
                  </div>
                </div>
              </div>

              <div className="mt-5 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-3">
                <div className="flex items-center justify-between text-xs">
                  <span className="text-[#5F7362] dark:text-[#9BAE9A]">Completion Rate</span>
                  <span className="font-bold text-[#5B8A3C] dark:text-[#8EB665]">
                    {habit.globalCompletionRate}%
                  </span>
                </div>
                <div className="mt-1.5 h-2 w-full rounded-full bg-[#F6F8F5] dark:bg-[#222B25] overflow-hidden border border-[#E2E8DF] dark:border-[#2E3B32]">
                  <div
                    className="h-full rounded-full bg-[#5B8A3C] dark:bg-[#8EB665]"
                    style={{ width: `${habit.globalCompletionRate}%` }}
                  />
                </div>
              </div>
            </div>
          ))}
        </div>

        {/* Modal: Add Blueprint */}
        {isAddModalOpen && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-md rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  New Academic Habit Blueprint
                </h3>
                <button
                  onClick={() => setIsAddModalOpen(false)}
                  className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={handleCreateHabit} className="mt-4 space-y-4 text-xs">
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Habit Sprint Title
                  </label>
                  <input
                    type="text"
                    required
                    placeholder="e.g. Operating Systems: Process Synchronization"
                    value={formData.title}
                    onChange={(e) => setFormData({ ...formData, title: e.target.value })}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                      Category
                    </label>
                    <select
                      value={formData.category}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          category: e.target.value as HabitMetricDTO['category'],
                        })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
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
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                      Sprint Duration (Minutes)
                    </label>
                    <input
                      type="number"
                      min={10}
                      max={180}
                      value={formData.targetDurationMinutes}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          targetDurationMinutes: parseInt(e.target.value) || 25,
                        })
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
