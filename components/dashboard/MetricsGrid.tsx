'use client';

import clsx from 'clsx';
import type { ComponentType } from 'react';
import { ArrowUpRight, Boxes, ClipboardCheck, ShieldCheck, Wrench } from 'lucide-react';
import type { DashboardSnapshot } from '@/lib/dashboard-data';

export type MetricsGridProps = {
  metrics: DashboardSnapshot['metrics'];
  isLoading?: boolean;
};

type MetricConfig = {
  key: keyof DashboardSnapshot['metrics'];
  label: string;
  description: string;
  accent: string;
  icon: ComponentType<{ className?: string }>;
};

const METRIC_CONFIG: MetricConfig[] = [
  {
    key: 'totalItems',
    label: 'Total Items',
    description: 'Managed assets',
    accent: 'from-brand-navy to-brand-teal',
    icon: Boxes
  },
  {
    key: 'availableItems',
    label: 'Available',
    description: 'Ready to deploy',
    accent: 'from-brand-green to-emerald-400',
    icon: ShieldCheck
  },
  {
    key: 'borrowedItems',
    label: 'Borrowed',
    description: 'Out in the field',
    accent: 'from-brand-amber to-orange-400',
    icon: ClipboardCheck
  },
  {
    key: 'maintenanceItems',
    label: 'In Maintenance',
    description: 'Under inspection',
    accent: 'from-brand-red to-rose-500',
    icon: Wrench
  }
];

export const MetricsGrid = ({ metrics, isLoading }: MetricsGridProps) => (
  <section aria-live="polite">
    <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
      {METRIC_CONFIG.map((metric) => {
        const Icon = metric.icon;
        const value = metrics?.[metric.key] ?? 0;
        return (
          <article
            key={metric.key}
            className="relative overflow-hidden rounded-3xl border border-white/60 bg-white/90 p-5 shadow-card"
          >
            <div
              className={clsx('pointer-events-none absolute inset-0 opacity-70 blur-3xl', `bg-gradient-to-br ${metric.accent}`)}
              aria-hidden
            />
            <div className="relative">
              <div className="flex items-center justify-between">
                <p className="text-sm font-semibold uppercase tracking-widest text-slate-500">
                  {metric.label}
                </p>
                <span className="rounded-full bg-white/70 p-2 text-brand-navy shadow-inner">
                  <Icon className="h-4 w-4" aria-hidden />
                </span>
              </div>
              <div className="mt-3 flex items-end gap-2">
                <p className="text-4xl font-black text-slate-900">
                  {isLoading ? <span className="animate-pulse text-slate-300">•••</span> : value.toLocaleString()}
                </p>
                <span className="flex items-center gap-1 rounded-full bg-slate-900/90 px-2 py-0.5 text-xs font-semibold uppercase tracking-wide text-white">
                  <ArrowUpRight className="h-3 w-3" />
                  Live
                </span>
              </div>
              <p className="mt-1 text-sm text-slate-600">{metric.description}</p>
            </div>
          </article>
        );
      })}
    </div>
  </section>
);

export default MetricsGrid;
