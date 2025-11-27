'use client';

import { useEffect, useRef, useState } from 'react';
import { ChevronDown, LogOut, Settings, UserRound } from 'lucide-react';
import clsx from 'clsx';

export type ProfileMenuProps = {
  user: {
    name: string;
    email: string;
    role: string;
  };
  onLogout: () => Promise<void> | void;
  onViewProfile?: () => void;
  onOpenSettings?: () => void;
};

const initials = (value: string) =>
  value
    .split(' ')
    .map((segment) => segment.charAt(0).toUpperCase())
    .slice(0, 2)
    .join('');

export const ProfileMenu = ({ user, onLogout, onViewProfile, onOpenSettings }: ProfileMenuProps) => {
  const [open, setOpen] = useState(false);
  const menuRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    const handler = (event: MouseEvent) => {
      if (!menuRef.current) return;
      if (menuRef.current.contains(event.target as Node)) return;
      setOpen(false);
    };

    window.addEventListener('click', handler);
    return () => window.removeEventListener('click', handler);
  }, []);

  return (
    <div className="relative" ref={menuRef}>
      <button
        type="button"
        onClick={() => setOpen((prev) => !prev)}
        className="group flex items-center gap-3 rounded-full border border-slate-200 bg-white/70 px-3 py-2 text-left shadow-sm transition hover:border-brand-teal focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand-teal"
        aria-haspopup="menu"
        aria-expanded={open}
      >
        <div className="flex h-10 w-10 items-center justify-center rounded-full bg-brand-navy/90 text-sm font-bold uppercase text-white shadow-inner">
          {initials(user.name)}
        </div>
        <div className="text-left">
          <p className="text-sm font-semibold text-slate-900">{user.name}</p>
          <p className="text-xs text-slate-500">{user.role}</p>
        </div>
        <ChevronDown className={clsx('h-4 w-4 transition', open && 'rotate-180')} />
      </button>

      <div
        className={clsx(
          'absolute right-0 mt-3 w-56 origin-top-right rounded-2xl border border-slate-100 bg-white/95 p-3 text-sm shadow-xl ring-1 ring-black/5 transition focus:outline-none',
          open ? 'scale-100 opacity-100' : 'pointer-events-none scale-90 opacity-0'
        )}
        role="menu"
      >
        <div className="mb-3 rounded-xl bg-slate-50/80 p-3 text-xs text-slate-500">
          <p className="font-semibold text-slate-900">{user.email}</p>
          <p>Secure session active</p>
        </div>
        <button
          type="button"
          className="flex w-full items-center gap-2 rounded-xl px-3 py-2 text-left text-slate-700 transition hover:bg-brand-teal/10"
          role="menuitem"
          onClick={() => {
            setOpen(false);
            onViewProfile?.();
          }}
        >
          <UserRound className="h-4 w-4" />
          View profile
        </button>
        <button
          type="button"
          className="mt-1 flex w-full items-center gap-2 rounded-xl px-3 py-2 text-left text-slate-700 transition hover:bg-brand-teal/10"
          role="menuitem"
          onClick={() => {
            setOpen(false);
            onOpenSettings?.();
          }}
        >
          <Settings className="h-4 w-4" />
          Settings
        </button>
        <button
          type="button"
          onClick={() => {
            setOpen(false);
            onLogout();
          }}
          className="mt-2 flex w-full items-center gap-2 rounded-xl px-3 py-2 text-left font-semibold text-brand-red transition hover:bg-brand-red/10"
          role="menuitem"
        >
          <LogOut className="h-4 w-4" />
          Logout
        </button>
      </div>
    </div>
  );
};

export default ProfileMenu;
