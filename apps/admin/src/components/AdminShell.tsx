'use client';

import React from 'react';
import AdminSidebar from './AdminSidebar';
import AdminHeader from './AdminHeader';

interface AdminShellProps {
  title?: string;
  subtitle?: string;
  children: React.ReactNode;
  onRefresh?: () => void;
  isRefreshing?: boolean;
}

export default function AdminShell({
  title = 'Syncra Admin Portal',
  subtitle = 'Enterprise Scholar CRM & Academic Infrastructure',
  children,
  onRefresh,
  isRefreshing,
}: AdminShellProps) {
  return (
    <div className="flex min-h-screen bg-[#131715] text-[#F0F4E8]">
      {/* Fixed Sidebar */}
      <AdminSidebar />

      {/* Main Content Area */}
      <div className="flex-1 pl-64">
        <AdminHeader
          title={title}
          subtitle={subtitle}
          onRefresh={onRefresh}
          isRefreshing={isRefreshing}
        />
        <main className="p-8">{children}</main>
      </div>
    </div>
  );
}
