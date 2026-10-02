'use client';

import React, { useState, useEffect } from 'react';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import { StudentDTO } from '@/services/studentService';
import {
  Users,
  Search,
  Filter,
  Plus,
  ShieldCheck,
  ShieldAlert,
  Sparkles,
  Flame,
  MoreVertical,
  CheckCircle2,
  XCircle,
  Edit,
  Trash2,
  Coins,
  KeyRound,
  GraduationCap,
  ExternalLink,
  RefreshCw,
  X,
} from 'lucide-react';

export default function StudentsPage() {
  const [students, setStudents] = useState<StudentDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [universityFilter, setUniversityFilter] = useState('All');
  const [statusFilter, setStatusFilter] = useState('All');
  
  // Modals & Drawers State
  const [selectedStudent, setSelectedStudent] = useState<StudentDTO | null>(null);
  const [isDetailDrawerOpen, setIsDetailDrawerOpen] = useState(false);
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);
  const [isSparksModalOpen, setIsSparksModalOpen] = useState(false);
  const [sparksAdjustment, setSparksAdjustment] = useState<number>(50);
  const [sparksReason, setSparksReason] = useState('Merit reward for weekly sprint');

  // Form State for Add / Edit
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    rollNo: '',
    university: 'Punjab Tianjin University of Technology',
    major: 'Software Engineering Technology',
    academicYear: '2024-2028',
    sparksBalance: 100,
    status: 'active' as const,
  });

  const fetchStudents = async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      if (search) params.append('search', search);
      if (universityFilter !== 'All') params.append('university', universityFilter);
      if (statusFilter !== 'All') params.append('status', statusFilter);

      const res = await fetch(`/api/admin/students?${params.toString()}`);
      const json = await res.json();
      if (json.success) {
        setStudents(json.data);
      }
    } catch (err) {
      console.error('Failed to load students', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchStudents();
  }, [universityFilter, statusFilter]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    fetchStudents();
  };

  const handleToggleVerification = async (id: string) => {
    try {
      const res = await fetch('/api/admin/students', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id, action: 'toggle_verification' }),
      });
      const json = await res.json();
      if (json.success) {
        setStudents((prev) =>
          prev.map((s) => (s.id === id ? { ...s, isVerified: !s.isVerified } : s))
        );
        if (selectedStudent?.id === id) {
          setSelectedStudent((prev) => prev ? { ...prev, isVerified: !prev.isVerified } : null);
        }
      }
    } catch (err) {
      console.error('Error toggling verification', err);
    }
  };

  const handleAdjustSparks = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedStudent) return;

    try {
      const res = await fetch('/api/admin/students', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          id: selectedStudent.id,
          action: 'adjust_sparks',
          amount: sparksAdjustment,
          reason: sparksReason,
        }),
      });
      const json = await res.json();
      if (json.success) {
        setStudents((prev) =>
          prev.map((s) => (s.id === selectedStudent.id ? json.data : s))
        );
        setSelectedStudent(json.data);
        setIsSparksModalOpen(false);
      }
    } catch (err) {
      console.error('Error adjusting sparks', err);
    }
  };

  const handleCreateStudent = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const res = await fetch('/api/admin/students', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(formData),
      });
      const json = await res.json();
      if (json.success) {
        setStudents((prev) => [json.data, ...prev]);
        setIsAddModalOpen(false);
        setFormData({
          name: '',
          email: '',
          rollNo: '',
          university: 'Punjab Tianjin University of Technology',
          major: 'Software Engineering Technology',
          academicYear: '2024-2028',
          sparksBalance: 100,
          status: 'active',
        });
      }
    } catch (err) {
      console.error('Error creating student', err);
    }
  };

  const handleUpdateStudent = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedStudent) return;
    try {
      const res = await fetch('/api/admin/students', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: selectedStudent.id, ...formData }),
      });
      const json = await res.json();
      if (json.success) {
        setStudents((prev) =>
          prev.map((s) => (s.id === selectedStudent.id ? json.data : s))
        );
        setSelectedStudent(json.data);
        setIsEditModalOpen(false);
      }
    } catch (err) {
      console.error('Error updating student', err);
    }
  };

  const handleDeleteStudent = async (id: string) => {
    if (!window.confirm('Are you sure you want to permanently delete this student record?')) return;
    try {
      const res = await fetch(`/api/admin/students?id=${id}`, {
        method: 'DELETE',
      });
      const json = await res.json();
      if (json.success) {
        setStudents((prev) => prev.filter((s) => s.id !== id));
        if (selectedStudent?.id === id) {
          setIsDetailDrawerOpen(false);
          setSelectedStudent(null);
        }
      }
    } catch (err) {
      console.error('Error deleting student', err);
    }
  };

  // KPIs
  const totalStudents = students.length;
  const verifiedCount = students.filter((s) => s.isVerified).length;
  const verifiedRate = totalStudents > 0 ? Math.round((verifiedCount / totalStudents) * 100) : 0;
  const totalSparks = students.reduce((sum, s) => sum + s.sparksBalance, 0);
  const avgStreak = totalStudents > 0 ? Math.round(students.reduce((sum, s) => sum + s.currentStreak, 0) / totalStudents) : 0;

  return (
    <AdminShell>
      <div className="space-y-6">
        {/* Page Header */}
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 className="font-bubble text-2xl font-bold tracking-tight text-[#F0F4E8] sm:text-3xl">
              Student Scholars Directory
            </h1>
            <p className="text-xs text-[#9BAE9A]">
              Manage authenticated university profiles, enrollment records, and Sparks token balances.
            </p>
          </div>
          <div className="flex items-center gap-3">
            <button
              onClick={() => fetchStudents()}
              className="flex items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#1B231D] px-3.5 py-2 text-xs font-semibold text-[#9BAE9A] transition-all hover:border-[#8EB665] hover:text-[#F0F4E8]"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${loading ? 'animate-spin' : ''}`} />
              <span>Refresh</span>
            </button>
            <button
              onClick={() => {
                setFormData({
                  name: '',
                  email: '',
                  rollNo: '',
                  university: 'Punjab Tianjin University of Technology',
                  major: 'Software Engineering Technology',
                  academicYear: '2024-2028',
                  sparksBalance: 100,
                  status: 'active',
                });
                setIsAddModalOpen(true);
              }}
              className="flex items-center gap-2 rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] shadow-md shadow-[#8EB665]/20 transition-all hover:bg-[#7ea457]"
            >
              <Plus className="h-4 w-4" />
              <span>Register Scholar</span>
            </button>
          </div>
        </div>

        {/* KPI Bento Grid */}
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <MetricCard
            title="Total Scholars"
            value={totalStudents.toString()}
            subtitle="Verified university accounts"
            icon={Users}
            badge="+12% this month"
            badgeType="positive"
          />
          <MetricCard
            title="Profile Verification"
            value={`${verifiedRate}%`}
            subtitle={`${verifiedCount} of ${totalStudents} active`}
            icon={ShieldCheck}
            badge="Allowlist active"
            badgeType="neutral"
          />
          <MetricCard
            title="Sparks in Circulation"
            value={totalSparks.toLocaleString()}
            subtitle="Total student token supply"
            icon={Sparkles}
            badge="Minted balance"
            badgeType="positive"
          />
          <MetricCard
            title="Average Habit Streak"
            value={`${avgStreak} Days`}
            subtitle="Daily cadence velocity"
            icon={Flame}
            badge="Top: 28 days"
            badgeType="positive"
          />
        </div>

        {/* Filter & Search Bar */}
        <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-4 shadow-sm">
          <div className="flex flex-col gap-3 lg:flex-row lg:items-center lg:justify-between">
            {/* Search Input */}
            <form onSubmit={handleSearchSubmit} className="relative flex-1">
              <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
              <input
                type="text"
                placeholder="Search scholars by name, student ID, email..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="w-full rounded-xl border border-[#2E3B32] bg-[#131715] py-2.5 pl-10 pr-4 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/60 focus:border-[#8EB665] focus:outline-none"
              />
            </form>

            {/* Filter Dropdowns */}
            <div className="flex flex-wrap items-center gap-3">
              <div className="flex items-center gap-2">
                <Filter className="h-3.5 w-3.5 text-[#8EB665]" />
                <span className="text-[11px] font-semibold text-[#9BAE9A]">University:</span>
                <select
                  value={universityFilter}
                  onChange={(e) => setUniversityFilter(e.target.value)}
                  className="rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                >
                  <option value="All">All Campuses</option>
                  <option value="Punjab Tianjin University of Technology">PTUT Lahore</option>
                  <option value="FAST-NUCES Lahore">FAST-NUCES</option>
                  <option value="NUST Islamabad">NUST Islamabad</option>
                  <option value="LUMS Lahore">LUMS Lahore</option>
                  <option value="GIKI Swabi">GIKI Swabi</option>
                </select>
              </div>

              <div className="flex items-center gap-2">
                <span className="text-[11px] font-semibold text-[#9BAE9A]">Status:</span>
                <select
                  value={statusFilter}
                  onChange={(e) => setStatusFilter(e.target.value)}
                  className="rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                >
                  <option value="All">All Statuses</option>
                  <option value="active">Active</option>
                  <option value="suspended">Suspended</option>
                  <option value="graduated">Graduated</option>
                </select>
              </div>
            </div>
          </div>
        </div>

        {/* Students Table */}
        <div className="overflow-hidden rounded-2xl border border-[#2E3B32] bg-[#1B231D] shadow-sm">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="border-b border-[#2E3B32] bg-[#131715] text-[11px] font-semibold uppercase tracking-wider text-[#9BAE9A]">
                <tr>
                  <th className="px-5 py-3.5">Scholar</th>
                  <th className="px-5 py-3.5">Student ID & University</th>
                  <th className="px-5 py-3.5">Major & Year</th>
                  <th className="px-5 py-3.5">Sparks Balance</th>
                  <th className="px-5 py-3.5">Streak & Shields</th>
                  <th className="px-5 py-3.5">Status</th>
                  <th className="px-5 py-3.5 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#2E3B32]/60">
                {students.map((student) => (
                  <tr
                    key={student.id}
                    className="group transition-colors hover:bg-[#222B25]/60"
                  >
                    {/* Scholar Identity */}
                    <td className="px-5 py-3.5">
                      <div className="flex items-center gap-3">
                        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-gradient-to-br from-[#8EB665] to-[#5B8A3C] font-bold text-[#131715] text-xs shadow-sm">
                          {student.name.substring(0, 2).toUpperCase()}
                        </div>
                        <div>
                          <div className="flex items-center gap-1.5 font-bold text-[#F0F4E8]">
                            <span>{student.name}</span>
                            {student.isVerified && (
                              <ShieldCheck className="h-3.5 w-3.5 text-[#8EB665]" />
                            )}
                          </div>
                          <p className="text-[11px] text-[#9BAE9A]">{student.email}</p>
                        </div>
                      </div>
                    </td>

                    {/* Student ID & Campus */}
                    <td className="px-5 py-3.5">
                      <p className="font-mono text-xs font-semibold text-[#8EB665]">{student.rollNo}</p>
                      <p className="truncate max-w-[180px] text-[11px] text-[#9BAE9A]">{student.university}</p>
                    </td>

                    {/* Major */}
                    <td className="px-5 py-3.5">
                      <p className="font-medium text-[#F0F4E8]">{student.major}</p>
                      <p className="text-[11px] text-[#9BAE9A]">{student.academicYear}</p>
                    </td>

                    {/* Sparks */}
                    <td className="px-5 py-3.5">
                      <div className="flex items-center gap-1.5 font-bold text-[#F0F4E8]">
                        <Sparkles className="h-3.5 w-3.5 text-[#FFD60A]" />
                        <span>{student.sparksBalance}</span>
                      </div>
                    </td>

                    {/* Streak & Shields */}
                    <td className="px-5 py-3.5">
                      <div className="flex items-center gap-3">
                        <div className="flex items-center gap-1 font-bold text-[#FF9F0A]">
                          <Flame className="h-3.5 w-3.5" />
                          <span>{student.currentStreak}d</span>
                        </div>
                        <span className="rounded-md border border-[#2E3B32] bg-[#131715] px-1.5 py-0.5 text-[10px] text-[#8EB665]">
                          {student.streakShields} Shields
                        </span>
                      </div>
                    </td>

                    {/* Status */}
                    <td className="px-5 py-3.5">
                      <span
                        className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-[10px] font-bold capitalize ${
                          student.status === 'active'
                            ? 'bg-[#34C759]/15 text-[#34C759]'
                            : student.status === 'suspended'
                            ? 'bg-[#FF453A]/15 text-[#FF453A]'
                            : 'bg-[#9BAE9A]/15 text-[#9BAE9A]'
                        }`}
                      >
                        <span className={`h-1.5 w-1.5 rounded-full ${student.status === 'active' ? 'bg-[#34C759]' : 'bg-[#FF453A]'}`} />
                        {student.status}
                      </span>
                    </td>

                    {/* Actions */}
                    <td className="px-5 py-3.5 text-right">
                      <div className="flex items-center justify-end gap-1.5">
                        <button
                          onClick={() => {
                            setSelectedStudent(student);
                            setIsDetailDrawerOpen(true);
                          }}
                          className="rounded-lg border border-[#2E3B32] p-1.5 text-[#9BAE9A] transition-colors hover:border-[#8EB665] hover:text-[#8EB665]"
                          title="View Scholar Profile"
                        >
                          <ExternalLink className="h-3.5 w-3.5" />
                        </button>
                        <button
                          onClick={() => {
                            setSelectedStudent(student);
                            setIsSparksModalOpen(true);
                          }}
                          className="rounded-lg border border-[#2E3B32] p-1.5 text-[#FFD60A] transition-colors hover:border-[#FFD60A] hover:bg-[#FFD60A]/10"
                          title="Grant or Deduct Sparks"
                        >
                          <Coins className="h-3.5 w-3.5" />
                        </button>
                        <button
                          onClick={() => {
                            setSelectedStudent(student);
                            setFormData({
                              name: student.name,
                              email: student.email,
                              rollNo: student.rollNo,
                              university: student.university,
                              major: student.major,
                              academicYear: student.academicYear,
                              sparksBalance: student.sparksBalance,
                              status: student.status as any,
                            });
                            setIsEditModalOpen(true);
                          }}
                          className="rounded-lg border border-[#2E3B32] p-1.5 text-[#9BAE9A] transition-colors hover:border-[#8EB665] hover:text-[#8EB665]"
                          title="Edit Profile"
                        >
                          <Edit className="h-3.5 w-3.5" />
                        </button>
                        <button
                          onClick={() => handleDeleteStudent(student.id)}
                          className="rounded-lg border border-[#2E3B32] p-1.5 text-[#FF453A] transition-colors hover:border-[#FF453A] hover:bg-[#FF453A]/10"
                          title="Delete Scholar Record"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Student Detail Drawer */}
        {isDetailDrawerOpen && selectedStudent && (
          <div className="fixed inset-0 z-50 flex justify-end bg-black/60 backdrop-blur-sm">
            <div className="h-full w-full max-w-md border-l border-[#2E3B32] bg-[#1B231D] p-6 shadow-2xl overflow-y-auto">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
                <h3 className="font-bubble text-lg font-bold text-[#F0F4E8]">Scholar Profile Dossier</h3>
                <button
                  onClick={() => setIsDetailDrawerOpen(false)}
                  className="rounded-lg border border-[#2E3B32] p-1.5 text-[#9BAE9A] hover:text-[#F0F4E8]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <div className="mt-6 space-y-6">
                {/* Avatar Banner */}
                <div className="flex items-center gap-4 rounded-2xl border border-[#2E3B32] bg-[#131715] p-4">
                  <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-[#8EB665] text-lg font-bold text-[#131715]">
                    {selectedStudent.name.substring(0, 2).toUpperCase()}
                  </div>
                  <div>
                    <h4 className="font-bubble text-base font-bold text-[#F0F4E8]">{selectedStudent.name}</h4>
                    <p className="font-mono text-xs text-[#8EB665]">{selectedStudent.rollNo}</p>
                    <p className="text-[11px] text-[#9BAE9A]">{selectedStudent.email}</p>
                  </div>
                </div>

                {/* Profile Key-Value Pairs */}
                <div className="space-y-3 rounded-2xl border border-[#2E3B32] bg-[#131715] p-4 text-xs">
                  <div className="flex justify-between border-b border-[#2E3B32]/60 pb-2">
                    <span className="text-[#9BAE9A]">University Campus:</span>
                    <span className="font-semibold text-[#F0F4E8] text-right">{selectedStudent.university}</span>
                  </div>
                  <div className="flex justify-between border-b border-[#2E3B32]/60 pb-2">
                    <span className="text-[#9BAE9A]">Major / Discipline:</span>
                    <span className="font-semibold text-[#F0F4E8]">{selectedStudent.major}</span>
                  </div>
                  <div className="flex justify-between border-b border-[#2E3B32]/60 pb-2">
                    <span className="text-[#9BAE9A]">Academic Batch:</span>
                    <span className="font-semibold text-[#F0F4E8]">{selectedStudent.academicYear}</span>
                  </div>
                  <div className="flex justify-between border-b border-[#2E3B32]/60 pb-2">
                    <span className="text-[#9BAE9A]">Avatar Key:</span>
                    <span className="font-mono text-[#8EB665]">{selectedStudent.avatarStyle}</span>
                  </div>
                  <div className="flex justify-between border-b border-[#2E3B32]/60 pb-2">
                    <span className="text-[#9BAE9A]">Verification Status:</span>
                    <span className={selectedStudent.isVerified ? 'text-[#34C759] font-bold' : 'text-[#FF9F0A] font-bold'}>
                      {selectedStudent.isVerified ? '[VERIFIED AUTH]' : '[PENDING EMAIL CHECK]'}
                    </span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-[#9BAE9A]">Account Created:</span>
                    <span className="text-[#F0F4E8]">{selectedStudent.createdAt}</span>
                  </div>
                </div>

                {/* Telemetry Stats */}
                <div className="grid grid-cols-2 gap-3">
                  <div className="rounded-2xl border border-[#2E3B32] bg-[#131715] p-3 text-center">
                    <p className="text-[10px] uppercase font-bold text-[#9BAE9A]">Current Streak</p>
                    <p className="mt-1 font-bubble text-xl font-bold text-[#FF9F0A]">{selectedStudent.currentStreak} Days</p>
                  </div>
                  <div className="rounded-2xl border border-[#2E3B32] bg-[#131715] p-3 text-center">
                    <p className="text-[10px] uppercase font-bold text-[#9BAE9A]">Longest Streak</p>
                    <p className="mt-1 font-bubble text-xl font-bold text-[#8EB665]">{selectedStudent.longestStreak} Days</p>
                  </div>
                </div>

                {/* Action Buttons */}
                <div className="space-y-2 pt-4">
                  <button
                    onClick={() => handleToggleVerification(selectedStudent.id)}
                    className="flex w-full items-center justify-center gap-2 rounded-xl border border-[#2E3B32] bg-[#131715] py-2.5 text-xs font-semibold text-[#F0F4E8] transition-all hover:border-[#8EB665]"
                  >
                    <ShieldCheck className="h-4 w-4 text-[#8EB665]" />
                    <span>{selectedStudent.isVerified ? 'Revoke Verification' : 'Verify Student Profile'}</span>
                  </button>
                  <button
                    onClick={() => {
                      setIsDetailDrawerOpen(false);
                      setIsSparksModalOpen(true);
                    }}
                    className="flex w-full items-center justify-center gap-2 rounded-xl bg-[#8EB665] py-2.5 text-xs font-bold text-[#131715] shadow-md transition-all hover:bg-[#7ea457]"
                  >
                    <Sparkles className="h-4 w-4" />
                    <span>Adjust Sparks Balance</span>
                  </button>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Sparks Adjustment Modal */}
        {isSparksModalOpen && selectedStudent && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
            <div className="w-full max-w-md rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-6 shadow-2xl">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
                <div className="flex items-center gap-2">
                  <Coins className="h-5 w-5 text-[#FFD60A]" />
                  <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">Adjust Sparks Ledger</h3>
                </div>
                <button
                  onClick={() => setIsSparksModalOpen(false)}
                  className="rounded-lg border border-[#2E3B32] p-1 text-[#9BAE9A] hover:text-[#F0F4E8]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={handleAdjustSparks} className="mt-4 space-y-4">
                <div>
                  <p className="text-xs text-[#9BAE9A]">
                    Recipient: <strong className="text-[#F0F4E8]">{selectedStudent.name}</strong> ({selectedStudent.rollNo})
                  </p>
                  <p className="text-xs text-[#9BAE9A] mt-1">
                    Current Balance: <strong className="text-[#8EB665]">{selectedStudent.sparksBalance} Sparks</strong>
                  </p>
                </div>

                <div>
                  <label className="block text-[11px] font-bold uppercase tracking-wider text-[#9BAE9A]">
                    Amount (Positive to grant, Negative to deduct)
                  </label>
                  <input
                    type="number"
                    value={sparksAdjustment}
                    onChange={(e) => setSparksAdjustment(parseInt(e.target.value) || 0)}
                    className="mt-1.5 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3.5 py-2.5 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    required
                  />
                </div>

                <div>
                  <label className="block text-[11px] font-bold uppercase tracking-wider text-[#9BAE9A]">
                    Administrative Reason / Memo
                  </label>
                  <input
                    type="text"
                    value={sparksReason}
                    onChange={(e) => setSparksReason(e.target.value)}
                    className="mt-1.5 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3.5 py-2.5 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    placeholder="e.g. Squad tournament victory bonus"
                    required
                  />
                </div>

                <div className="flex items-center justify-end gap-3 pt-2">
                  <button
                    type="button"
                    onClick={() => setIsSparksModalOpen(false)}
                    className="rounded-xl border border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] hover:bg-[#7ea457]"
                  >
                    Commit Adjustment
                  </button>
                </div>
              </form>
            </div>
          </div>
        )}

        {/* Add / Edit Student Modal */}
        {(isAddModalOpen || isEditModalOpen) && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
            <div className="w-full max-w-lg rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-6 shadow-2xl">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
                <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">
                  {isAddModalOpen ? 'Register New Student Scholar' : 'Edit Scholar Profile'}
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

              <form onSubmit={isAddModalOpen ? handleCreateStudent : handleUpdateStudent} className="mt-4 space-y-3.5">
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Full Name</label>
                    <input
                      type="text"
                      value={formData.name}
                      onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Student Roll Number</label>
                    <input
                      type="text"
                      value={formData.rollNo}
                      onChange={(e) => setFormData({ ...formData, rollNo: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">University Email</label>
                  <input
                    type="email"
                    value={formData.email}
                    onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    required
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">University Campus</label>
                    <select
                      value={formData.university}
                      onChange={(e) => setFormData({ ...formData, university: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    >
                      <option value="Punjab Tianjin University of Technology">PTUT Lahore</option>
                      <option value="FAST-NUCES Lahore">FAST-NUCES Lahore</option>
                      <option value="NUST Islamabad">NUST Islamabad</option>
                      <option value="LUMS Lahore">LUMS Lahore</option>
                      <option value="GIKI Swabi">GIKI Swabi</option>
                    </select>
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Major Discipline</label>
                    <input
                      type="text"
                      value={formData.major}
                      onChange={(e) => setFormData({ ...formData, major: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Academic Batch</label>
                    <input
                      type="text"
                      value={formData.academicYear}
                      onChange={(e) => setFormData({ ...formData, academicYear: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Status</label>
                    <select
                      value={formData.status}
                      onChange={(e) => setFormData({ ...formData, status: e.target.value as any })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    >
                      <option value="active">Active</option>
                      <option value="suspended">Suspended</option>
                      <option value="graduated">Graduated</option>
                    </select>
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
                    {isAddModalOpen ? 'Save Scholar' : 'Update Profile'}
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
