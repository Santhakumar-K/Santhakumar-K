'use client';

import { BarChart3, ClipboardList, PlusCircle } from 'lucide-react';

export type QuickActionsProps = {
  onAddItem: () => void;
  onViewRequests: () => void;
  onViewReports: () => void;
};

export const QuickActions = ({ onAddItem, onViewRequests, onViewReports }: QuickActionsProps) => {
  const actions = [
    {
      label: 'Add Item',
      description: 'Register new asset into catalog',
      color: 'bg-brand-green/15 text-brand-green',
      onClick: onAddItem,
      Icon: PlusCircle
    },
    {
      label: 'View Requests',
      description: 'Borrow & approval queue',
      color: 'bg-brand-teal/15 text-brand-teal',
      onClick: onViewRequests,
      Icon: ClipboardList
    },
    {
      label: 'View Reports',
      description: 'Utilization analytics',
      color: 'bg-brand-navy/15 text-brand-navy',
      onClick: onViewReports,
      Icon: BarChart3
    }
  ];

  return (
    <section className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
      {actions.map(({ Icon, ...action }) => (
        <button
          key={action.label}
          type="button"
          onClick={action.onClick}
          className="flex items-center gap-3 rounded-2xl border border-slate-200 bg-white/90 px-4 py-3 text-left shadow-sm transition hover:-translate-y-0.5 hover:border-brand-teal/70 hover:shadow-card focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand-teal"
        >
          <span className={`rounded-2xl p-3 text-sm font-semibold ${action.color}`}>
            <Icon className="h-5 w-5" />
          </span>
          <span>
            <p className="text-sm font-semibold text-slate-900">{action.label}</p>
            <p className="text-xs text-slate-500">{action.description}</p>
          </span>
        </button>
      ))}
    </section>
  );
};

export default QuickActions;
