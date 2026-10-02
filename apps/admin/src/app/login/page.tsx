'use client';

import React, { useState, Suspense } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import Image from 'next/image';
import {
  Lock,
  Mail,
  Eye,
  EyeOff,
  ShieldCheck,
  KeyRound,
  ArrowRight,
  AlertCircle,
  Sun,
  Moon,
} from 'lucide-react';
import { SUPER_ADMIN_CREDENTIALS } from '@/lib/auth';
import { useTheme } from '@/components/ThemeProvider';

function LoginFormContent() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const redirectPath = searchParams.get('redirect') || '/';

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [rememberMe, setRememberMe] = useState(true);
  const [loading, setLoading] = useState(false);
  const [errorMessage, setErrorMessage] = useState('');

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setErrorMessage('');

    try {
      const res = await fetch('/api/auth/admin-login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email, password, rememberMe }),
      });

      const json = await res.json();

      if (json.success) {
        router.push(redirectPath);
      } else {
        setErrorMessage(json.error || 'Authentication failed. Please verify administrative credentials.');
      }
    } catch (err: any) {
      setErrorMessage(err.message || 'Network error during login request.');
    } finally {
      setLoading(false);
    }
  };

  const fillDemoCredentials = () => {
    setEmail(SUPER_ADMIN_CREDENTIALS.email);
    setPassword(SUPER_ADMIN_CREDENTIALS.password);
    setErrorMessage('');
  };

  return (
    <div className="w-full max-w-md space-y-6">
      {/* Mobile Logo */}
      <div className="flex lg:hidden items-center gap-3">
        <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#5B8A3C] p-1.5 shadow-sm">
          <Image
            src="/syncra_logo_light.png"
            alt="Syncra Logo"
            width={28}
            height={28}
            className="object-contain"
          />
        </div>
        <span className="text-lg font-bold text-[#151C16] dark:text-[#F0F4E8]">Syncra Admin</span>
      </div>

      <div>
        <h2 className="text-2xl font-bold tracking-tight text-[#151C16] dark:text-[#F0F4E8]">
          Sign in to Admin Console
        </h2>
        <p className="mt-1.5 text-xs text-[#5F7362] dark:text-[#9BAE9A]">
          Authorized access only. All actions are logged and audited.
        </p>
      </div>

      {/* Auto-Fill Shortcut */}
      <div className="rounded-2xl border border-[#5B8A3C]/30 bg-[#E8F2D8]/50 dark:bg-[#222B25] p-3.5 text-xs">
        <div className="flex items-center justify-between">
          <div>
            <p className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Xain Wolf (Super Admin)</p>
            <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">superadmin@syncra.edu</p>
          </div>
          <button
            type="button"
            onClick={fillDemoCredentials}
            className="flex items-center gap-1.5 rounded-xl bg-[#5B8A3C] px-3 py-1.5 text-xs font-bold text-white transition-colors hover:bg-[#4d7532] shadow-sm"
          >
            <KeyRound className="h-3.5 w-3.5" />
            <span>Auto-Fill</span>
          </button>
        </div>
      </div>

      {/* Error Alert */}
      {errorMessage && (
        <div className="flex items-start gap-2.5 rounded-xl border border-[#FF453A]/30 bg-[#FFF1F0] dark:bg-[#3B2220] p-3.5 text-xs text-[#FF453A]">
          <AlertCircle className="h-4 w-4 shrink-0 mt-0.5" />
          <span>{errorMessage}</span>
        </div>
      )}

      {/* Form */}
      <form onSubmit={handleLogin} className="space-y-4">
        <div>
          <label className="block text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
            Administrative Email
          </label>
          <div className="relative mt-1.5">
            <Mail className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="superadmin@syncra.edu"
              className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#1B231D] py-2.5 pl-10 pr-4 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/50 dark:placeholder-[#9BAE9A]/50 outline-none transition-all focus:border-[#5B8A3C]"
              required
            />
          </div>
        </div>

        <div>
          <label className="block text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
            Password
          </label>
          <div className="relative mt-1.5">
            <Lock className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
            <input
              type={showPassword ? 'text' : 'password'}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="••••••••••••"
              className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#1B231D] py-2.5 pl-10 pr-10 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/50 dark:placeholder-[#9BAE9A]/50 outline-none transition-all focus:border-[#5B8A3C]"
              required
            />
            <button
              type="button"
              onClick={() => setShowPassword(!showPassword)}
              className="absolute right-3 top-1/2 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A] hover:text-[#151C16] dark:hover:text-[#F0F4E8]"
            >
              {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
            </button>
          </div>
        </div>

        <div className="flex items-center justify-between text-xs pt-1">
          <label className="flex items-center gap-2 text-[#5F7362] dark:text-[#9BAE9A] cursor-pointer">
            <input
              type="checkbox"
              checked={rememberMe}
              onChange={(e) => setRememberMe(e.target.checked)}
              className="rounded border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#1B231D] text-[#5B8A3C]"
            />
            <span>Remember session</span>
          </label>

          <span className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">Dual-Custody Active</span>
        </div>

        <button
          type="submit"
          disabled={loading}
          className="flex w-full items-center justify-center gap-2 rounded-xl bg-[#5B8A3C] py-3 text-xs font-bold text-white shadow-sm transition-colors hover:bg-[#4d7532] disabled:opacity-50"
        >
          {loading ? (
            <div className="h-4 w-4 animate-spin rounded-full border-2 border-white border-t-transparent" />
          ) : (
            <>
              <span>Sign In to Admin Portal</span>
              <ArrowRight className="h-4 w-4" />
            </>
          )}
        </button>
      </form>

      <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#1B231D] p-3 text-center text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">
        <p>Protected by Enterprise Edge Token Validation & TLS Encryption</p>
      </div>
    </div>
  );
}

export default function AdminLoginPage() {
  const { theme, toggleTheme } = useTheme();

  return (
    <div className="flex min-h-screen bg-[var(--bg-base)] text-[var(--text-primary)]">
      {/* Theme Toggle Top Right */}
      <div className="absolute right-6 top-6 z-50">
        <button
          onClick={toggleTheme}
          className="flex h-10 w-10 items-center justify-center rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] text-[#151C16] dark:text-[#F0F4E8] shadow-sm"
          title="Toggle Dark/Light Mode"
        >
          {theme === 'light' ? (
            <Moon className="h-4 w-4 text-[#5F7362]" />
          ) : (
            <Sun className="h-4 w-4 text-[#FF9500]" />
          )}
        </button>
      </div>

      {/* Left Column: Visual Image & Brand Hero */}
      <div className="hidden lg:flex lg:w-1/2 flex-col justify-between border-r border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#1B231D] p-10">
        <div>
          {/* Logo Lockup */}
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#5B8A3C] p-2 shadow-sm">
              <Image
                src="/syncra_logo_light.png"
                alt="Syncra Logo"
                width={32}
                height={32}
                className="object-contain"
              />
            </div>
            <div>
              <span className="text-xl font-bold tracking-tight text-[#151C16] dark:text-[#F0F4E8]">
                Syncra Admin
              </span>
              <p className="text-xs font-semibold text-[#5B8A3C] dark:text-[#8EB665]">
                Academic Governance & Student CRM
              </p>
            </div>
          </div>

          {/* Hero Visual Image Card */}
          <div className="mt-8 relative overflow-hidden rounded-3xl border-2 border-[#5B8A3C] dark:border-[#8EB665] shadow-md">
            <Image
              src="/images/admin_login_hero.jpg"
              alt="Academic Dashboard Visual"
              width={700}
              height={500}
              className="object-cover w-full h-[360px]"
              priority
            />
            <div className="absolute inset-0 bg-gradient-to-t from-black/60 via-black/10 to-transparent flex flex-col justify-end p-6">
              <span className="inline-flex w-fit items-center gap-1.5 rounded-full bg-[#5B8A3C] px-3 py-1 text-xs font-bold text-white shadow-sm">
                <ShieldCheck className="h-3.5 w-3.5" />
                <span>SuperAdmin Workspace</span>
              </span>
              <h3 className="mt-2 text-lg font-bold text-white">
                Comprehensive Governance for Student Scholars
              </h3>
              <p className="text-xs text-white/80">
                Live habit velocity, Sparks economy controls, and academic roster telemetry.
              </p>
            </div>
          </div>
        </div>

        {/* Footer */}
        <div className="flex items-center justify-between border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4 text-xs text-[#5F7362] dark:text-[#9BAE9A]">
          <span className="font-semibold text-[#5B8A3C] dark:text-[#8EB665]">[SECURITY AIR-GAP ACTIVE]</span>
          <span>PTUT Software Engineering Technology</span>
        </div>
      </div>

      {/* Right Column: Sign-in Form */}
      <div className="flex w-full lg:w-1/2 flex-col justify-center items-center p-6 sm:p-12">
        <Suspense fallback={<div className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">Loading authentication console...</div>}>
          <LoginFormContent />
        </Suspense>
      </div>
    </div>
  );
}
