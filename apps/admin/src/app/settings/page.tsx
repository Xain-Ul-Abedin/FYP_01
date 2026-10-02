'use client';

import React, { useState } from 'react';
import AdminShell from '@/components/AdminShell';
import {
  ShieldCheck,
  KeyRound,
  Bell,
  Database,
  Lock,
  User,
  CheckCircle2,
  Save,
  Moon,
  Sun,
  Server,
  Zap,
} from 'lucide-react';
import { useTheme } from '@/components/ThemeProvider';

export default function AdminSettingsPage() {
  const { theme, toggleTheme } = useTheme();

  // Admin Profile State
  const [name, setName] = useState('Xain Wolf');
  const [email, setEmail] = useState('superadmin@syncra.edu');
  const [role] = useState('Super Administrator');
  const [department, setDepartment] = useState('System Architecture & Operations');

  // Password Change State
  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [passwordStatus, setPasswordStatus] = useState<string | null>(null);

  // Preference Toggles
  const [emailAlerts, setEmailAlerts] = useState(true);
  const [dualCustody, setDualCustody] = useState(true);
  const [autoSync, setAutoSync] = useState(true);
  const [saveSuccess, setSaveSuccess] = useState(false);

  const handleSaveProfile = (e: React.FormEvent) => {
    e.preventDefault();
    setSaveSuccess(true);
    setTimeout(() => setSaveSuccess(false), 3000);
  };

  const handleUpdatePassword = (e: React.FormEvent) => {
    e.preventDefault();
    if (newPassword !== confirmPassword) {
      setPasswordStatus('[ERROR] Passwords do not match');
      return;
    }
    if (newPassword.length < 8) {
      setPasswordStatus('[ERROR] Password must be at least 8 characters');
      return;
    }
    setPasswordStatus('[SUCCESS] SuperAdmin password updated successfully');
    setCurrentPassword('');
    setNewPassword('');
    setConfirmPassword('');
    setTimeout(() => setPasswordStatus(null), 3500);
  };

  return (
    <AdminShell
      title="Admin Settings & Profile"
      subtitle="SuperAdmin Profile Governance, Security Policies & System Infrastructure"
    >
      <div className="space-y-8 max-w-5xl">
        {/* Profile Overview Card (Thick Border) */}
        <div className="rounded-3xl border-2 border-[#5B8A3C] dark:border-[#8EB665] bg-white dark:bg-[#1B231D] p-6 shadow-sm">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-5 gap-4">
            <div className="flex items-center gap-4">
              <div className="flex h-16 w-16 items-center justify-center rounded-2xl bg-[#5B8A3C] text-xl font-bold text-white shadow-sm">
                XW
              </div>
              <div>
                <div className="flex items-center gap-2">
                  <h2 className="text-xl font-bold text-[#151C16] dark:text-[#F0F4E8]">{name}</h2>
                  <span className="flex items-center gap-1 rounded-full bg-[#E8F2D8] dark:bg-[#222B25] px-2.5 py-0.5 text-[11px] font-bold text-[#5B8A3C] dark:text-[#8EB665] border border-[#5B8A3C]/30">
                    <ShieldCheck className="h-3 w-3" />
                    <span>{role}</span>
                  </span>
                </div>
                <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">{email} · {department}</p>
              </div>
            </div>

            <button
              onClick={toggleTheme}
              className="flex items-center gap-2 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3.5 py-2 text-xs font-semibold text-[#151C16] dark:text-[#F0F4E8] hover:border-[#5B8A3C] transition-colors"
            >
              {theme === 'light' ? (
                <>
                  <Moon className="h-4 w-4 text-[#5F7362]" />
                  <span>Switch to Dark Mode</span>
                </>
              ) : (
                <>
                  <Sun className="h-4 w-4 text-[#FF9500]" />
                  <span>Switch to Light Mode</span>
                </>
              )}
            </button>
          </div>

          {/* Profile Edit Form */}
          <form onSubmit={handleSaveProfile} className="mt-5 space-y-4 text-xs">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                  Administrator Full Name
                </label>
                <input
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                />
              </div>

              <div>
                <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                  Administrative Email
                </label>
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                />
              </div>

              <div>
                <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                  Department & Faculty
                </label>
                <input
                  type="text"
                  value={department}
                  onChange={(e) => setDepartment(e.target.value)}
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                />
              </div>

              <div>
                <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                  Security Role Level
                </label>
                <input
                  type="text"
                  disabled
                  value={role}
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#E8F2D8]/50 dark:bg-[#131715] p-2.5 text-xs text-[#5B8A3C] dark:text-[#8EB665] font-bold"
                />
              </div>
            </div>

            <div className="flex items-center justify-between border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
              {saveSuccess ? (
                <span className="flex items-center gap-1.5 text-xs font-bold text-[#34C759]">
                  <CheckCircle2 className="h-4 w-4" />
                  <span>Profile updated successfully</span>
                </span>
              ) : (
                <span className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                  Changes will apply across all operational sessions.
                </span>
              )}

              <button
                type="submit"
                className="flex items-center gap-2 rounded-xl bg-[#5B8A3C] px-5 py-2.5 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
              >
                <Save className="h-4 w-4" />
                <span>Save Profile Changes</span>
              </button>
            </div>
          </form>
        </div>

        {/* Security & Password Settings (Subtle Border) */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Change Password Card */}
          <div className="rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-sm">
            <div className="flex items-center gap-3 border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#F6F8F5] dark:bg-[#222B25] text-[#5B8A3C] dark:text-[#8EB665]">
                <KeyRound className="h-5 w-5" />
              </div>
              <div>
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  Update Access Key
                </h3>
                <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                  Change SuperAdmin master password
                </p>
              </div>
            </div>

            <form onSubmit={handleUpdatePassword} className="mt-4 space-y-3.5 text-xs">
              <div>
                <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                  Current Password
                </label>
                <input
                  type="password"
                  required
                  value={currentPassword}
                  onChange={(e) => setCurrentPassword(e.target.value)}
                  placeholder="••••••••••••"
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                />
              </div>

              <div>
                <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                  New Password
                </label>
                <input
                  type="password"
                  required
                  value={newPassword}
                  onChange={(e) => setNewPassword(e.target.value)}
                  placeholder="••••••••••••"
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                />
              </div>

              <div>
                <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                  Confirm New Password
                </label>
                <input
                  type="password"
                  required
                  value={confirmPassword}
                  onChange={(e) => setConfirmPassword(e.target.value)}
                  placeholder="••••••••••••"
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                />
              </div>

              {passwordStatus && (
                <div
                  className={`rounded-xl p-2.5 text-xs font-semibold ${
                    passwordStatus.startsWith('[ERROR]')
                      ? 'bg-[#FFF1F0] text-[#FF453A] border border-[#FF453A]/30'
                      : 'bg-[#E8F2D8] text-[#5B8A3C] border border-[#5B8A3C]/30'
                  }`}
                >
                  {passwordStatus}
                </div>
              )}

              <button
                type="submit"
                className="w-full rounded-xl bg-[#5B8A3C] py-2.5 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
              >
                Update Master Password
              </button>
            </form>
          </div>

          {/* System Policies & Infrastructure Card */}
          <div className="rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-sm flex flex-col justify-between">
            <div>
              <div className="flex items-center gap-3 border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
                <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#F6F8F5] dark:bg-[#222B25] text-[#5B8A3C] dark:text-[#8EB665]">
                  <Server className="h-5 w-5" />
                </div>
                <div>
                  <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    System Policies & Health
                  </h3>
                  <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                    Security toggles and zero-cost server telemetry
                  </p>
                </div>
              </div>

              <div className="mt-4 space-y-3.5 text-xs">
                <div className="flex items-center justify-between rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3">
                  <div>
                    <p className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Dual-Custody Mode</p>
                    <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">
                      Requires administrative confirmation for student deletion
                    </p>
                  </div>
                  <input
                    type="checkbox"
                    checked={dualCustody}
                    onChange={(e) => setDualCustody(e.target.checked)}
                    className="h-4 w-4 rounded border-[#E2E8DF] text-[#5B8A3C]"
                  />
                </div>

                <div className="flex items-center justify-between rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3">
                  <div>
                    <p className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Automatic Habit Telemetry Sync</p>
                    <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">
                      Syncs student focus logs with database every 5 minutes
                    </p>
                  </div>
                  <input
                    type="checkbox"
                    checked={autoSync}
                    onChange={(e) => setAutoSync(e.target.checked)}
                    className="h-4 w-4 rounded border-[#E2E8DF] text-[#5B8A3C]"
                  />
                </div>

                <div className="flex items-center justify-between rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3">
                  <div>
                    <p className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Audit Email Notifications</p>
                    <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">
                      Receive security alerts on unauthorized access attempts
                    </p>
                  </div>
                  <input
                    type="checkbox"
                    checked={emailAlerts}
                    onChange={(e) => setEmailAlerts(e.target.checked)}
                    className="h-4 w-4 rounded border-[#E2E8DF] text-[#5B8A3C]"
                  />
                </div>
              </div>
            </div>

            <div className="mt-6 rounded-2xl border border-[#5B8A3C]/30 bg-[#E8F2D8]/40 dark:bg-[#222B25] p-3 text-xs flex items-center justify-between">
              <span className="font-semibold text-[#5B8A3C] dark:text-[#8EB665] flex items-center gap-1.5">
                <Zap className="h-4 w-4" />
                <span>Zero-Cost Serverless Architecture</span>
              </span>
              <span className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Active</span>
            </div>
          </div>
        </div>
      </div>
    </AdminShell>
  );
}
