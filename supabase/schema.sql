-- Inventory Manager canonical schema
-- Apply via `supabase db push --file supabase/schema.sql` or the SQL editor.

create extension if not exists "uuid-ossp";

create table if not exists public.users (
    id uuid primary key default uuid_generate_v4(),
    email text not null unique,
    name text not null,
    role text not null,
    department_ids uuid[] not null default '{}'::uuid[],
    profile_image text,
    status text not null default 'active' check (status in ('active', 'inactive', 'suspended')),
    created_at timestamptz not null default timezone('utc'::text, now())
);

create table if not exists public.departments (
    id uuid primary key default uuid_generate_v4(),
    name text not null unique,
    head_user_id uuid references public.users(id) on delete set null,
    contact_email text,
    active boolean not null default true,
    created_at timestamptz not null default timezone('utc'::text, now())
);

create table if not exists public.categories (
    id uuid primary key default uuid_generate_v4(),
    name text not null,
    parent_category_id uuid references public.categories(id) on delete set null,
    color text,
    icon text,
    low_stock_threshold integer not null default 0,
    created_at timestamptz not null default timezone('utc'::text, now())
);

create table if not exists public.items (
    id uuid primary key default uuid_generate_v4(),
    name text not null,
    category_id uuid references public.categories(id) on delete set null,
    department_id uuid references public.departments(id) on delete set null,
    description text,
    serial text,
    model text,
    brand text,
    image_url text,
    storage_location text,
    status text not null default 'available' check (status in ('available', 'checked_out', 'maintenance', 'retired')),
    quantity integer not null default 0,
    expiry_date date,
    safety_level text,
    hazard_type text,
    manual_url text,
    created_at timestamptz not null default timezone('utc'::text, now()),
    unique (serial, model)
);

create table if not exists public.audit_logs (
    id uuid primary key default uuid_generate_v4(),
    user_id uuid references public.users(id) on delete set null,
    action text not null,
    entity_type text not null,
    entity_id uuid,
    old_values jsonb,
    new_values jsonb,
    timestamp timestamptz not null default timezone('utc'::text, now())
);

create index if not exists idx_items_category on public.items (category_id);
create index if not exists idx_items_department on public.items (department_id);
create index if not exists idx_audit_logs_entity on public.audit_logs (entity_type, entity_id);
create index if not exists idx_departments_head_id on public.departments (head_user_id);
