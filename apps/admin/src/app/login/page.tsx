'use client';

import React, { useState, Suspense } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import {
  GraduationCap,
  Lock,
  Mail,
  Eye,
  EyeOff,
  ShieldCheck,
  KeyRound,
  ArrowRight,
  AlertCircle,
} from 'lucide-react';
import { SUPER_ADMIN_CREDENTIALS } from '@/lib/auth';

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
    <div className="w-full max-w-md space-y-8">
      {/* Mobile Header */}
      <div className="flex lg:hidden items-center gap-3">
        <div className="flex h-10 w-10 items-center justify-center rounded-2xl bg-gradient-to-br from-[#8EB665] to-[#5B8A3C]">
          <GraduationCap className="h-5 w-5 text-[#131715]" />
        </div>
        <span className="text-lg font-bold text-[#F0F4E8]">Syncra Admin</span>
      </div>

      <div>
        <h2 className="text-2xl font-extrabold tracking-tight text-[#F0F4E8] sm:text-3xl">
          Sign in to Administrative Console
        </h2>
        <p className="mt-2 text-xs text-[#9BAE9A]">
          Authorized personnel only. All access attempts are cryptographically audited.
        </p>
      </div>

      {/* Quick Demo Fill Shortcut */}
      <div className="rounded-2xl border border-[#8EB665]/30 bg-[#8EB665]/10 p-3.5 text-xs">
        <div className="flex items-center justify-between">
          <div>
            <p className="font-bold text-[#F0F4E8]">SuperAdmin Root Credentials</p>
            <p className="text-[11px] text-[#9BAE9A]">superadmin@syncra.edu</p>
          </div>
          <button
            type="button"
            onClick={fillDemoCredentials}
            className="flex items-center gap-1.5 rounded-xl bg-[#8EB665] px-3 py-1.5 text-xs font-bold text-[#131715] transition-all hover:bg-[#7ea457]"
          >
            <KeyRound className="h-3.5 w-3.5" />
            <span>Auto-Fill</span>
          </button>
        </div>
      </div>

      {/* Error Banner */}
      {errorMessage && (
        <div className="flex items-start gap-2.5 rounded-xl border border-[#FF453A]/40 bg-[#FF453A]/10 p-3.5 text-xs text-[#FF453A]">
          <AlertCircle className="h-4 w-4 shrink-0 mt-0.5" />
          <span>{errorMessage}</span>
        </div>
      )}

      {/* Login Form */}
      <form onSubmit={handleLogin} className="space-y-4">
        <div>
          <label className="block text-xs font-semibold text-[#9BAE9A]">
            Administrative Email Address
          </label>
          <div className="relative mt-1.5">
            <Mail className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="superadmin@syncra.edu"
              className="w-full rounded-xl border border-[#2E3B32] bg-[#1B231D] py-2.5 pl-10 pr-4 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/50 outline-none transition-all focus:border-[#8EB665] focus:ring-1 focus:ring-[#8EB665]"
              required
            />
          </div>
        </div>

        <div>
          <label className="block text-xs font-semibold text-[#9BAE9A]">
            Cryptographic Password
          </label>
          <div className="relative mt-1.5">
            <Lock className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
            <input
              type={showPassword ? 'text' : 'password'}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="••••••••••••"
              className="w-full rounded-xl border border-[#2E3B32] bg-[#1B231D] py-2.5 pl-10 pr-10 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/50 outline-none transition-all focus:border-[#8EB665] focus:ring-1 focus:ring-[#8EB665]"
              required
            />
            <button
              type="button"
              onClick={() => setShowPassword(!showPassword)}
              className="absolute right-3 top-1/2 -translate-y-1/2 text-[#9BAE9A] hover:text-[#F0F4E8]"
            >
              {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
            </button>
          </div>
        </div>

        <div className="flex items-center justify-between text-xs pt-1">
          <label className="flex items-center gap-2 text-[#9BAE9A] cursor-pointer">
            <input
              type="checkbox"
              checked={rememberMe}
              onChange={(e) => setRememberMe(e.target.checked)}
              className="rounded border-[#2E3B32] bg-[#1B231D] text-[#8EB665] focus:ring-[#8EB665]"
            />
            <span>Remember session for 30 days</span>
          </label>

          <span className="text-[11px] text-[#9BAE9A]">Dual-Custody Enabled</span>
        </div>

        <button
          type="submit"
          disabled={loading}
          className="flex w-full items-center justify-center gap-2 rounded-xl bg-[#8EB665] py-3 text-xs font-bold text-[#131715] shadow-lg shadow-[#8EB665]/20 transition-all hover:bg-[#7ea457] disabled:opacity-50"
        >
          {loading ? (
            <div className="h-4 w-4 animate-spin rounded-full border-2 border-[#131715] border-t-transparent" />
          ) : (
            <>
              <span>Authenticate & Launch Console</span>
              <ArrowRight className="h-4 w-4" />
            </>
          )}
        </button>
      </form>

      {/* Security Compliance Footer */}
      <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-3 text-center text-[11px] text-[#9BAE9A]">
        <p>Protected by Enterprise Edge Token Validation & TLS 1.3 Encryption</p>
      </div>
    </div>
  );
}

export default function AdminLoginPage() {
  return (
    <div className="flex min-h-screen bg-[#131715] text-[#F0F4E8]">
      {/* Left Column: Brand Hero & Telemetry Matrix (Desktop) */}
      <div className="hidden lg:flex lg:w-1/2 flex-col justify-between border-r border-[#2E3B32] bg-gradient-to-br from-[#1B231D] via-[#131715] to-[#1B231D] p-12">
        <div>
          {/* Logo Lockup */}
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-gradient-to-br from-[#8EB665] to-[#5B8A3C] shadow-lg shadow-[#8EB665]/20">
              <GraduationCap className="h-6 w-6 text-[#131715]" />
            </div>
            <div>
              <span className="text-xl font-bold tracking-tight text-[#F0F4E8]">
                Syncra Admin
              </span>
              <p className="text-xs font-semibold text-[#8EB665]">Enterprise Academic Command Center</p>
            </div>
          </div>

          <div className="mt-20 max-w-lg space-y-6">
            <div className="inline-flex items-center gap-2 rounded-full border border-[#2E3B32] bg-[#222B25] px-3.5 py-1 text-xs font-bold text-[#8EB665]">
              <ShieldCheck className="h-4 w-4" />
              <span>Multi-Tenant Enterprise Portal v1.2</span>
            </div>

            <h1 className="text-4xl font-extrabold tracking-tight text-[#F0F4E8] leading-tight">
              Unified Administrative Governance for Student Scholars.
            </h1>

            <p className="text-sm text-[#9BAE9A] leading-relaxed">
              Manage multi-campus enrollment partitions, Sparks economy circulation, standardized habit sprint blueprints, vector avatar asset drops, and live security telemetry across higher education institutions.
            </p>

            {/* Feature Bento Pills */}
            <div className="grid grid-cols-2 gap-3 pt-4">
              <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D]/80 p-3.5 backdrop-blur-sm">
                <p className="text-[11px] font-bold uppercase tracking-wider text-[#9BAE9A]">Multi-Tenant</p>
                <p className="mt-1 text-sm font-bold text-[#F0F4E8]">5 University Campuses</p>
              </div>
              <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D]/80 p-3.5 backdrop-blur-sm">
                <p className="text-[11px] font-bold uppercase tracking-wider text-[#9BAE9A]">Token Velocity</p>
                <p className="mt-1 text-sm font-bold text-[#8EB665]">184,500 Sparks Ledger</p>
              </div>
              <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D]/80 p-3.5 backdrop-blur-sm">
                <p className="text-[11px] font-bold uppercase tracking-wider text-[#9BAE9A]">Real-Time Stream</p>
                <p className="mt-1 text-sm font-bold text-[#F0F4E8]">Live OTP Challenge HUD</p>
              </div>
              <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D]/80 p-3.5 backdrop-blur-sm">
                <p className="text-[11px] font-bold uppercase tracking-wider text-[#9BAE9A]">Security Protocol</p>
                <p className="mt-1 text-sm font-bold text-[#34C759]">HTTP-Only JWT Edge</p>
              </div>
            </div>
          </div>
        </div>

        {/* Footer Security Badges */}
        <div className="flex items-center justify-between border-t border-[#2E3B32] pt-6 text-xs text-[#9BAE9A]">
          <span className="font-mono text-[#8EB665]">[SECURITY AIR-GAP ACTIVE]</span>
          <span>PTUT Software Engineering Tech</span>
        </div>
      </div>

      {/* Right Column: Sign-in Form wrapped in Suspense */}
      <div className="flex w-full lg:w-1/2 flex-col justify-center items-center p-6 sm:p-12">
        <Suspense fallback={<div className="text-xs text-[#9BAE9A]">Loading authentication console...</div>}>
          <LoginFormContent />
        </Suspense>
      </div>
    </div>
  );
}
