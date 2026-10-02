'use client';

import React, { useState, useEffect } from 'react';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import { StudentDTO } from '@/services/studentService';
import {
  Users,
  Search,
  Plus,
  ShieldCheck,
  ShieldAlert,
  Sparkles,
  Flame,
  CheckCircle2,
  XCircle,
  Edit,
  Trash2,
  KeyRound,
  GraduationCap,
  Send,
  X,
  Clock,
  Crown,
  Info,
  Check,
} from 'lucide-react';

export default function StudentsPage() {
  const [students, setStudents] = useState<StudentDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('All');

  // Modals State
  const [selectedStudent, setSelectedStudent] = useState<StudentDTO | null>(null);
  const [isDetailDrawerOpen, setIsDetailDrawerOpen] = useState(false);
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);
  const [isSparksModalOpen, setIsSparksModalOpen] = useState(false);
  const [isStreakModalOpen, setIsStreakModalOpen] = useState(false);
  const [isAlertModalOpen, setIsAlertModalOpen] = useState(false);
  const [tempPasswordResult, setTempPasswordResult] = useState<string | null>(null);

  // Form Fields
  const [sparksAdjustment, setSparksAdjustment] = useState<number>(100);
  const [sparksReason, setSparksReason] = useState('Academic merit reward');
  const [streakAdjustment, setStreakAdjustment] = useState<number>(14);
  const [shieldsAdjustment, setShieldsAdjustment] = useState<number>(2);
  const [alertTitle, setAlertTitle] = useState('Coursework Deadline Reminder');
  const [alertMessage, setAlertMessage] = useState('Your Software Architecture sprint submission is due tomorrow at 5:00 PM.');

  // Add/Edit Student Form
  const [formData, setFormData] = useState<{
    name: string;
    email: string;
    rollNo: string;
    university: string;
    major: string;
    academicYear: string;
    gender: 'male' | 'female' | 'other';
    phoneNumber: string;
    dob: string;
    sparksBalance: number;
    currentStreak: number;
    streakShields: number;
    isVerified: boolean;
    isPro: boolean;
    status: StudentDTO['status'];
  }>({
    name: '',
    email: '',
    rollNo: '',
    university: 'Punjab Tianjin University of Technology',
    major: 'Software Engineering Technology',
    academicYear: '2024-2028',
    gender: 'male',
    phoneNumber: '+92 300 1234567',
    dob: '2004-06-15',
    sparksBalance: 2450,
    currentStreak: 14,
    streakShields: 2,
    isVerified: true,
    isPro: true,
    status: 'active',
  });

  const fetchStudents = async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      if (search) params.append('search', search);
      if (statusFilter !== 'All') params.append('status', statusFilter);

      const res = await fetch(`/api/admin/students?${params.toString()}`);
      const json = await res.json();
      if (json.success) {
        setStudents(json.data);
        if (json.data.length > 0 && !selectedStudent) {
          setSelectedStudent(json.data[0]);
        }
      }
    } catch (err) {
      console.error('Failed to load students', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchStudents();
  }, [statusFilter]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    fetchStudents();
  };

  const handleToggleVerification = async (student: StudentDTO) => {
    try {
      const res = await fetch('/api/admin/students', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: student.id, action: 'toggle_verification' }),
      });
      const json = await res.json();
      if (json.success) {
        setStudents((prev) =>
          prev.map((s) => (s.id === student.id ? { ...s, isVerified: !s.isVerified } : s))
        );
        if (selectedStudent?.id === student.id) {
          setSelectedStudent({ ...selectedStudent, isVerified: !selectedStudent.isVerified });
        }
      }
    } catch (err) {
      console.error('Error toggling verification', err);
    }
  };

  const handleTogglePro = async (student: StudentDTO) => {
    try {
      const res = await fetch('/api/admin/students', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: student.id, action: 'toggle_pro' }),
      });
      const json = await res.json();
      if (json.success) {
        setStudents((prev) =>
          prev.map((s) => (s.id === student.id ? { ...s, isPro: !s.isPro } : s))
        );
        if (selectedStudent?.id === student.id) {
          setSelectedStudent({ ...selectedStudent, isPro: !selectedStudent.isPro });
        }
      }
    } catch (err) {
      console.error('Error toggling pro status', err);
    }
  };

  const handleAdjustSparks = async () => {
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

  const handleAdjustStreak = async () => {
    if (!selectedStudent) return;
    try {
      const res = await fetch('/api/admin/students', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          id: selectedStudent.id,
          action: 'adjust_streak',
          streak: streakAdjustment,
          shields: shieldsAdjustment,
        }),
      });
      const json = await res.json();
      if (json.success) {
        setStudents((prev) =>
          prev.map((s) => (s.id === selectedStudent.id ? json.data : s))
        );
        setSelectedStudent(json.data);
        setIsStreakModalOpen(false);
      }
    } catch (err) {
      console.error('Error adjusting streak', err);
    }
  };

  const handleResetPassword = async (student: StudentDTO) => {
    try {
      const res = await fetch('/api/admin/students', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: student.id, action: 'reset_password' }),
      });
      const json = await res.json();
      if (json.success) {
        setTempPasswordResult(json.data.tempKey);
      }
    } catch (err) {
      console.error('Error resetting password', err);
    }
  };

  const handleSendAlert = async () => {
    if (!selectedStudent) return;
    try {
      const res = await fetch('/api/admin/students', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          id: selectedStudent.id,
          action: 'send_alert',
          title: alertTitle,
          message: alertMessage,
        }),
      });
      const json = await res.json();
      if (json.success) {
        setIsAlertModalOpen(false);
        alert(`Notification dispatched to ${selectedStudent.name}!`);
      }
    } catch (err) {
      console.error('Error sending alert', err);
    }
  };

  const handleSaveStudent = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      if (isEditModalOpen && selectedStudent) {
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
      } else {
        const res = await fetch('/api/admin/students', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(formData),
        });
        const json = await res.json();
        if (json.success) {
          setStudents((prev) => [json.data, ...prev]);
          setSelectedStudent(json.data);
          setIsAddModalOpen(false);
        }
      }
    } catch (err) {
      console.error('Error saving student', err);
    }
  };

  const handleDeleteStudent = async (id: string) => {
    if (!confirm('Are you sure you want to remove this student profile?')) return;
    try {
      const res = await fetch(`/api/admin/students?id=${id}`, { method: 'DELETE' });
      const json = await res.json();
      if (json.success) {
        setStudents((prev) => prev.filter((s) => s.id !== id));
        setSelectedStudent(students.find((s) => s.id !== id) || null);
      }
    } catch (err) {
      console.error('Error deleting student', err);
    }
  };

  return (
    <AdminShell
      title="Student Scholars Management"
      subtitle="Comprehensive Scholar Administration, Sparks Allocation & Profile Governance"
      onRefresh={fetchStudents}
      isRefreshing={loading}
    >
      <div className="space-y-8">
        {/* KPI Strip */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-3">
          <MetricCard
            title="Total Scholars"
            value={students.length.toString()}
            subtitle="Registered in CRM"
            change="100% Active"
            isImportant={true}
            icon={Users}
            iconColor="#5B8A3C"
          />
          <MetricCard
            title="Verified Credentials"
            value={students.filter((s) => s.isVerified).length.toString()}
            subtitle="Campus Validated"
            change="Zero Fake Profiles"
            icon={ShieldCheck}
            iconColor="#34C759"
          />
          <MetricCard
            title="Sparks Balance Pool"
            value={students.reduce((a, b) => a + (b.sparksBalance || 0), 0).toLocaleString()}
            subtitle="Circulating Coins"
            change="Earned & Granted"
            icon={Sparkles}
            iconColor="#FF9500"
          />
        </div>

        {/* Action Controls & Filter Bar */}
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-4 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-4 shadow-sm">
          {/* Search Form */}
          <form onSubmit={handleSearchSubmit} className="relative flex-1">
            <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search by student name, roll number, or university email..."
              className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] pl-10 pr-4 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/60 dark:placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#5B8A3C]"
            />
          </form>

          {/* Status Filter & Add Student Button */}
          <div className="flex items-center gap-3">
            <select
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
              className="h-10 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 text-xs font-semibold text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
            >
              <option value="All">All Statuses</option>
              <option value="active">Active Only</option>
              <option value="suspended">Suspended Only</option>
            </select>

            <button
              onClick={() => {
                setFormData({
                  name: '',
                  email: '',
                  rollNo: '',
                  university: 'Punjab Tianjin University of Technology',
                  major: 'Software Engineering Technology',
                  academicYear: '2024-2028',
                  gender: 'male',
                  phoneNumber: '+92 300 1234567',
                  dob: '2004-06-15',
                  sparksBalance: 500,
                  currentStreak: 1,
                  streakShields: 2,
                  isVerified: true,
                  isPro: false,
                  status: 'active',
                });
                setIsAddModalOpen(true);
              }}
              className="flex h-10 items-center gap-2 rounded-xl bg-[#5B8A3C] px-4 text-xs font-bold text-white transition-colors hover:bg-[#4d7532] shadow-sm"
            >
              <Plus className="h-4 w-4" />
              <span>Enroll Student</span>
            </button>
          </div>
        </div>

        {/* Selected Student Active Command Card (Thick Border) */}
        {selectedStudent && (
          <div className="rounded-3xl border-2 border-[#5B8A3C] dark:border-[#8EB665] bg-white dark:bg-[#1B231D] p-6 shadow-sm">
            <div className="flex flex-col lg:flex-row lg:items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-5 gap-4">
              <div className="flex items-center gap-4">
                <div className="relative">
                  <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-[#5B8A3C] text-lg font-bold text-white shadow-sm">
                    {selectedStudent.name.split(' ').map((n) => n[0]).join('')}
                  </div>
                  {selectedStudent.isPro && (
                    <div className="absolute -top-1.5 -right-1.5 flex h-6 w-6 items-center justify-center rounded-full bg-[#FF9500] text-white shadow-sm" title="Syncra Pro VIP">
                      <Crown className="h-3.5 w-3.5" />
                    </div>
                  )}
                </div>

                <div>
                  <div className="flex items-center gap-2">
                    <h2 className="text-xl font-bold text-[#151C16] dark:text-[#F0F4E8]">
                      {selectedStudent.name}
                    </h2>
                    {selectedStudent.isVerified ? (
                      <span className="flex items-center gap-1 rounded-full bg-[#E8F2D8] dark:bg-[#222B25] px-2.5 py-0.5 text-[11px] font-bold text-[#5B8A3C] dark:text-[#8EB665] border border-[#5B8A3C]/30">
                        <CheckCircle2 className="h-3 w-3" />
                        <span>Verified</span>
                      </span>
                    ) : (
                      <span className="rounded-full bg-[#FFF1F0] dark:bg-[#3B2220] px-2.5 py-0.5 text-[11px] font-bold text-[#FF453A] border border-[#FF453A]/30">
                        Unverified
                      </span>
                    )}
                  </div>
                  <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                    {selectedStudent.rollNo} · {selectedStudent.email} · {selectedStudent.university}
                  </p>
                  <p className="mt-0.5 text-[11px] text-[#5F7362]/80 dark:text-[#9BAE9A]/80">
                    Phone: {selectedStudent.phoneNumber || '+92 300 1234567'} · Gender: {selectedStudent.gender || 'Male'} · DOB: {selectedStudent.dob || '2004-06-15'} · Batch: {selectedStudent.academicYear || '2024-2028'}
                  </p>
                </div>
              </div>

              {/* Administrative Action Controls */}
              <div className="flex flex-wrap items-center gap-2.5">
                <button
                  onClick={() => {
                    setSparksAdjustment(100);
                    setIsSparksModalOpen(true);
                  }}
                  className="flex items-center gap-1.5 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 py-2 text-xs font-bold text-[#5856D6] hover:border-[#5856D6] transition-colors"
                >
                  <Sparkles className="h-3.5 w-3.5" />
                  <span>Adjust Sparks ({selectedStudent.sparksBalance})</span>
                </button>

                <button
                  onClick={() => {
                    setStreakAdjustment(selectedStudent.currentStreak);
                    setShieldsAdjustment(selectedStudent.streakShields);
                    setIsStreakModalOpen(true);
                  }}
                  className="flex items-center gap-1.5 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 py-2 text-xs font-bold text-[#FF9500] hover:border-[#FF9500] transition-colors"
                >
                  <Flame className="h-3.5 w-3.5" />
                  <span>Streak ({selectedStudent.currentStreak}d)</span>
                </button>

                <button
                  onClick={() => handleTogglePro(selectedStudent)}
                  className={`flex items-center gap-1.5 rounded-xl border px-3 py-2 text-xs font-bold transition-colors ${
                    selectedStudent.isPro
                      ? 'border-[#5B8A3C] bg-[#E8F2D8] text-[#5B8A3C] dark:bg-[#222B25] dark:text-[#8EB665]'
                      : 'border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] text-[#5F7362] dark:text-[#9BAE9A]'
                  }`}
                >
                  <Crown className="h-3.5 w-3.5" />
                  <span>{selectedStudent.isPro ? 'Pro VIP Active' : 'Grant Pro VIP'}</span>
                </button>

                <button
                  onClick={() => handleToggleVerification(selectedStudent)}
                  className="flex items-center gap-1.5 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#5B8A3C] transition-colors"
                >
                  <ShieldCheck className="h-3.5 w-3.5" />
                  <span>{selectedStudent.isVerified ? 'Revoke Verification' : 'Verify Scholar'}</span>
                </button>

                <button
                  onClick={() => setIsAlertModalOpen(true)}
                  className="flex items-center gap-1.5 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#5B8A3C] transition-colors"
                >
                  <Send className="h-3.5 w-3.5" />
                  <span>Send Direct Alert</span>
                </button>

                <button
                  onClick={() => handleResetPassword(selectedStudent)}
                  className="flex items-center gap-1.5 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#FF9500] transition-colors"
                >
                  <KeyRound className="h-3.5 w-3.5" />
                  <span>Reset Access Key</span>
                </button>
              </div>
            </div>

            {/* Quick Metrics Bar */}
            <div className="mt-5 grid grid-cols-2 sm:grid-cols-4 gap-3">
              <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3">
                <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                  Total Study Hours
                </p>
                <p className="mt-1 text-lg font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  {selectedStudent.totalStudyHours}h
                </p>
              </div>
              <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3">
                <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                  Completed Habits
                </p>
                <p className="mt-1 text-lg font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  {selectedStudent.completedTasksCount} Tasks
                </p>
              </div>
              <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3">
                <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                  Streak Shields
                </p>
                <p className="mt-1 text-lg font-bold text-[#34C759]">
                  {selectedStudent.streakShields} Active
                </p>
              </div>
              <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3">
                <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                  Account Status
                </p>
                <p className="mt-1 text-lg font-bold text-[#5B8A3C] dark:text-[#8EB665] capitalize">
                  {selectedStudent.status}
                </p>
              </div>
            </div>
          </div>
        )}

        {/* Temporary Password Modal Alert */}
        {tempPasswordResult && (
          <div className="rounded-2xl border-2 border-[#FF9500] bg-[#FFF9F2] dark:bg-[#2B231A] p-4 text-xs flex items-center justify-between">
            <div>
              <p className="font-bold text-[#FF9500]">Temporary Access Key Generated:</p>
              <p className="mt-1 font-mono text-sm font-bold text-[#151C16] dark:text-[#F0F4E8]">
                {tempPasswordResult}
              </p>
              <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">
                Share this key with the student to verify their password reset.
              </p>
            </div>
            <button
              onClick={() => setTempPasswordResult(null)}
              className="rounded-lg border border-[#FF9500] px-3 py-1.5 font-bold text-[#FF9500] hover:bg-[#FF9500] hover:text-white transition-colors"
            >
              Dismiss
            </button>
          </div>
        )}

        {/* Students Table (Subtle Border) */}
        <div className="overflow-hidden rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] shadow-sm">
          <table className="w-full text-left text-xs">
            <thead className="border-b border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
              <tr>
                <th className="px-6 py-3.5">Student Scholar</th>
                <th className="px-6 py-3.5">Roll Number</th>
                <th className="px-6 py-3.5">University & Major</th>
                <th className="px-6 py-3.5">Sparks Balance</th>
                <th className="px-6 py-3.5">Streak</th>
                <th className="px-6 py-3.5">Status</th>
                <th className="px-6 py-3.5 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#E2E8DF] dark:divide-[#2E3B32]">
              {students.map((student) => {
                const isSelected = selectedStudent?.id === student.id;

                return (
                  <tr
                    key={student.id}
                    onClick={() => setSelectedStudent(student)}
                    className={`cursor-pointer transition-colors ${
                      isSelected
                        ? 'bg-[#E8F2D8]/40 dark:bg-[#222B25]/60'
                        : 'hover:bg-[#F6F8F5] dark:hover:bg-[#222B25]/30'
                    }`}
                  >
                    <td className="px-6 py-4">
                      <div className="flex items-center gap-3">
                        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-[#5B8A3C] text-xs font-bold text-white">
                          {student.name.split(' ').map((n) => n[0]).join('')}
                        </div>
                        <div>
                          <p className="font-bold text-[#151C16] dark:text-[#F0F4E8]">
                            {student.name}
                          </p>
                          <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">
                            {student.email}
                          </p>
                        </div>
                      </div>
                    </td>

                    <td className="px-6 py-4 font-mono font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                      {student.rollNo}
                    </td>

                    <td className="px-6 py-4">
                      <p className="font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                        {student.university}
                      </p>
                      <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">
                        {student.major} ({student.academicYear})
                      </p>
                    </td>

                    <td className="px-6 py-4">
                      <span className="inline-flex items-center gap-1 rounded-full bg-[#F6F8F5] dark:bg-[#222B25] px-2.5 py-1 font-bold text-[#5856D6] border border-[#E2E8DF] dark:border-[#2E3B32]">
                        <Sparkles className="h-3 w-3" />
                        <span>{student.sparksBalance}</span>
                      </span>
                    </td>

                    <td className="px-6 py-4">
                      <span className="inline-flex items-center gap-1 rounded-full bg-[#F6F8F5] dark:bg-[#222B25] px-2.5 py-1 font-bold text-[#FF9500] border border-[#E2E8DF] dark:border-[#2E3B32]">
                        <Flame className="h-3 w-3" />
                        <span>{student.currentStreak}d</span>
                      </span>
                    </td>

                    <td className="px-6 py-4">
                      <span
                        className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-[11px] font-bold ${
                          student.status === 'active'
                            ? 'bg-[#E8F2D8] text-[#5B8A3C] dark:bg-[#222B25] dark:text-[#8EB665]'
                            : 'bg-[#FFF1F0] text-[#FF453A] dark:bg-[#3B2220]'
                        }`}
                      >
                        {student.status}
                      </span>
                    </td>

                    <td className="px-6 py-4 text-right">
                      <div className="flex items-center justify-end gap-2">
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            setSelectedStudent(student);
                            setFormData({
                              name: student.name,
                              email: student.email,
                              rollNo: student.rollNo,
                              university: student.university,
                              major: student.major,
                              academicYear: student.academicYear,
                              gender: student.gender || 'male',
                              phoneNumber: student.phoneNumber || '+92 300 1234567',
                              dob: student.dob || '2004-06-15',
                              sparksBalance: student.sparksBalance,
                              currentStreak: student.currentStreak,
                              streakShields: student.streakShields,
                              isVerified: student.isVerified,
                              isPro: student.isPro,
                              status: student.status,
                            });
                            setIsEditModalOpen(true);
                          }}
                          className="rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#5B8A3C] hover:text-[#5B8A3C] transition-colors"
                          title="Edit Profile"
                        >
                          <Edit className="h-3.5 w-3.5" />
                        </button>
                        {students.length > 1 && (
                          <button
                            onClick={(e) => {
                              e.stopPropagation();
                              handleDeleteStudent(student.id);
                            }}
                            className="rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#FF453A] hover:text-[#FF453A] transition-colors"
                            title="Delete Student"
                          >
                            <Trash2 className="h-3.5 w-3.5" />
                          </button>
                        )}
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>

        {/* Modal: Adjust Sparks */}
        {isSparksModalOpen && selectedStudent && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-md rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  Adjust Sparks for {selectedStudent.name}
                </h3>
                <button
                  onClick={() => setIsSparksModalOpen(false)}
                  className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <div className="mt-4 space-y-4 text-xs">
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Sparks Adjustment Amount (Positive to add, Negative to deduct)
                  </label>
                  <input
                    type="number"
                    value={sparksAdjustment}
                    onChange={(e) => setSparksAdjustment(parseInt(e.target.value) || 0)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Reason for Adjustment
                  </label>
                  <input
                    type="text"
                    value={sparksReason}
                    onChange={(e) => setSparksReason(e.target.value)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3">
                  <span className="text-[#5F7362] dark:text-[#9BAE9A]">New Resulting Balance: </span>
                  <span className="font-bold text-[#5856D6]">
                    {Math.max(0, selectedStudent.sparksBalance + sparksAdjustment)} Sparks
                  </span>
                </div>
              </div>

              <div className="mt-6 flex items-center justify-end gap-3 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                <button
                  onClick={() => setIsSparksModalOpen(false)}
                  className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  Cancel
                </button>
                <button
                  onClick={handleAdjustSparks}
                  className="rounded-xl bg-[#5B8A3C] px-4 py-2 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
                >
                  Apply Sparks
                </button>
              </div>
            </div>
          </div>
        )}

        {/* Modal: Adjust Streak */}
        {isStreakModalOpen && selectedStudent && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-md rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  Adjust Streak & Shields for {selectedStudent.name}
                </h3>
                <button
                  onClick={() => setIsStreakModalOpen(false)}
                  className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <div className="mt-4 space-y-4 text-xs">
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Current Streak (Days)
                  </label>
                  <input
                    type="number"
                    value={streakAdjustment}
                    onChange={(e) => setStreakAdjustment(parseInt(e.target.value) || 0)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Streak Shields Count (Max 2)
                  </label>
                  <input
                    type="number"
                    max={2}
                    min={0}
                    value={shieldsAdjustment}
                    onChange={(e) => setShieldsAdjustment(parseInt(e.target.value) || 0)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>
              </div>

              <div className="mt-6 flex items-center justify-end gap-3 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                <button
                  onClick={() => setIsStreakModalOpen(false)}
                  className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  Cancel
                </button>
                <button
                  onClick={handleAdjustStreak}
                  className="rounded-xl bg-[#FF9500] px-4 py-2 text-xs font-bold text-white hover:bg-[#e08300] transition-colors shadow-sm"
                >
                  Update Streak
                </button>
              </div>
            </div>
          </div>
        )}

        {/* Modal: Direct Alert */}
        {isAlertModalOpen && selectedStudent && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-md rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  Send Direct Alert to {selectedStudent.name}
                </h3>
                <button
                  onClick={() => setIsAlertModalOpen(false)}
                  className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <div className="mt-4 space-y-4 text-xs">
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Notification Title
                  </label>
                  <input
                    type="text"
                    value={alertTitle}
                    onChange={(e) => setAlertTitle(e.target.value)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Message Content
                  </label>
                  <textarea
                    rows={3}
                    value={alertMessage}
                    onChange={(e) => setAlertMessage(e.target.value)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>
              </div>

              <div className="mt-6 flex items-center justify-end gap-3 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                <button
                  onClick={() => setIsAlertModalOpen(false)}
                  className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  Cancel
                </button>
                <button
                  onClick={handleSendAlert}
                  className="rounded-xl bg-[#5B8A3C] px-4 py-2 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
                >
                  Dispatch Alert
                </button>
              </div>
            </div>
          </div>
        )}

        {/* Modal: Add or Edit Student */}
        {(isAddModalOpen || isEditModalOpen) && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-lg rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  {isEditModalOpen ? 'Edit Student Profile' : 'Enroll New Student'}
                </h3>
                <button
                  onClick={() => {
                    setIsAddModalOpen(false);
                    setIsEditModalOpen(false);
                  }}
                  className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={handleSaveStudent} className="mt-4 space-y-4 text-xs">
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Full Name *</label>
                    <input
                      type="text"
                      required
                      value={formData.name}
                      onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Roll Number *</label>
                    <input
                      type="text"
                      required
                      value={formData.rollNo}
                      onChange={(e) => setFormData({ ...formData, rollNo: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Academic Email *</label>
                    <input
                      type="email"
                      required
                      value={formData.email}
                      onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Phone Number</label>
                    <input
                      type="tel"
                      value={formData.phoneNumber}
                      onChange={(e) => setFormData({ ...formData, phoneNumber: e.target.value })}
                      placeholder="+92 300 1234567"
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-3 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Gender</label>
                    <select
                      value={formData.gender}
                      onChange={(e) =>
                        setFormData({ ...formData, gender: e.target.value as any })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    >
                      <option value="male">Male</option>
                      <option value="female">Female</option>
                      <option value="other">Other</option>
                    </select>
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Date of Birth</label>
                    <input
                      type="date"
                      value={formData.dob}
                      onChange={(e) => setFormData({ ...formData, dob: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Academic Batch</label>
                    <input
                      type="text"
                      value={formData.academicYear}
                      onChange={(e) => setFormData({ ...formData, academicYear: e.target.value })}
                      placeholder="2024-2028"
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">University *</label>
                    <input
                      type="text"
                      required
                      value={formData.university}
                      onChange={(e) => setFormData({ ...formData, university: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Major / Degree *</label>
                    <input
                      type="text"
                      required
                      value={formData.major}
                      onChange={(e) => setFormData({ ...formData, major: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-3 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Sparks Balance</label>
                    <input
                      type="number"
                      min={0}
                      value={formData.sparksBalance}
                      onChange={(e) =>
                        setFormData({ ...formData, sparksBalance: parseInt(e.target.value) || 0 })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Streak Days</label>
                    <input
                      type="number"
                      min={0}
                      value={formData.currentStreak}
                      onChange={(e) =>
                        setFormData({ ...formData, currentStreak: parseInt(e.target.value) || 0 })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Streak Shields</label>
                    <input
                      type="number"
                      min={0}
                      max={5}
                      value={formData.streakShields}
                      onChange={(e) =>
                        setFormData({ ...formData, streakShields: parseInt(e.target.value) || 0 })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none"
                    />
                  </div>
                </div>

                <div className="flex items-center gap-6 pt-2">
                  <label className="flex items-center gap-2 cursor-pointer font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                    <input
                      type="checkbox"
                      checked={formData.isVerified}
                      onChange={(e) => setFormData({ ...formData, isVerified: e.target.checked })}
                      className="h-4 w-4 rounded-md accent-[#5B8A3C]"
                    />
                    <span>Verified Academic ID</span>
                  </label>

                  <label className="flex items-center gap-2 cursor-pointer font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                    <input
                      type="checkbox"
                      checked={formData.isPro}
                      onChange={(e) => setFormData({ ...formData, isPro: e.target.checked })}
                      className="h-4 w-4 rounded-md accent-[#5856D6]"
                    />
                    <span>Syncra Pro VIP</span>
                  </label>
                </div>

                <div className="flex items-center justify-end gap-3 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                  <button
                    type="button"
                    onClick={() => {
                      setIsAddModalOpen(false);
                      setIsEditModalOpen(false);
                    }}
                    className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#5B8A3C] px-5 py-2 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
                  >
                    {isEditModalOpen ? 'Save Changes' : 'Enroll Student'}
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
