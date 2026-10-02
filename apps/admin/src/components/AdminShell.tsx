'use client';

import React from 'react';
import AdminSidebar from './AdminSidebar';
import AdminHeader from './AdminHeader';
import { useAppShell } from './ThemeProvider';

interface AdminShellProps {
  title?: string;
  subtitle?: string;
  children: React.ReactNode;
  onRefresh?: () => void;
  isRefreshing?: boolean;
}

export default function AdminShell({
  title = 'Syncra Admin Portal',
  subtitle = 'Operational Governance & Student Scholar CRM',
  children,
  onRefresh,
  isRefreshing,
}: AdminShellProps) {
  const { isSidebarCollapsed } = useAppShell();

  return (
    <div className="min-h-screen bg-[var(--bg-base)] text-[var(--text-primary)] transition-colors duration-200">
      {/* Fixed Collapsible Sidebar */}
      <AdminSidebar />

      {/* Main Content Area with synchronized margin shift */}
      <div
        className={`flex-1 transition-all duration-300 ease-in-out ${
          isSidebarCollapsed ? 'pl-20' : 'pl-64'
        }`}
      >
        <AdminHeader
          title={title}
          subtitle={subtitle}
          onRefresh={onRefresh}
          isRefreshing={isRefreshing}
        />
        <main className="p-8 max-w-7xl mx-auto">{children}</main>
      </div>
    </div>
  );
}
