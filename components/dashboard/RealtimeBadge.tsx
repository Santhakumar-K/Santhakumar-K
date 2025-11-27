'use client';

import clsx from 'clsx';
import { Activity, WifiOff } from 'lucide-react';

export type RealtimeBadgeProps = {
  connected: boolean;
  message?: string | null;
};

export const RealtimeBadge = ({ connected, message }: RealtimeBadgeProps) => {
  const Icon = connected ? Activity : WifiOff;
  return (
    <div
      className={clsx(
        'inline-flex items-center gap-2 rounded-full px-3 py-1 text-xs font-semibold shadow-sm ring-1 ring-inset',
        connected
          ? 'bg-brand-green/10 text-brand-green ring-brand-green/30'
          : 'bg-brand-amber/10 text-brand-amber ring-brand-amber/30'
      )}
      role="status"
      aria-live="polite"
    >
      <Icon className="h-3.5 w-3.5" />
      {connected ? 'Live' : 'Offline'}
      {message && <span className="hidden sm:inline text-[11px] font-medium text-slate-500">· {message}</span>}
    </div>
  );
};

export default RealtimeBadge;
