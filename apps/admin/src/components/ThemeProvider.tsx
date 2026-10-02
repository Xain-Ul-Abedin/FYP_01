'use client';

import React, { createContext, useContext, useEffect, useState } from 'react';

type Theme = 'light' | 'dark';

interface AppShellContextType {
  theme: Theme;
  toggleTheme: () => void;
  setTheme: (theme: Theme) => void;
  isSidebarCollapsed: boolean;
  toggleSidebar: () => void;
  setSidebarCollapsed: (collapsed: boolean) => void;
}

const AppShellContext = createContext<AppShellContextType>({
  theme: 'light',
  toggleTheme: () => {},
  setTheme: () => {},
  isSidebarCollapsed: false,
  toggleSidebar: () => {},
  setSidebarCollapsed: () => {},
});

export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const [theme, setThemeState] = useState<Theme>('light');
  const [isSidebarCollapsed, setIsSidebarCollapsedState] = useState<boolean>(false);
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
    // 1. Theme Persistence
    const savedTheme = localStorage.getItem('syncra_admin_theme') as Theme | null;
    if (savedTheme === 'dark' || savedTheme === 'light') {
      setThemeState(savedTheme);
      if (savedTheme === 'dark') {
        document.documentElement.classList.add('dark');
      } else {
        document.documentElement.classList.remove('dark');
      }
    } else {
      setThemeState('light');
      document.documentElement.classList.remove('dark');
    }

    // 2. Sidebar Collapse Persistence
    const savedSidebar = localStorage.getItem('syncra_admin_sidebar_collapsed');
    if (savedSidebar === 'true') {
      setIsSidebarCollapsedState(true);
    } else {
      setIsSidebarCollapsedState(false);
    }
  }, []);

  const setTheme = (newTheme: Theme) => {
    setThemeState(newTheme);
    localStorage.setItem('syncra_admin_theme', newTheme);
    if (newTheme === 'dark') {
      document.documentElement.classList.add('dark');
    } else {
      document.documentElement.classList.remove('dark');
    }
  };

  const toggleTheme = () => {
    const nextTheme = theme === 'light' ? 'dark' : 'light';
    setTheme(nextTheme);
  };

  const setSidebarCollapsed = (collapsed: boolean) => {
    setIsSidebarCollapsedState(collapsed);
    localStorage.setItem('syncra_admin_sidebar_collapsed', collapsed ? 'true' : 'false');
  };

  const toggleSidebar = () => {
    const next = !isSidebarCollapsed;
    setSidebarCollapsed(next);
  };

  return (
    <AppShellContext.Provider
      value={{
        theme,
        toggleTheme,
        setTheme,
        isSidebarCollapsed,
        toggleSidebar,
        setSidebarCollapsed,
      }}
    >
      <div className={theme === 'dark' ? 'dark' : ''} data-theme={theme}>
        {children}
      </div>
    </AppShellContext.Provider>
  );
}

export function useTheme() {
  const ctx = useContext(AppShellContext);
  return { theme: ctx.theme, toggleTheme: ctx.toggleTheme, setTheme: ctx.setTheme };
}

export function useAppShell() {
  return useContext(AppShellContext);
}
