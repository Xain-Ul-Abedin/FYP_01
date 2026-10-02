'use client';

import React from 'react';
import { Search, RefreshCw, Bell, Sparkles, Sun, Moon, Info } from 'lucide-react';
import { useTheme } from './ThemeProvider';

interface AdminHeaderProps {
  title: string;
  subtitle: string;
  onRefresh?: () => void;
  isRefreshing?: boolean;
}

export default function AdminHeader({
  title,
  subtitle,
  onRefresh,
  isRefreshing = false,
}: AdminHeaderProps) {
  const { theme, toggleTheme } = useTheme();

  return (
    <header className="sticky top-0 z-30 flex h-20 items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] bg-white/90 dark:bg-[#131715]/90 px-8 backdrop-blur-xl transition-colors">
      {/* Title & Context */}
      <div>
        <h1 className="text-xl font-bold tracking-tight text-[#151C16] dark:text-[#F0F4E8]">
          {title}
        </h1>
        <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">{subtitle}</p>
      </div>

      {/* Header Actions */}
      <div className="flex items-center gap-3.5">
        {/* Search Input */}
        <div className="relative hidden md:block">
          <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
          <input
            type="text"
            placeholder="Search students, roll no, campus..."
            className="h-10 w-64 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#1B231D] pl-10 pr-4 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/60 dark:placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#5B8A3C] focus:ring-1 focus:ring-[#5B8A3C]"
          />
        </div>

        {/* Sync Data Action */}
        {onRefresh && (
          <button
            onClick={onRefresh}
            disabled={isRefreshing}
            className="flex h-10 items-center gap-2 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] px-3.5 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A] transition-all hover:border-[#5B8A3C] hover:text-[#151C16] dark:hover:text-[#F0F4E8] disabled:opacity-50 shadow-sm"
          >
            <RefreshCw className={`h-3.5 w-3.5 ${isRefreshing ? 'animate-spin text-[#5B8A3C]' : ''}`} />
            <span className="hidden sm:inline">Sync Data</span>
          </button>
        )}

        {/* Global Sparks Badge */}
        <div className="hidden lg:flex items-center gap-2 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 py-2 text-xs font-bold text-[#FF9500] shadow-sm">
          <Sparkles className="h-4 w-4" />
          <span>2,450 Sparks in Circulation</span>
        </div>

        {/* Dark / Light Theme Toggle Button */}
        <button
          onClick={toggleTheme}
          className="flex h-10 w-10 items-center justify-center rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] text-[#151C16] dark:text-[#F0F4E8] transition-all hover:border-[#5B8A3C] shadow-sm"
          title={`Switch to ${theme === 'light' ? 'Dark' : 'Light'} Mode`}
        >
          {theme === 'light' ? (
            <Moon className="h-4 w-4 text-[#5F7362]" />
          ) : (
            <Sun className="h-4 w-4 text-[#FF9500]" />
          )}
        </button>

        {/* Notification Alert Bell */}
        <button
          className="relative flex h-10 w-10 items-center justify-center rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] text-[#5F7362] dark:text-[#9BAE9A] transition-all hover:text-[#151C16] dark:hover:text-[#F0F4E8] shadow-sm"
          title="Notification Center"
        >
          <Bell className="h-4 w-4" />
          <span className="absolute right-2.5 top-2.5 h-2 w-2 rounded-full bg-[#5B8A3C]" />
        </button>
      </div>
    </header>
  );
}
