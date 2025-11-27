'use client';

import Link from 'next/link';
import { useMemo } from 'react';
import clsx from 'clsx';
import type { LucideIcon } from 'lucide-react';
import { X } from 'lucide-react';

export type AdminNavItem = {
  label: string;
  href: string;
  icon: LucideIcon;
  badge?: string;
  disabled?: boolean;
};

export type AdminNavProps = {
  items: AdminNavItem[];
  currentPath?: string;
  isMobileOpen: boolean;
  onMobileClose: () => void;
};

const renderNavItems = (
  items: AdminNavItem[],
  currentPath?: string,
  onNavigate?: () => void
) => (
  <div className="mt-4 flex flex-col gap-1 px-4">
    {items.map((item) => {
      const Icon = item.icon;
      const isActive = currentPath === item.href;

      const linkClasses = clsx(
        'group flex items-center justify-between rounded-xl px-3 py-2 text-sm font-medium transition focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand-teal',
        item.disabled && 'pointer-events-none opacity-50',
        isActive
          ? 'bg-brand-navy text-white shadow-card'
          : 'text-slate-600 hover:bg-slate-100/80'
      );

      return (
        <Link
          key={item.label}
          href={item.disabled ? '#' : item.href}
          className={linkClasses}
          aria-disabled={item.disabled}
          onClick={() => {
            if (item.disabled) return;
            onNavigate?.();
          }}
        >
          <span className="flex items-center gap-2">
            <Icon className={clsx('h-4 w-4', isActive ? 'text-white' : 'text-brand-navy')} aria-hidden />
            {item.label}
          </span>
          {item.badge && (
            <span className="rounded-full bg-brand-amber/15 px-2 py-0.5 text-xs font-semibold text-brand-amber">
              {item.badge}
            </span>
          )}
        </Link>
      );
    })}
  </div>
);

export const AdminNav = ({ items, currentPath, isMobileOpen, onMobileClose }: AdminNavProps) => {
  const desktopNav = useMemo(
    () => (
      <aside className="hidden w-72 flex-shrink-0 flex-col border-r border-slate-200/80 bg-white/95 pt-8 lg:flex">
        <div className="px-6">
          <p className="text-xs font-semibold uppercase tracking-[0.2em] text-brand-teal">Control</p>
          <p className="mt-1 text-2xl font-bold text-brand-navy">Admin HQ</p>
          <p className="mt-1 text-sm text-slate-500">Realtime inventory intelligence</p>
        </div>
        {renderNavItems(items, currentPath)}
        <div className="mt-auto px-6 pb-8 pt-6 text-xs text-slate-500">
          <p>Realtime data securely powered by Supabase.</p>
        </div>
      </aside>
    ),
    [currentPath, items]
  );

  return (
    <>
      {isMobileOpen && (
        <div
          className="fixed inset-0 z-30 bg-slate-900/60 backdrop-blur-sm lg:hidden"
          role="presentation"
          onClick={onMobileClose}
        />
      )}

      <div
        className={clsx(
          'fixed inset-y-0 left-0 z-40 w-72 border-r border-slate-200 bg-white pb-10 shadow-xl transition-transform lg:hidden',
          isMobileOpen ? 'translate-x-0' : '-translate-x-full'
        )}
      >
        <div className="flex items-center justify-between border-b border-slate-100 px-5 py-4">
          <div>
            <p className="text-sm font-semibold text-brand-teal">Admin HQ</p>
            <p className="text-xs text-slate-500">Navigation</p>
          </div>
          <button
            type="button"
            className="rounded-full border border-slate-200 p-1 text-slate-500 hover:text-brand-navy"
            onClick={onMobileClose}
            aria-label="Close navigation"
          >
            <X className="h-5 w-5" />
          </button>
        </div>
        {renderNavItems(items, currentPath, onMobileClose)}
      </div>

      {desktopNav}
    </>
  );
};

export default AdminNav;
