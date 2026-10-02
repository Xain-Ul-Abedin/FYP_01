import React from 'react';
import Link from 'next/link';
import { LucideIcon, Info, ArrowUpRight } from 'lucide-react';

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
  href?: string;
  sparkline?: number[];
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
  href,
  sparkline,
}: MetricCardProps) {
  const displayBadge = badge || change;
  const displayBadgeType = badgeType || changeType;

  const cardContent = (
    <div
      className={`group relative overflow-hidden rounded-2xl bg-white dark:bg-[#1B231D] p-5 transition-all shadow-sm ${
        href ? 'cursor-pointer hover:border-[#5B8A3C] dark:hover:border-[#8EB665] hover:shadow-md' : ''
      } ${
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
              <span
                title={tooltip}
                className="cursor-help text-[#5F7362] dark:text-[#9BAE9A] hover:text-[#151C16] dark:hover:text-[#F0F4E8]"
              >
                <Info className="h-3 w-3" />
              </span>
            )}
          </div>
          <p className="mt-2 text-3xl font-extrabold tracking-tight text-[#151C16] dark:text-[#F0F4E8]">
            {value}
          </p>
        </div>

        <div className="flex items-center gap-2">
          {href && (
            <div className="flex h-7 w-7 items-center justify-center rounded-lg bg-[#F6F8F5] dark:bg-[#222B25] text-[#5F7362] dark:text-[#9BAE9A] group-hover:text-[#5B8A3C] transition-colors">
              <ArrowUpRight className="h-4 w-4" />
            </div>
          )}
          <div
            className="flex h-11 w-11 items-center justify-center rounded-2xl bg-[#F6F8F5] dark:bg-[#222B25] border border-[#E2E8DF] dark:border-[#2E3B32]"
            style={{ color: iconColor }}
          >
            <Icon className="h-5 w-5" />
          </div>
        </div>
      </div>

      {/* Graphical Mini Sparkline */}
      {sparkline && sparkline.length > 1 && (
        <div className="mt-3 flex h-7 items-end gap-1 px-0.5">
          {sparkline.map((val, idx) => {
            const max = Math.max(...sparkline);
            const heightPct = Math.max(20, Math.round((val / max) * 100));
            return (
              <div
                key={idx}
                className="flex-1 rounded-xs bg-[#E8F2D8] dark:bg-[#222B25] overflow-hidden flex items-end h-full"
              >
                <div
                  className="w-full rounded-t-xs bg-[#5B8A3C] transition-all"
                  style={{ height: `${heightPct}%` }}
                />
              </div>
            );
          })}
        </div>
      )}

      {(displayBadge || subtitle) && (
        <div className="mt-3.5 flex items-center justify-between border-t border-[#E2E8DF]/80 dark:border-[#2E3B32]/60 pt-2.5 text-xs">
          <div className="flex items-center gap-2">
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
          {href && (
            <span className="text-[10.5px] font-bold text-[#5B8A3C] dark:text-[#8EB665] opacity-0 group-hover:opacity-100 transition-opacity">
              View Details →
            </span>
          )}
        </div>
      )}
    </div>
  );

  if (href) {
    return <Link href={href}>{cardContent}</Link>;
  }

  return cardContent;
}
