'use client';

import React from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  LayoutDashboard,
  Users,
  Building2,
  CheckSquare,
  Sparkles,
  Palette,
  Users2,
  ShieldAlert,
  GraduationCap,
  LogOut,
} from 'lucide-react';

interface NavItem {
  name: string;
  href: string;
  icon: React.ElementType;
  badge?: string;
}

const navItems: NavItem[] = [
  { name: 'Executive Overview', href: '/', icon: LayoutDashboard },
  { name: 'Student Scholars', href: '/students', icon: Users, badge: '1,420' },
  { name: 'Institutions & Campuses', href: '/institutions', icon: Building2, badge: '5' },
  { name: 'Habits & Telemetry', href: '/habits', icon: CheckSquare },
  { name: 'Sparks Store & Perks', href: '/store', icon: Sparkles },
  { name: 'Avatar Studio & Drops', href: '/avatar-studio', icon: Palette },
  { name: 'Study Squads & Rank', href: '/squads', icon: Users2 },
  { name: 'Audit Logs & Security', href: '/audit-logs', icon: ShieldAlert },
];

export default function AdminSidebar() {
  const pathname = usePathname();

  return (
    <aside className="fixed left-0 top-0 z-40 h-screen w-64 border-r border-[#2E3B32] bg-[#1B231D]/95 backdrop-blur-xl transition-all">
      {/* Brand Header */}
      <div className="flex h-20 items-center gap-3 border-b border-[#2E3B32] px-6">
        <div className="flex h-10 w-10 items-center justify-center rounded-2xl bg-gradient-to-br from-[#8EB665] to-[#5B8A3C] shadow-lg shadow-[#8EB665]/20">
          <GraduationCap className="h-6 w-6 text-[#131715]" />
        </div>
        <div>
          <span className="font-bubble text-lg font-bold tracking-tight text-[#F0F4E8]">
            Syncra Admin
          </span>
          <p className="text-[11px] font-medium text-[#8EB665]">Enterprise Scholar CRM</p>
        </div>
      </div>

      {/* Navigation List */}
      <div className="flex flex-col justify-between h-[calc(100vh-5rem)] p-4">
        <nav className="space-y-1.5">
          <p className="px-3 pb-2 text-[10px] font-bold uppercase tracking-wider text-[#9BAE9A]">
            Core Modules
          </p>
          {navItems.map((item) => {
            const isActive = pathname === item.href;
            const Icon = item.icon;

            return (
              <Link
                key={item.href}
                href={item.href}
                className={`flex items-center justify-between rounded-xl px-3.5 py-2.5 text-xs font-semibold transition-all ${
                  isActive
                    ? 'bg-[#8EB665] text-[#131715] shadow-md shadow-[#8EB665]/20'
                    : 'text-[#9BAE9A] hover:bg-[#222B25] hover:text-[#F0F4E8]'
                }`}
              >
                <div className="flex items-center gap-3">
                  <Icon className={`h-4 w-4 ${isActive ? 'text-[#131715]' : 'text-[#8EB665]'}`} />
                  <span>{item.name}</span>
                </div>
                {item.badge && (
                  <span
                    className={`rounded-full px-2 py-0.5 text-[10px] font-bold ${
                      isActive
                        ? 'bg-[#131715] text-[#8EB665]'
                        : 'border border-[#2E3B32] bg-[#131715] text-[#9BAE9A]'
                    }`}
                  >
                    {item.badge}
                  </span>
                )}
              </Link>
            );
          })}
        </nav>

        {/* User Identity & System Status Footer */}
        <div className="rounded-2xl border border-[#2E3B32] bg-[#222B25] p-3.5">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="relative">
                <div className="h-9 w-9 rounded-xl bg-[#5B8A3C] flex items-center justify-center font-bold text-white text-xs">
                  SA
                </div>
                <div className="absolute -bottom-0.5 -right-0.5 h-2.5 w-2.5 rounded-full border-2 border-[#222B25] bg-[#34C759]" />
              </div>
              <div className="overflow-hidden">
                <p className="truncate text-xs font-bold text-[#F0F4E8]">Siesta Orchestrator</p>
                <p className="truncate text-[10.5px] text-[#9BAE9A]">superadmin@syncra.edu</p>
              </div>
            </div>

            <button
              onClick={async () => {
                await fetch('/api/auth/admin-logout', { method: 'POST' });
                window.location.href = '/login';
              }}
              className="rounded-lg border border-[#2E3B32] p-1.5 text-[#9BAE9A] transition-colors hover:border-[#FF453A] hover:text-[#FF453A]"
              title="Terminate Admin Session"
            >
              <LogOut className="h-3.5 w-3.5" />
            </button>
          </div>
          <div className="mt-2.5 flex items-center justify-between border-t border-[#2E3B32] pt-2 text-[10px]">
            <span className="font-semibold text-[#8EB665]">[SYSTEM ONLINE]</span>
            <span className="text-[#9BAE9A]">v1.2.0-PROD</span>
          </div>
        </div>
      </div>
    </aside>
  );
}
