-- LabLink schema, RLS configuration, realtime publications, and storage policies.
set check_function_bodies = off;

create extension if not exists "pgcrypto";

-- Enum definitions -----------------------------------------------------------

do $$
begin
  if not exists (select 1 from pg_type where typname = 'user_role') then
    create type public.user_role as enum ('admin', 'staff', 'technician', 'student');
  end if;
end $$;

do $$
begin
  if not exists (select 1 from pg_type where typname = 'item_status') then
    create type public.item_status as enum ('available', 'reserved', 'maintenance', 'retired', 'out_of_stock');
  end if;
end $$;

do $$
begin
  if not exists (select 1 from pg_type where typname = 'borrow_request_status') then
    create type public.borrow_request_status as enum ('pending', 'approved', 'rejected', 'cancelled', 'issued', 'returned');
  end if;
end $$;

do $$
begin
  if not exists (select 1 from pg_type where typname = 'issued_item_status') then
    create type public.issued_item_status as enum ('active', 'returned', 'overdue', 'lost');
  end if;
end $$;

do $$
begin
  if not exists (select 1 from pg_type where typname = 'stock_event_type') then
    create type public.stock_event_type as enum ('received', 'issued', 'adjustment', 'returned', 'damaged');
  end if;
end $$;

do $$
begin
  if not exists (select 1 from pg_type where typname = 'item_condition') then
    create type public.item_condition as enum ('excellent', 'good', 'fair', 'poor', 'lost', 'damaged');
  end if;
end $$;

do $$
begin
  if not exists (select 1 from pg_type where typname = 'damage_status') then
    create type public.damage_status as enum ('reported', 'in_review', 'resolved', 'written_off');
  end if;
end $$;

do $$
begin
  if not exists (select 1 from pg_type where typname = 'maintenance_status') then
    create type public.maintenance_status as enum ('scheduled', 'in_progress', 'completed', 'blocked');
  end if;
end $$;

do $$
begin
  if not exists (select 1 from pg_type where typname = 'notification_type') then
    create type public.notification_type as enum ('system', 'stock', 'request', 'maintenance');
  end if;
end $$;

-- Tables --------------------------------------------------------------------

create table if not exists public.departments (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  created_at timestamptz not null default now()
);

create table if not exists public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  department_id uuid references public.departments (id) on delete set null,
  full_name text not null,
  email text not null unique,
  role public.user_role not null default 'student',
  phone text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  department_id uuid not null references public.departments (id) on delete cascade,
  name text not null,
  description text,
  created_at timestamptz not null default now(),
  unique (department_id, lower(name))
);

create table if not exists public.items (
  id uuid primary key default gen_random_uuid(),
  department_id uuid not null references public.departments (id) on delete restrict,
  category_id uuid references public.categories (id) on delete set null,
  created_by uuid references public.users (id) on delete set null,
  name text not null,
  description text,
  sku text,
  total_quantity integer not null default 0 check (total_quantity >= 0),
  available_quantity integer not null default 0 check (available_quantity >= 0),
  constraint items_available_not_exceed_total check (available_quantity <= total_quantity),
  minimum_quantity integer not null default 0 check (minimum_quantity >= 0),
  location text,
  status public.item_status not null default 'available',
  image_url text,
  document_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (department_id, lower(name))
);

create table if not exists public.stock_history (
  id bigserial primary key,
  item_id uuid not null references public.items (id) on delete cascade,
  action public.stock_event_type not null,
  quantity integer not null check (quantity > 0),
  balance_after integer not null check (balance_after >= 0),
  performed_by uuid references public.users (id) on delete set null,
  notes text,
  metadata jsonb not null default '{}'::jsonb,
  occurred_at timestamptz not null default now()
);

create table if not exists public.borrow_requests (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.items (id) on delete restrict,
  requested_by uuid not null references public.users (id) on delete cascade,
  approver_id uuid references public.users (id) on delete set null,
  quantity integer not null check (quantity > 0),
  purpose text,
  needed_from timestamptz,
  needed_until timestamptz,
  status public.borrow_request_status not null default 'pending',
  remarks text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.issued_items (
  id uuid primary key default gen_random_uuid(),
  borrow_request_id uuid references public.borrow_requests (id) on delete set null,
  item_id uuid not null references public.items (id) on delete restrict,
  issued_to uuid not null references public.users (id) on delete cascade,
  issued_by uuid references public.users (id) on delete set null,
  quantity integer not null check (quantity > 0),
  issued_at timestamptz not null default now(),
  due_at timestamptz,
  status public.issued_item_status not null default 'active',
  note text
);

create table if not exists public.return_logs (
  id bigserial primary key,
  issued_item_id uuid not null references public.issued_items (id) on delete cascade,
  processed_by uuid references public.users (id) on delete set null,
  item_condition public.item_condition not null default 'good',
  quantity integer not null check (quantity > 0),
  remarks text,
  penalty_amount numeric(10, 2) not null default 0 check (penalty_amount >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.damage_reports (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.items (id) on delete restrict,
  reporter_id uuid not null references public.users (id) on delete cascade,
  technician_id uuid references public.users (id) on delete set null,
  issued_item_id uuid references public.issued_items (id) on delete set null,
  severity text,
  description text,
  status public.damage_status not null default 'reported',
  reported_at timestamptz not null default now(),
  resolved_at timestamptz
);

create table if not exists public.maintenance_records (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.items (id) on delete restrict,
  technician_id uuid references public.users (id) on delete set null,
  scheduled_at timestamptz,
  started_at timestamptz default now(),
  completed_at timestamptz,
  status public.maintenance_status not null default 'scheduled',
  notes text
);

create table if not exists public.qr_codes (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.items (id) on delete cascade,
  code text not null unique,
  metadata jsonb not null default '{}'::jsonb,
  created_by uuid references public.users (id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id bigserial primary key,
  user_id uuid not null references public.users (id) on delete cascade,
  title text not null,
  body text not null,
  type public.notification_type not null default 'system',
  data jsonb not null default '{}'::jsonb,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- Indexes -------------------------------------------------------------------

create index if not exists idx_categories_department on public.categories (department_id);
create index if not exists idx_items_department on public.items (department_id);
create index if not exists idx_items_category on public.items (category_id);
create index if not exists idx_stock_history_item on public.stock_history (item_id, occurred_at desc);
create index if not exists idx_borrow_requests_item on public.borrow_requests (item_id);
create index if not exists idx_borrow_requests_requester on public.borrow_requests (requested_by);
create index if not exists idx_issued_items_user on public.issued_items (issued_to);
create index if not exists idx_return_logs_issued_item on public.return_logs (issued_item_id);
create index if not exists idx_damage_reports_item on public.damage_reports (item_id);
create index if not exists idx_notifications_user on public.notifications (user_id, created_at desc);

-- Trigger helpers -----------------------------------------------------------

create or replace function public.touch_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists trg_items_updated_at on public.items;
create trigger trg_items_updated_at
before update on public.items
for each row execute function public.touch_updated_at();

drop trigger if exists trg_borrow_requests_updated_at on public.borrow_requests;
create trigger trg_borrow_requests_updated_at
before update on public.borrow_requests
for each row execute function public.touch_updated_at();

-- Helper functions used by RLS ----------------------------------------------

create or replace function public.allow_roles(roles public.user_role[])
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select coalesce(
    (
      select role = any(roles)
      from public.users
      where id = auth.uid()
    ),
    false
  );
$$;

create or replace function public.is_self(user_identifier uuid)
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select auth.uid() is not null and user_identifier = auth.uid();
$$;

-- Row Level Security --------------------------------------------------------

alter table if exists public.departments enable row level security;
alter table if exists public.categories enable row level security;
alter table if exists public.users enable row level security;
alter table if exists public.items enable row level security;
alter table if exists public.stock_history enable row level security;
alter table if exists public.borrow_requests enable row level security;
alter table if exists public.issued_items enable row level security;
alter table if exists public.return_logs enable row level security;
alter table if exists public.damage_reports enable row level security;
alter table if exists public.maintenance_records enable row level security;
alter table if exists public.qr_codes enable row level security;
alter table if exists public.notifications enable row level security;

-- Departments
create policy departments_select on public.departments
  for select using (auth.uid() is not null);
create policy departments_admin_writes on public.departments
  for all using (public.allow_roles('{admin}'::public.user_role[]))
  with check (public.allow_roles('{admin}'::public.user_role[]));

-- Categories
create policy categories_select on public.categories
  for select using (auth.uid() is not null);
create policy categories_manage on public.categories
  for insert using (public.allow_roles('{admin,staff}'::public.user_role[]))
  with check (public.allow_roles('{admin,staff}'::public.user_role[]));
create policy categories_update on public.categories
  for update using (public.allow_roles('{admin,staff}'::public.user_role[]))
  with check (public.allow_roles('{admin,staff}'::public.user_role[]));
create policy categories_delete on public.categories
  for delete using (public.allow_roles('{admin}'::public.user_role[]));

-- Users
create policy users_read_self on public.users
  for select using (public.is_self(id));
create policy users_read_team on public.users
  for select using (public.allow_roles('{admin,staff,technician}'::public.user_role[]));
create policy users_admin_insert on public.users
  for insert with check (public.allow_roles('{admin}'::public.user_role[]));
create policy users_admin_update on public.users
  for update using (public.allow_roles('{admin}'::public.user_role[]))
  with check (public.allow_roles('{admin}'::public.user_role[]));
create policy users_admin_delete on public.users
  for delete using (public.allow_roles('{admin}'::public.user_role[]));

-- Items
create policy items_select on public.items
  for select using (auth.uid() is not null);
create policy items_write_lab_team on public.items
  for insert using (public.allow_roles('{admin,staff,technician}'::public.user_role[]))
  with check (public.allow_roles('{admin,staff,technician}'::public.user_role[]));
create policy items_update_lab_team on public.items
  for update using (public.allow_roles('{admin,staff,technician}'::public.user_role[]))
  with check (public.allow_roles('{admin,staff,technician}'::public.user_role[]));
create policy items_delete_admin on public.items
  for delete using (public.allow_roles('{admin}'::public.user_role[]));

-- Stock history
create policy stock_history_select on public.stock_history
  for select using (public.allow_roles('{admin,staff,technician}'::public.user_role[]));
create policy stock_history_insert on public.stock_history
  for insert with check (public.allow_roles('{admin,staff,technician}'::public.user_role[]));

-- Borrow requests
create policy borrow_requests_select on public.borrow_requests
  for select using (
    public.allow_roles('{admin,staff,technician}'::public.user_role[])
    or requested_by = auth.uid()
  );
create policy borrow_requests_create on public.borrow_requests
  for insert with check (requested_by = auth.uid());
create policy borrow_requests_update_team on public.borrow_requests
  for update using (public.allow_roles('{admin,staff,technician}'::public.user_role[]))
  with check (public.allow_roles('{admin,staff,technician}'::public.user_role[]));
create policy borrow_requests_cancel_self on public.borrow_requests
  for update using (requested_by = auth.uid() and status = 'pending')
  with check (requested_by = auth.uid() and status = 'cancelled');
create policy borrow_requests_delete_admin on public.borrow_requests
  for delete using (public.allow_roles('{admin}'::public.user_role[]));

-- Issued items
create policy issued_items_select on public.issued_items
  for select using (
    public.allow_roles('{admin,staff,technician}'::public.user_role[])
    or issued_to = auth.uid()
  );
create policy issued_items_write on public.issued_items
  for insert with check (public.allow_roles('{admin,staff,technician}'::public.user_role[]));
create policy issued_items_update on public.issued_items
  for update using (public.allow_roles('{admin,staff,technician}'::public.user_role[]))
  with check (public.allow_roles('{admin,staff,technician}'::public.user_role[]));
create policy issued_items_delete on public.issued_items
  for delete using (public.allow_roles('{admin}'::public.user_role[]));

-- Return logs
create policy return_logs_select on public.return_logs
  for select using (
    public.allow_roles('{admin,staff,technician}'::public.user_role[])
    or exists (
      select 1
      from public.issued_items ii
      where ii.id = return_logs.issued_item_id
        and ii.issued_to = auth.uid()
    )
  );
create policy return_logs_insert on public.return_logs
  for insert with check (public.allow_roles('{admin,staff,technician}'::public.user_role[]));

-- Damage reports
create policy damage_reports_select on public.damage_reports
  for select using (
    public.allow_roles('{admin,staff,technician}'::public.user_role[])
    or reporter_id = auth.uid()
  );
create policy damage_reports_insert on public.damage_reports
  for insert with check (reporter_id = auth.uid());
create policy damage_reports_update on public.damage_reports
  for update using (public.allow_roles('{admin,staff,technician}'::public.user_role[]))
  with check (public.allow_roles('{admin,staff,technician}'::public.user_role[]));

-- Maintenance records
create policy maintenance_records_select on public.maintenance_records
  for select using (public.allow_roles('{admin,staff,technician}'::public.user_role[]));
create policy maintenance_records_insert on public.maintenance_records
  for insert with check (public.allow_roles('{admin,technician}'::public.user_role[]));
create policy maintenance_records_update on public.maintenance_records
  for update using (public.allow_roles('{admin,technician}'::public.user_role[]))
  with check (public.allow_roles('{admin,technician}'::public.user_role[]));

-- QR codes
create policy qr_codes_select on public.qr_codes
  for select using (auth.uid() is not null);
create policy qr_codes_insert on public.qr_codes
  for insert with check (public.allow_roles('{admin,staff}'::public.user_role[]));
create policy qr_codes_update on public.qr_codes
  for update using (public.allow_roles('{admin,staff}'::public.user_role[]))
  with check (public.allow_roles('{admin,staff}'::public.user_role[]));
create policy qr_codes_delete on public.qr_codes
  for delete using (public.allow_roles('{admin}'::public.user_role[]));

-- Notifications
create policy notifications_select_self on public.notifications
  for select using (user_id = auth.uid());
create policy notifications_insert_team on public.notifications
  for insert with check (public.allow_roles('{admin,staff,technician}'::public.user_role[]));
create policy notifications_update_self on public.notifications
  for update using (user_id = auth.uid())
  with check (user_id = auth.uid());
create policy notifications_delete_admin on public.notifications
  for delete using (public.allow_roles('{admin}'::public.user_role[]));

-- Storage buckets -----------------------------------------------------------

insert into storage.buckets (id, name, public)
values
  ('lablink-item-images', 'lablink-item-images', false)
  on conflict (id) do update set name = excluded.name;

insert into storage.buckets (id, name, public)
values
  ('lablink-documents', 'lablink-documents', false)
  on conflict (id) do update set name = excluded.name;

alter table if exists storage.objects enable row level security;

-- Item images bucket policies
do $$
begin
  if not exists (
    select 1 from pg_policies where schemaname = 'storage' and policyname = 'LabLink item images read'
  ) then
    create policy "LabLink item images read" on storage.objects
      for select using (bucket_id = 'lablink-item-images');
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies where schemaname = 'storage' and policyname = 'LabLink item images write'
  ) then
    create policy "LabLink item images write" on storage.objects
      for insert using (
        bucket_id = 'lablink-item-images'
        and public.allow_roles('{admin,staff,technician}'::public.user_role[])
      )
      with check (
        bucket_id = 'lablink-item-images'
        and public.allow_roles('{admin,staff,technician}'::public.user_role[])
      );
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies where schemaname = 'storage' and policyname = 'LabLink item images update'
  ) then
    create policy "LabLink item images update" on storage.objects
      for update using (
        bucket_id = 'lablink-item-images'
        and public.allow_roles('{admin,staff,technician}'::public.user_role[])
      )
      with check (
        bucket_id = 'lablink-item-images'
        and public.allow_roles('{admin,staff,technician}'::public.user_role[])
      );
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies where schemaname = 'storage' and policyname = 'LabLink item images delete'
  ) then
    create policy "LabLink item images delete" on storage.objects
      for delete using (
        bucket_id = 'lablink-item-images'
        and public.allow_roles('{admin}'::public.user_role[])
      );
  end if;
end $$;

-- Document bucket policies
do $$
begin
  if not exists (
    select 1 from pg_policies where schemaname = 'storage' and policyname = 'LabLink documents read'
  ) then
    create policy "LabLink documents read" on storage.objects
      for select using (bucket_id = 'lablink-documents');
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies where schemaname = 'storage' and policyname = 'LabLink documents write'
  ) then
    create policy "LabLink documents write" on storage.objects
      for insert using (
        bucket_id = 'lablink-documents'
        and public.allow_roles('{admin,staff,technician}'::public.user_role[])
      )
      with check (
        bucket_id = 'lablink-documents'
        and public.allow_roles('{admin,staff,technician}'::public.user_role[])
      );
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies where schemaname = 'storage' and policyname = 'LabLink documents update'
  ) then
    create policy "LabLink documents update" on storage.objects
      for update using (
        bucket_id = 'lablink-documents'
        and public.allow_roles('{admin,staff,technician}'::public.user_role[])
      )
      with check (
        bucket_id = 'lablink-documents'
        and public.allow_roles('{admin,staff,technician}'::public.user_role[])
      );
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies where schemaname = 'storage' and policyname = 'LabLink documents delete'
  ) then
    create policy "LabLink documents delete" on storage.objects
      for delete using (
        bucket_id = 'lablink-documents'
        and public.allow_roles('{admin}'::public.user_role[])
      );
  end if;
end $$;

-- Realtime publication ------------------------------------------------------

do $$
declare
  tbl text;
  publication_tables text[] := array[
    'public.items',
    'public.borrow_requests',
    'public.issued_items',
    'public.return_logs',
    'public.stock_history',
    'public.notifications'
  ];
begin
  foreach tbl in array publication_tables loop
    begin
      execute format('alter publication supabase_realtime add table %s', tbl);
    exception
      when duplicate_object then null;
    end;
  end loop;
end $$;
