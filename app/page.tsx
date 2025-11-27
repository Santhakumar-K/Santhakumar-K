'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import { useRouter } from 'next/navigation';
import {
  BarChart3,
  Boxes,
  Building2,
  LayoutDashboard,
  Menu,
  Settings,
  Tags,
  Users2
} from 'lucide-react';
import { AdminNav, type AdminNavItem } from '@/components/navigation/AdminNav';
import ProfileMenu from '@/components/navigation/ProfileMenu';
import MetricsGrid from '@/components/dashboard/MetricsGrid';
import ChartsPanel from '@/components/dashboard/ChartsPanel';
import RecentActions from '@/components/dashboard/RecentActions';
import QuickActions from '@/components/dashboard/QuickActions';
import RealtimeBadge from '@/components/dashboard/RealtimeBadge';
import { getSupabaseBrowserClient } from '@/lib/supabaseClient';
import { createFallbackSnapshot, fetchDashboardSnapshot, type DashboardSnapshot } from '@/lib/dashboard-data';

const NAV_ITEMS: AdminNavItem[] = [
  { label: 'Dashboard', href: '/', icon: LayoutDashboard },
  { label: 'Inventory', href: '/inventory', icon: Boxes },
  { label: 'Categories', href: '/categories', icon: Tags },
  { label: 'Departments', href: '/departments', icon: Building2 },
  { label: 'Users', href: '/users', icon: Users2 },
  { label: 'Reports', href: '/reports', icon: BarChart3, badge: 'Soon', disabled: true },
  { label: 'Settings', href: '/settings', icon: Settings }
];

const DEFAULT_USER = {
  name: 'Camille Flores',
  email: 'camille@inventoryhq.io',
  role: 'Administrator'
};

export default function AdminDashboardPage() {
  const [navOpen, setNavOpen] = useState(false);
  const [snapshot, setSnapshot] = useState<DashboardSnapshot>(() => createFallbackSnapshot());
  const [isLoading, setIsLoading] = useState(true);
  const [isRealtimeConnected, setIsRealtimeConnected] = useState(false);
  const [statusMessage, setStatusMessage] = useState<string>('Initializing dashboard…');

  const supabase = useMemo(() => getSupabaseBrowserClient(), []);
  const router = useRouter();

  const refreshDashboard = useCallback(
    async (options?: { skipLoadingState?: boolean }) => {
      if (!options?.skipLoadingState) {
        setIsLoading(true);
      }

      try {
        const data = await fetchDashboardSnapshot(supabase);
        setSnapshot(data);
      } catch (error) {
        console.error(error);
      } finally {
        if (!options?.skipLoadingState) {
          setIsLoading(false);
        }
      }
    },
    [supabase]
  );

  useEffect(() => {
    refreshDashboard();
  }, [refreshDashboard]);

  useEffect(() => {
    if (!supabase) {
      setStatusMessage('Add NEXT_PUBLIC_SUPABASE_URL + NEXT_PUBLIC_SUPABASE_ANON_KEY to enable realtime.');
      setIsRealtimeConnected(false);
      return;
    }

    const tables: Array<'items' | 'borrow_requests' | 'damage_reports'> = [
      'items',
      'borrow_requests',
      'damage_reports'
    ];

    const channel = supabase.channel('admin-dashboard-feed');
    const handler = () => refreshDashboard({ skipLoadingState: true });

    tables.forEach((table) => {
      channel.on('postgres_changes', { event: '*', schema: 'public', table }, handler);
    });

    channel.subscribe((status) => {
      if (status === 'SUBSCRIBED') {
        setIsRealtimeConnected(true);
        setStatusMessage('Connected to Supabase realtime');
      }
    });

    return () => {
      supabase.removeChannel(channel);
    };
  }, [refreshDashboard, supabase]);

  useEffect(() => {
    if (snapshot.meta.source === 'sample') {
      setStatusMessage(snapshot.meta.note ?? 'Showing cached insights');
    } else {
      const formatted = new Date(snapshot.meta.lastGenerated).toLocaleTimeString([], {
        hour: 'numeric',
        minute: '2-digit'
      });
      setStatusMessage(`Updated ${formatted}`);
    }
  }, [snapshot]);

  const handleLogout = useCallback(async () => {
    if (!supabase) {
      setStatusMessage('Supabase auth unavailable in demo mode');
      return;
    }

    try {
      await supabase.auth.signOut();
      setStatusMessage('Signed out securely');
      setIsRealtimeConnected(false);
    } catch (error) {
      console.error(error);
      setStatusMessage('Unable to log out right now');
    }
  }, [supabase]);

  const handleAddItem = () => router.push('/inventory/new');
  const handleViewRequests = () => router.push('/requests');
  const handleViewReports = () => router.push('/reports');

  return (
    <div className="min-h-screen bg-brand-background/60">
      <div className="sticky top-0 z-30 flex items-center justify-between border-b border-slate-200/80 bg-white/90 px-4 py-3 shadow-sm backdrop-blur lg:hidden">
        <button
          type="button"
          className="rounded-full border border-slate-200 p-2 text-slate-600"
          onClick={() => setNavOpen(true)}
          aria-label="Open navigation"
        >
          <Menu className="h-5 w-5" />
        </button>
        <div className="text-center">
          <p className="text-sm font-semibold text-brand-navy">Admin HQ</p>
          <p className="text-[11px] font-semibold uppercase tracking-[0.4em] text-brand-teal">Control</p>
        </div>
        <div className="min-w-[120px] text-right">
          <div className="sm:hidden">
            <RealtimeBadge connected={isRealtimeConnected} message={statusMessage} />
          </div>
        </div>
      </div>

      <div className="flex">
        <AdminNav items={NAV_ITEMS} currentPath="/" isMobileOpen={navOpen} onMobileClose={() => setNavOpen(false)} />

        <main className="flex-1 px-4 py-6 md:px-8">
          <div className="flex flex-col gap-6 border-b border-slate-200/70 pb-6 lg:flex-row lg:items-center lg:justify-between">
            <div>
              <p className="text-xs font-semibold uppercase tracking-[0.4em] text-brand-teal">Dashboard</p>
              <h1 className="mt-1 text-3xl font-black text-slate-900">Welcome back, {DEFAULT_USER.name.split(' ')[0]}</h1>
              <p className="mt-2 text-sm text-slate-500">
                Monitor mission-critical inventory health, usage trends, and audit history in real time.
              </p>
              <div className="mt-3 hidden sm:inline-flex">
                <RealtimeBadge connected={isRealtimeConnected} message={statusMessage} />
              </div>
            </div>
            <ProfileMenu
              user={DEFAULT_USER}
              onLogout={handleLogout}
              onViewProfile={() => router.push('/profile')}
              onOpenSettings={() => router.push('/settings')}
            />
          </div>

          <div className="mt-6 space-y-6">
            <QuickActions
              onAddItem={handleAddItem}
              onViewRequests={handleViewRequests}
              onViewReports={handleViewReports}
            />
            <MetricsGrid metrics={snapshot.metrics} isLoading={isLoading} />
            <ChartsPanel charts={snapshot.charts} />
            <RecentActions actions={snapshot.recentActions} isLoading={isLoading} />
          </div>
        </main>
      </div>
    </div>
  );
}
