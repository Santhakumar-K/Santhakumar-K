'use client';

import clsx from 'clsx';
import { AlertTriangle, CheckCircle2, Info, Loader2, XCircle } from 'lucide-react';
import type { RecentAction } from '@/lib/dashboard-data';

export type RecentActionsProps = {
  actions: RecentAction[];
  isLoading?: boolean;
};

const STATUS_META: Record<RecentAction['status'], { label: string; color: string; text: string; Icon: React.ComponentType<{ className?: string }> }> = {
  success: { label: 'Success', color: 'bg-brand-green/10', text: 'text-brand-green', Icon: CheckCircle2 },
  warning: { label: 'Attention', color: 'bg-brand-amber/10', text: 'text-brand-amber', Icon: AlertTriangle },
  error: { label: 'Issue', color: 'bg-brand-red/10', text: 'text-brand-red', Icon: XCircle },
  info: { label: 'Info', color: 'bg-brand-teal/10', text: 'text-brand-teal', Icon: Info }
};

export const RecentActions = ({ actions, isLoading }: RecentActionsProps) => (
  <section className="rounded-3xl border border-white/70 bg-white/95 p-5 shadow-card">
    <header className="flex flex-wrap items-center gap-3">
      <div>
        <p className="text-xs font-semibold uppercase tracking-[0.3em] text-brand-teal">Audit Trail</p>
        <h3 className="text-xl font-bold text-slate-900">Recent actions</h3>
      </div>
      <span className="rounded-full bg-slate-100 px-3 py-1 text-xs font-semibold text-slate-500">
        last 10 events
      </span>
    </header>
    <div className="mt-4 divide-y divide-slate-100">
      {isLoading && (
        <div className="flex items-center gap-2 py-6 text-slate-500">
          <Loader2 className="h-4 w-4 animate-spin" />
          syncing audit log…
        </div>
      )}

      {!isLoading && actions.length === 0 && (
        <p className="py-6 text-sm text-slate-500">No events have been recorded yet.</p>
      )}

      {!isLoading &&
        actions.map((action) => {
          const meta = STATUS_META[action.status];
          const Icon = meta.Icon;
          return (
            <article key={action.id} className="flex flex-col gap-1 py-4 sm:flex-row sm:items-center sm:justify-between">
              <div className="flex items-start gap-3">
                <div className={clsx('mt-1 rounded-2xl p-2', meta.color)} aria-hidden>
                  <Icon className={clsx('h-4 w-4', meta.text)} />
                </div>
                <div>
                  <p className="text-sm font-semibold text-slate-900">
                    {action.action}
                    <span className="text-slate-400"> · </span>
                    <span className="text-slate-600">{action.entity}</span>
                  </p>
                  <p className="text-xs text-slate-500">{action.details ?? 'No additional context'}</p>
                </div>
              </div>
              <div className="flex flex-wrap items-center gap-2 text-xs font-medium text-slate-500">
                <span className={clsx('rounded-full px-2 py-1', meta.color, meta.text)}>{meta.label}</span>
                <span aria-label="Performed by" className="rounded-full bg-slate-100 px-2 py-1">
                  {action.actor}
                </span>
                <time dateTime={action.timestamp} className="text-slate-400">
                  {new Date(action.timestamp).toLocaleString()}
                </time>
              </div>
            </article>
          );
        })}
    </div>
  </section>
);

export default RecentActions;
