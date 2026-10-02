import React from 'react';
import { LucideIcon } from 'lucide-react';

interface MetricCardProps {
  title: string;
  value: string | number;
  change?: string;
  changeType?: 'positive' | 'negative' | 'neutral';
  badge?: string;
  badgeType?: 'positive' | 'negative' | 'neutral';
  subtitle?: string;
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
  icon: Icon,
  iconColor = '#8EB665',
}: MetricCardProps) {
  const displayBadge = badge || change;
  const displayBadgeType = badgeType || changeType;

  return (
    <div className="relative overflow-hidden rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-5 shadow-sm transition-all hover:border-[#8EB665]/40 hover:shadow-md">
      <div className="flex items-start justify-between">
        <div>
          <p className="text-[11px] font-bold uppercase tracking-wider text-[#9BAE9A]">
            {title}
          </p>
          <p className="mt-2 font-bubble text-3xl font-bold tracking-tight text-[#F0F4E8]">
            {value}
          </p>
        </div>
        <div
          className="flex h-11 w-11 items-center justify-center rounded-2xl bg-[#222B25] border border-[#2E3B32]"
          style={{ color: iconColor }}
        >
          <Icon className="h-5 w-5" />
        </div>
      </div>

      {(displayBadge || subtitle) && (
        <div className="mt-3 flex items-center gap-2 border-t border-[#2E3B32]/60 pt-2.5 text-xs">
          {displayBadge && (
            <span
              className={`font-bold ${
                displayBadgeType === 'positive'
                  ? 'text-[#34C759]'
                  : displayBadgeType === 'negative'
                  ? 'text-[#FF453A]'
                  : 'text-[#9BAE9A]'
              }`}
            >
              {displayBadge}
            </span>
          )}
          {subtitle && <span className="text-[#9BAE9A]">{subtitle}</span>}
        </div>
      )}
    </div>
  );
}
