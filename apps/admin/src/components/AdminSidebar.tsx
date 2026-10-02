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
  Settings,
  LogOut,
  ChevronLeft,
  ChevronRight,
  ShieldCheck,
} from 'lucide-react';
import SyncraLogo from './SyncraLogo';
import { useAppShell } from './ThemeProvider';

interface NavItem {
  name: string;
  href: string;
  icon: React.ElementType;
  badge?: string;
}

const navItems: NavItem[] = [
  { name: 'Executive Overview', href: '/', icon: LayoutDashboard },
  { name: 'Student Scholars', href: '/students', icon: Users, badge: '1' },
  { name: 'Habits & Coursework', href: '/habits', icon: CheckSquare, badge: '5' },
  { name: 'Campuses & Registry', href: '/institutions', icon: Building2, badge: '1' },
  { name: 'Store & Monetization', href: '/store', icon: Sparkles },
  { name: 'Avatar Character Studio', href: '/avatar-studio', icon: Palette },
  { name: 'Campus Study Squads', href: '/squads', icon: Users2, badge: '1' },
  { name: 'Activity & Audit Logs', href: '/audit-logs', icon: ShieldAlert },
  { name: 'Admin Settings', href: '/settings', icon: Settings },
];

export default function AdminSidebar() {
  const pathname = usePathname();
  const { isSidebarCollapsed, toggleSidebar } = useAppShell();

  return (
    <aside
      className={`fixed left-0 top-0 z-40 h-screen transition-all duration-300 ease-in-out border-r border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] flex flex-col justify-between select-none ${
        isSidebarCollapsed ? 'w-20' : 'w-64'
      }`}
    >
      {/* Brand Header */}
      <div>
        <div className="flex h-20 items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] px-3.5">
          <Link href="/" className="flex items-center overflow-hidden">
            <SyncraLogo
              size={36}
              showText={!isSidebarCollapsed}
              subtitle="Academic Command Hub"
            />
          </Link>

          {/* Persistent Collapse/Expand Toggle */}
          <button
            onClick={toggleSidebar}
            className="flex h-7 w-7 shrink-0 items-center justify-center rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] text-[#5F7362] dark:text-[#9BAE9A] hover:bg-[#F6F8F5] dark:hover:bg-[#222B25] transition-colors"
            title={isSidebarCollapsed ? 'Expand navigation' : 'Collapse navigation'}
          >
            {isSidebarCollapsed ? <ChevronRight className="h-4 w-4" /> : <ChevronLeft className="h-4 w-4" />}
          </button>
        </div>

        {/* Navigation List */}
        <div className="p-3">
          <nav className="space-y-1">
            {!isSidebarCollapsed && (
              <p className="px-3 pb-2 pt-1 text-[10px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                Navigation
              </p>
            )}
            {navItems.map((item) => {
              const isActive = pathname === item.href;
              const Icon = item.icon;

              return (
                <Link
                  key={item.href}
                  href={item.href}
                  title={isSidebarCollapsed ? item.name : undefined}
                  className={`group relative flex items-center rounded-xl px-3 py-2.5 text-xs font-semibold transition-all ${
                    isSidebarCollapsed ? 'justify-center' : 'justify-between'
                  } ${
                    isActive
                      ? 'border-2 border-[#5B8A3C] dark:border-[#8EB665] bg-[#E8F2D8] dark:bg-[#222B25] text-[#151C16] dark:text-[#F0F4E8] font-bold shadow-sm'
                      : 'border border-transparent text-[#5F7362] dark:text-[#9BAE9A] hover:bg-[#F6F8F5] dark:hover:bg-[#222B25] hover:text-[#151C16] dark:hover:text-[#F0F4E8]'
                  }`}
                >
                  <div className="flex items-center gap-3">
                    <Icon
                      className={`h-4 w-4 shrink-0 transition-colors ${
                        isActive
                          ? 'text-[#5B8A3C] dark:text-[#8EB665]'
                          : 'text-[#5F7362] dark:text-[#9BAE9A] group-hover:text-[#5B8A3C]'
                      }`}
                    />
                    {!isSidebarCollapsed && <span className="truncate">{item.name}</span>}
                  </div>
                  {!isSidebarCollapsed && item.badge && (
                    <span
                      className={`rounded-full px-2 py-0.5 text-[10px] font-bold ${
                        isActive
                          ? 'bg-[#5B8A3C] text-white'
                          : 'border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#131715] text-[#5F7362] dark:text-[#9BAE9A]'
                      }`}
                    >
                      {item.badge}
                    </span>
                  )}

                  {/* Tooltip on Collapsed Hover */}
                  {isSidebarCollapsed && (
                    <div className="absolute left-full ml-2 hidden rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#131715] px-2.5 py-1 text-xs font-bold text-[#151C16] dark:text-[#F0F4E8] shadow-md group-hover:block whitespace-nowrap z-50">
                      {item.name}
                    </div>
                  )}
                </Link>
              );
            })}
          </nav>
        </div>
      </div>

      {/* SuperAdmin Profile & Session Footer */}
      <div className="p-3">
        <div
          className={`rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3 transition-all ${
            isSidebarCollapsed ? 'text-center' : ''
          }`}
        >
          <div className={`flex items-center ${isSidebarCollapsed ? 'justify-center' : 'justify-between'}`}>
            <div className="flex items-center gap-2.5 overflow-hidden">
              <div className="relative shrink-0">
                <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-[#5B8A3C] text-xs font-bold text-white shadow-sm">
                  XW
                </div>
                <div className="absolute -bottom-0.5 -right-0.5 h-2.5 w-2.5 rounded-full border-2 border-white dark:border-[#222B25] bg-[#34C759]" />
              </div>
              {!isSidebarCollapsed && (
                <div className="overflow-hidden text-left">
                  <p className="truncate text-xs font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    Xain Wolf
                  </p>
                  <p className="truncate text-[10.5px] text-[#5F7362] dark:text-[#9BAE9A]">
                    superadmin@syncra.edu
                  </p>
                </div>
              )}
            </div>

            {!isSidebarCollapsed && (
              <button
                onClick={async () => {
                  await fetch('/api/auth/admin-logout', { method: 'POST' });
                  window.location.href = '/login';
                }}
                className="rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] p-1.5 text-[#5F7362] dark:text-[#9BAE9A] transition-colors hover:border-[#FF453A] hover:text-[#FF453A]"
                title="Sign out of Admin Session"
              >
                <LogOut className="h-3.5 w-3.5" />
              </button>
            )}
          </div>

          {!isSidebarCollapsed && (
            <div className="mt-2.5 flex items-center justify-between border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-2 text-[10px]">
              <span className="flex items-center gap-1 font-semibold text-[#5B8A3C] dark:text-[#8EB665]">
                <ShieldCheck className="h-3 w-3" />
                <span>Super Administrator</span>
              </span>
              <span className="text-[#5F7362] dark:text-[#9BAE9A]">v1.3.0</span>
            </div>
          )}
        </div>
      </div>
    </aside>
  );
}
