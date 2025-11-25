# Supabase Infrastructure for LabLink

This directory houses the SQL migration that provisions the entire LabLink backend:

- All domain tables (departments, users, categories, items, stock history, borrow requests, issued items, returns, damage reports, maintenance records, QR codes, notifications)
- Enum types for statuses and roles
- Helper functions (`allow_roles`, `is_self`, `touch_updated_at`)
- Row Level Security policies covering Admin/Staff/Technician/Student personas
- Realtime publication membership for critical tables
- Storage buckets + bucket-specific policies for images and documents

## Apply the migration

```bash
supabase login
supabase init                                   # creates supabase/config.toml if missing
supabase link --project-ref <your-project-ref>  # connect to existing project
supabase db push                                # executes `migrations/202311251205_lablink_schema.sql`
```

> ⚠️ This migration assumes a fresh database. If your project already contains tables with the same names, inspect the SQL and apply manually to avoid conflicts.

## RLS overview

| Table | Policy summary |
| --- | --- |
| `departments`, `categories`, `items`, `qr_codes` | Everyone authenticated can read. Admin/Staff/Technician manage inventory depending on table. |
| `users` | Everyone can read their own row. Admin/Staff/Technician can view roster. Admin controls write/delete. |
| `borrow_requests`, `issued_items`, `return_logs`, `damage_reports` | Requesters/students see their own records while lab roles (Admin/Staff/Technician) can manage everything. |
| `notifications` | Only the owning user can read/update. Lab roles generate notifications. |
| `stock_history`, `maintenance_records` | Restricted to Admin/Staff/Technician. |

All tables have RLS enabled and depend on the `public.allow_roles()` helper to keep logic centralized.

## Realtime streams

The following tables are part of the `supabase_realtime` publication so the Flutter client can subscribe via `supabase_flutter`:

- `items`
- `borrow_requests`
- `issued_items`
- `return_logs`
- `stock_history`
- `notifications`

Use `NotificationStreamService` (see `lib/features/notifications/`) as a reference implementation for setting up channels.

## Storage buckets

Two private buckets are provisioned:

| Bucket | Purpose | Access |
| --- | --- | --- |
| `lablink-item-images` | Equipment photos and QR renders | Read: any authenticated user. Write/update: Admin/Staff/Technician. Delete: Admin. |
| `lablink-documents` | Manuals, calibration certificates, loan agreements | Same access matrix as above. |

The bucket policies live in the migration and are scope-limited via `bucket_id` so they will not interfere with future buckets.

## Next steps

- Model additional RLS policies if new roles are introduced.
- Add more migrations using `supabase migration new <name>` to evolve the schema over time.
- Configure Edge Functions or Postgres triggers if LabLink workflows require server-side automation.
