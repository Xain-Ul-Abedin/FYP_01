import React from 'react';
import { LucideIcon, Info } from 'lucide-react';

interface MetricCardProps {
  title: string;
  value: string | number;
  change?: string;
  changeType?: 'positive' | 'negative' | 'neutral';
  badge?: string;
  badgeType?: 'positive' | 'negative' | 'neutral';
  subtitle?: string;
  tooltip?: string;
  isImportant?: boolean;
  icon: LucideIcon;
  iconColor?: string;
}

export default function MetricCard({
  title,
  value,
  change,
  changeType = 'positive',
  badge,
  badgeType,
  subtitle,
  tooltip,
  isImportant = false,
  icon: Icon,
  iconColor = '#5B8A3C',
}: MetricCardProps) {
  const displayBadge = badge || change;
  const displayBadgeType = badgeType || changeType;

  return (
    <div
      className={`relative overflow-hidden rounded-2xl bg-white dark:bg-[#1B231D] p-5 transition-all shadow-sm ${
        isImportant
          ? 'border-2 border-[#5B8A3C] dark:border-[#8EB665]'
          : 'border border-[#E2E8DF] dark:border-[#2E3B32]'
      }`}
    >
      <div className="flex items-start justify-between">
        <div>
          <div className="flex items-center gap-1.5">
            <p className="text-[11px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
              {title}
            </p>
            {tooltip && (
              <span title={tooltip} className="cursor-help text-[#5F7362] dark:text-[#9BAE9A] hover:text-[#151C16] dark:hover:text-[#F0F4E8]">
                <Info className="h-3 w-3" />
              </span>
            )}
          </div>
          <p className="mt-2 text-3xl font-extrabold tracking-tight text-[#151C16] dark:text-[#F0F4E8]">
            {value}
          </p>
        </div>
        <div
          className="flex h-11 w-11 items-center justify-center rounded-2xl bg-[#F6F8F5] dark:bg-[#222B25] border border-[#E2E8DF] dark:border-[#2E3B32]"
          style={{ color: iconColor }}
        >
          <Icon className="h-5 w-5" />
        </div>
      </div>

      {(displayBadge || subtitle) && (
        <div className="mt-3.5 flex items-center gap-2 border-t border-[#E2E8DF]/80 dark:border-[#2E3B32]/60 pt-2.5 text-xs">
          {displayBadge && (
            <span
              className={`font-bold ${
                displayBadgeType === 'positive'
                  ? 'text-[#34C759]'
                  : displayBadgeType === 'negative'
                  ? 'text-[#FF453A]'
                  : 'text-[#5F7362] dark:text-[#9BAE9A]'
              }`}
            >
              {displayBadge}
            </span>
          )}
          {subtitle && (
            <span className="text-[#5F7362] dark:text-[#9BAE9A]">
              {subtitle}
            </span>
          )}
        </div>
      )}
    </div>
  );
}
