'use client';

import React from 'react';
import { Search, RefreshCw, Bell, Sparkles } from 'lucide-react';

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
  return (
    <header className="sticky top-0 z-30 flex h-20 items-center justify-between border-b border-[#2E3B32] bg-[#131715]/90 px-8 backdrop-blur-xl">
      {/* Title / Breadcrumbs */}
      <div>
        <h1 className="font-bubble text-2xl font-bold tracking-tight text-[#F0F4E8]">
          {title}
        </h1>
        <p className="text-xs text-[#9BAE9A]">{subtitle}</p>
      </div>

      {/* Header Actions */}
      <div className="flex items-center gap-4">
        {/* Search Bar */}
        <div className="relative hidden md:block">
          <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
          <input
            type="text"
            placeholder="Search students, roll no, campus..."
            className="h-10 w-72 rounded-xl border border-[#2E3B32] bg-[#1B231D] pl-10 pr-4 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#8EB665] focus:ring-1 focus:ring-[#8EB665]"
          />
        </div>

        {/* Refresh Action Button */}
        {onRefresh && (
          <button
            onClick={onRefresh}
            disabled={isRefreshing}
            className="flex h-10 items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#1B231D] px-3.5 text-xs font-semibold text-[#9BAE9A] transition-all hover:border-[#8EB665] hover:text-[#F0F4E8] disabled:opacity-50"
          >
            <RefreshCw className={`h-3.5 w-3.5 ${isRefreshing ? 'animate-spin text-[#8EB665]' : ''}`} />
            <span className="hidden sm:inline">Sync Data</span>
          </button>
        )}

        {/* Global Sparks Indicator */}
        <div className="hidden lg:flex items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#222B25] px-3 py-2 text-xs font-bold text-[#FF9500]">
          <Sparkles className="h-4 w-4" />
          <span>184,500 Sparks in Ledger</span>
        </div>

        {/* Notification Bell */}
        <button className="relative flex h-10 w-10 items-center justify-center rounded-xl border border-[#2E3B32] bg-[#1B231D] text-[#9BAE9A] transition-all hover:text-[#F0F4E8]">
          <Bell className="h-4 w-4" />
          <span className="absolute right-2.5 top-2.5 h-2 w-2 rounded-full bg-[#8EB665]" />
        </button>
      </div>
    </header>
  );
}
