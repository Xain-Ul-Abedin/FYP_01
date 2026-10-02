'use client';

import React from 'react';

interface SyncraLogoProps {
  size?: number;
  showText?: boolean;
  subtitle?: string;
  className?: string;
}

export default function SyncraLogo({
  size = 36,
  showText = true,
  subtitle = 'Academic Command Hub',
  className = '',
}: SyncraLogoProps) {
  return (
    <div className={`flex items-center gap-3 select-none ${className}`}>
      {/* Precision Vector Geometric 'S' Emblem */}
      <div
        className="relative flex items-center justify-center rounded-2xl bg-gradient-to-br from-[#5B8A3C] to-[#8EB665] shadow-sm overflow-hidden shrink-0"
        style={{ width: size, height: size }}
      >
        <svg
          viewBox="0 0 100 100"
          className="w-[70%] h-[70%] drop-shadow-xs"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          {/* Upper organic loop */}
          <path
            d="M 75 25 C 75 14, 58 12, 42 16 C 26 20, 20 32, 25 44 C 30 56, 50 58, 62 64 C 74 70, 78 80, 72 88 C 66 96, 44 96, 28 88"
            stroke="#FFFFFF"
            strokeWidth="14"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
          {/* Inner botanical node */}
          <circle cx="50" cy="50" r="4.5" fill="#E8F2D8" />
        </svg>
      </div>

      {showText && (
        <div className="flex flex-col overflow-hidden text-left">
          <span className="font-extrabold tracking-tight text-base leading-tight text-[#151C16] dark:text-[#F0F4E8]">
            Syncra<span className="text-[#5B8A3C] dark:text-[#8EB665] font-bold">.Admin</span>
          </span>
          {subtitle && (
            <span className="text-[10.5px] font-semibold text-[#5F7362] dark:text-[#9BAE9A] leading-tight">
              {subtitle}
            </span>
          )}
        </div>
      )}
    </div>
  );
}
