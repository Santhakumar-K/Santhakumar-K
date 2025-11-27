import type { SupabaseClient } from '@supabase/supabase-js';

export type MetricSummary = {
  totalItems: number;
  availableItems: number;
  borrowedItems: number;
  maintenanceItems: number;
};

export type ChartDatum = {
  name: string;
  value: number;
};

export type TrendDatum = {
  label: string;
  value: number;
};

export type RecentAction = {
  id: string;
  action: string;
  entity: string;
  actor: string;
  status: 'success' | 'warning' | 'error' | 'info';
  timestamp: string;
  details?: string | null;
};

export type DashboardSnapshot = {
  metrics: MetricSummary;
  charts: {
    categories: ChartDatum[];
    departments: ChartDatum[];
    trends: TrendDatum[];
  };
  recentActions: RecentAction[];
  meta: {
    lastGenerated: string;
    source: 'sample' | 'supabase';
    note?: string;
  };
};

type ItemRow = {
  id: string | number;
  status?: string | null;
  category_id?: string | number | null;
  department_id?: string | number | null;
  created_at?: string | null;
  updated_at?: string | null;
};

type LookupRow = {
  id: string | number;
  name?: string | null;
};

type AuditLogRow = {
  id: string | number;
  action?: string | null;
  entity?: string | null;
  performed_by?: string | null;
  status?: string | null;
  created_at?: string | null;
  details?: string | null;
};

const SAMPLE_SNAPSHOT: DashboardSnapshot = {
  metrics: {
    totalItems: 864,
    availableItems: 542,
    borrowedItems: 212,
    maintenanceItems: 110
  },
  charts: {
    categories: [
      { name: 'Laptops', value: 220 },
      { name: 'Audio', value: 140 },
      { name: 'Video', value: 180 },
      { name: 'Furniture', value: 96 },
      { name: 'Misc', value: 228 }
    ],
    departments: [
      { name: 'Engineering', value: 240 },
      { name: 'Design', value: 190 },
      { name: 'Field Ops', value: 140 },
      { name: 'Marketing', value: 160 },
      { name: 'Facilities', value: 134 }
    ],
    trends: [
      { label: 'Apr', value: 110 },
      { label: 'May', value: 132 },
      { label: 'Jun', value: 101 },
      { label: 'Jul', value: 156 },
      { label: 'Aug', value: 142 },
      { label: 'Sep', value: 223 }
    ]
  },
  recentActions: [
    {
      id: 'sample-1',
      action: 'Checked In',
      entity: 'Canon EOS R5',
      actor: 'Lena Howard',
      status: 'success',
      timestamp: new Date().toISOString(),
      details: 'Returned from marketing shoot'
    },
    {
      id: 'sample-2',
      action: 'Borrow Request Approved',
      entity: 'Surface Laptop Studio',
      actor: 'Kenji Ramos',
      status: 'info',
      timestamp: new Date(Date.now() - 1000 * 60 * 15).toISOString(),
      details: '2-week deployment'
    },
    {
      id: 'sample-3',
      action: 'Flagged Damage',
      entity: 'DJI Mini 4 Pro',
      actor: 'Noah Patel',
      status: 'warning',
      timestamp: new Date(Date.now() - 1000 * 60 * 60).toISOString(),
      details: 'Prop guard needs replacement'
    },
    {
      id: 'sample-4',
      action: 'Preventive Maintenance',
      entity: 'HP Z4 Workstation',
      actor: 'Systems Bot',
      status: 'info',
      timestamp: new Date(Date.now() - 1000 * 60 * 90).toISOString(),
      details: 'Firmware patch applied'
    }
  ],
  meta: {
    lastGenerated: new Date().toISOString(),
    source: 'sample'
  }
};

const MONTHS_TO_TRACK = 6;

const normalizeStatus = (value?: string | null) => (value ?? '').trim().toLowerCase();

const buildTrend = (items: ItemRow[]): TrendDatum[] => {
  const now = new Date();
  const buckets = Array.from({ length: MONTHS_TO_TRACK }, (_, index) => {
    const monthDate = new Date(now.getFullYear(), now.getMonth() - (MONTHS_TO_TRACK - 1 - index), 1);
    return {
      key: `${monthDate.getFullYear()}-${monthDate.getMonth()}`,
      label: monthDate.toLocaleString('en-US', { month: 'short' }),
      value: 0
    };
  });

  items.forEach((item) => {
    if (!item.created_at) {
      return;
    }
    const created = new Date(item.created_at);
    const key = `${created.getFullYear()}-${created.getMonth()}`;
    const bucket = buckets.find((entry) => entry.key === key);
    if (bucket) {
      bucket.value += 1;
    }
  });

  return buckets.map(({ label, value }) => ({ label, value }));
};

const formatRecentActions = (logs: AuditLogRow[]): RecentAction[] =>
  logs.map((log) => {
    const fallbackId =
      log.id ??
      globalThis.crypto?.randomUUID?.() ??
      Math.random().toString(36).slice(2);

    return {
      id: String(fallbackId),
      action: log.action ?? 'Action',
      entity: log.entity ?? 'Record',
      actor: log.performed_by ?? 'System',
      status: ((): RecentAction['status'] => {
        const status = normalizeStatus(log.status);
        if (status === 'warning' || status === 'at-risk' || status === 'maintenance') return 'warning';
        if (status === 'error' || status === 'failed') return 'error';
        if (status === 'info' || status === 'pending') return 'info';
        return 'success';
      })(),
      timestamp: log.created_at ?? new Date().toISOString(),
      details: log.details
    };
  });

export const createFallbackSnapshot = (note?: string): DashboardSnapshot => ({
  metrics: { ...SAMPLE_SNAPSHOT.metrics },
  charts: {
    categories: [...SAMPLE_SNAPSHOT.charts.categories],
    departments: [...SAMPLE_SNAPSHOT.charts.departments],
    trends: [...SAMPLE_SNAPSHOT.charts.trends]
  },
  recentActions: [...SAMPLE_SNAPSHOT.recentActions],
  meta: {
    lastGenerated: new Date().toISOString(),
    source: 'sample',
    note
  }
});

export const fetchDashboardSnapshot = async (
  supabase?: SupabaseClient | null
): Promise<DashboardSnapshot> => {
  if (!supabase) {
    return createFallbackSnapshot('Supabase client unavailable. Configure NEXT_PUBLIC_SUPABASE_URL + NEXT_PUBLIC_SUPABASE_ANON_KEY.');
  }

  try {
    const [itemsRes, categoriesRes, departmentsRes, auditLogsRes] = await Promise.all([
      supabase.from('items').select('id,status,category_id,department_id,created_at,updated_at'),
      supabase.from('categories').select('id,name'),
      supabase.from('departments').select('id,name'),
      supabase
        .from('audit_logs')
        .select('id,action,entity,performed_by,status,created_at,details')
        .order('created_at', { ascending: false })
        .limit(10)
    ]);

    if (itemsRes.error) throw itemsRes.error;
    if (categoriesRes.error) throw categoriesRes.error;
    if (departmentsRes.error) throw departmentsRes.error;
    if (auditLogsRes.error) throw auditLogsRes.error;

    const items = (itemsRes.data ?? []) as ItemRow[];
    const categories = (categoriesRes.data ?? []) as LookupRow[];
    const departments = (departmentsRes.data ?? []) as LookupRow[];
    const logs = (auditLogsRes.data ?? []) as AuditLogRow[];

    const totalItems = items.length;
    let availableItems = 0;
    let borrowedItems = 0;
    let maintenanceItems = 0;

    const categoryCounts = new Map<string, number>();
    const departmentCounts = new Map<string, number>();

    items.forEach((item) => {
      const status = normalizeStatus(item.status);
      if (status === 'available' || status === 'in-stock' || status === 'ready') {
        availableItems += 1;
      } else if (status === 'borrowed' || status === 'checked_out' || status === 'checked-out') {
        borrowedItems += 1;
      } else if (status === 'maintenance' || status === 'repair' || status === 'damaged') {
        maintenanceItems += 1;
      }

      const categoryKey = item.category_id ? String(item.category_id) : 'uncategorized';
      categoryCounts.set(categoryKey, (categoryCounts.get(categoryKey) ?? 0) + 1);

      const departmentKey = item.department_id ? String(item.department_id) : 'unassigned';
      departmentCounts.set(departmentKey, (departmentCounts.get(departmentKey) ?? 0) + 1);
    });

    const categoryLookup = new Map<string, string>(
      categories.map((entry) => [String(entry.id), entry.name ?? 'Category'])
    );
    const departmentLookup = new Map<string, string>(
      departments.map((entry) => [String(entry.id), entry.name ?? 'Department'])
    );

    const categoriesData: ChartDatum[] = Array.from(categoryCounts.entries())
      .map(([key, value]) => ({
        name: categoryLookup.get(key) ?? 'Uncategorized',
        value
      }))
      .sort((a, b) => b.value - a.value)
      .slice(0, 6);

    const departmentsData: ChartDatum[] = Array.from(departmentCounts.entries())
      .map(([key, value]) => ({
        name: departmentLookup.get(key) ?? 'Unassigned',
        value
      }))
      .sort((a, b) => b.value - a.value)
      .slice(0, 6);

    const snapshot: DashboardSnapshot = {
      metrics: {
        totalItems,
        availableItems,
        borrowedItems,
        maintenanceItems
      },
      charts: {
        categories: categoriesData,
        departments: departmentsData,
        trends: buildTrend(items)
      },
      recentActions: formatRecentActions(logs),
      meta: {
        lastGenerated: new Date().toISOString(),
        source: 'supabase'
      }
    };

    return snapshot;
  } catch (error) {
    console.error('Failed to fetch dashboard snapshot', error);
    return createFallbackSnapshot((error as Error).message);
  }
};
