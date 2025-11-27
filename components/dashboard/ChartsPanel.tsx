'use client';

import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Line,
  LineChart,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis
} from 'recharts';
import type { DashboardSnapshot } from '@/lib/dashboard-data';

const PIE_COLORS = ['#0891B2', '#10B981', '#F59E0B', '#1E3A8A', '#14B8A6', '#6366F1'];

export type ChartsPanelProps = {
  charts: DashboardSnapshot['charts'];
};

export const ChartsPanel = ({ charts }: ChartsPanelProps) => {
  const categories = charts.categories.length ? charts.categories : [{ name: 'No data', value: 0 }];
  const departments = charts.departments.length ? charts.departments : [{ name: 'No data', value: 0 }];
  const trends = charts.trends.length
    ? charts.trends
    : [
        { label: 'No data', value: 0 },
        { label: '', value: 0 }
      ];

  return (
    <section className="grid gap-4 lg:grid-cols-2">
      <article className="rounded-3xl border border-white/70 bg-white/95 p-5 shadow-card">
        <header className="flex items-center justify-between">
          <div>
            <p className="text-xs font-semibold uppercase tracking-[0.3em] text-brand-teal">Distribution</p>
            <h3 className="text-xl font-bold text-slate-900">Inventory by category</h3>
          </div>
        </header>
        <div className="mt-4 h-72">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={categories} barSize={18}>
              <CartesianGrid strokeDasharray="3 3" stroke="#E2E8F0" />
              <XAxis dataKey="name" stroke="#475569" tick={{ fontSize: 12 }} interval={0} angle={-10} dy={10} />
              <YAxis stroke="#475569" tick={{ fontSize: 12 }} allowDecimals={false} />
              <Tooltip
                cursor={{ fill: 'rgba(8,145,178,0.08)' }}
                contentStyle={{ borderRadius: 16, borderColor: '#E2E8F0' }}
              />
              <Bar dataKey="value" radius={8}>
                {categories.map((entry, index) => (
                  <Cell key={`cell-${entry.name}-${index}`} fill={PIE_COLORS[index % PIE_COLORS.length]} />
                ))}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        </div>
      </article>

      <div className="grid gap-4 sm:grid-cols-2">
        <article className="rounded-3xl border border-white/70 bg-white/95 p-5 shadow-card">
          <header>
            <p className="text-xs font-semibold uppercase tracking-[0.3em] text-brand-teal">Departments</p>
            <h3 className="text-xl font-bold text-slate-900">Inventory by department</h3>
          </header>
          <div className="mt-4 h-64">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie data={departments} dataKey="value" innerRadius={50} outerRadius={80} paddingAngle={4}>
                  {departments.map((entry, index) => (
                    <Cell key={`slice-${entry.name}-${index}`} fill={PIE_COLORS[index % PIE_COLORS.length]} />
                  ))}
                </Pie>
                <Tooltip contentStyle={{ borderRadius: 16, borderColor: '#E2E8F0' }} />
              </PieChart>
            </ResponsiveContainer>
          </div>
        </article>

        <article className="rounded-3xl border border-white/70 bg-white/95 p-5 shadow-card">
          <header>
            <p className="text-xs font-semibold uppercase tracking-[0.3em] text-brand-teal">Trend</p>
            <h3 className="text-xl font-bold text-slate-900">Items over time</h3>
          </header>
          <div className="mt-4 h-64">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={trends}>
                <CartesianGrid strokeDasharray="3 3" stroke="#E2E8F0" />
                <XAxis dataKey="label" stroke="#475569" tick={{ fontSize: 12 }} />
                <YAxis stroke="#475569" tick={{ fontSize: 12 }} allowDecimals={false} />
                <Tooltip contentStyle={{ borderRadius: 16, borderColor: '#E2E8F0' }} />
                <Line
                  type="monotone"
                  dataKey="value"
                  stroke="#1E3A8A"
                  strokeWidth={3}
                  dot={{ stroke: '#0891B2', strokeWidth: 2 }}
                  activeDot={{ r: 6 }}
                />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </article>
      </div>
    </section>
  );
};

export default ChartsPanel;
