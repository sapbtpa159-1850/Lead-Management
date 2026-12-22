-- Nexus BI MVP schema. Apply in Supabase SQL Editor before connecting the application.
create extension if not exists pgcrypto;

create table if not exists public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  currency_code text not null default 'INR',
  industry text not null default 'manufacturing',
  created_at timestamptz not null default now()
);

create table if not exists public.branches (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  name text not null,
  code text,
  created_at timestamptz not null default now(),
  unique (organization_id, code)
);

create table if not exists public.departments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  unique (organization_id, name)
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  organization_id uuid not null references public.organizations(id) on delete cascade,
  branch_id uuid references public.branches(id) on delete set null,
  department_id uuid references public.departments(id) on delete set null,
  full_name text not null default '',
  role text not null default 'read_only' check (role in ('owner','director','department_head','manager','employee','finance','hr','read_only')),
  created_at timestamptz not null default now()
);

create table if not exists public.sales_orders (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  branch_id uuid references public.branches(id) on delete set null,
  order_number text not null,
  customer_name text not null,
  product_name text,
  amount numeric(14,2) not null default 0 check (amount >= 0),
  status text not null default 'open',
  ordered_on date not null default current_date,
  due_on date,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (organization_id, order_number)
);

create table if not exists public.finance_transactions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  branch_id uuid references public.branches(id) on delete set null,
  transaction_date date not null default current_date,
  direction text not null check (direction in ('income','expense')),
  category text not null,
  description text,
  amount numeric(14,2) not null check (amount >= 0),
  reference text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.production_records (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  branch_id uuid references public.branches(id) on delete set null,
  work_order text not null,
  product_name text not null,
  planned_units integer not null default 0 check (planned_units >= 0),
  actual_units integer not null default 0 check (actual_units >= 0),
  rejected_units integer not null default 0 check (rejected_units >= 0),
  downtime_minutes integer not null default 0 check (downtime_minutes >= 0),
  recorded_on date not null default current_date,
  created_at timestamptz not null default now()
);

create table if not exists public.employees (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  branch_id uuid references public.branches(id) on delete set null,
  department_id uuid references public.departments(id) on delete set null,
  employee_code text not null,
  full_name text not null,
  designation text,
  employment_status text not null default 'active',
  joined_on date,
  created_at timestamptz not null default now(),
  unique (organization_id, employee_code)
);

create table if not exists public.audit_logs (
  id bigint generated always as identity primary key,
  organization_id uuid not null references public.organizations(id) on delete cascade,
  actor_id uuid references auth.users(id),
  action text not null,
  entity_type text not null,
  entity_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_profiles_org on public.profiles(organization_id);
create index if not exists idx_sales_org_date on public.sales_orders(organization_id, ordered_on);
create index if not exists idx_finance_org_date on public.finance_transactions(organization_id, transaction_date);
create index if not exists idx_production_org_date on public.production_records(organization_id, recorded_on);
create index if not exists idx_employees_org on public.employees(organization_id);

create or replace function public.current_user_organization_id()
returns uuid language sql stable security definer set search_path = public
as $$ select organization_id from public.profiles where id = auth.uid() limit 1 $$;

alter table public.organizations enable row level security;
alter table public.branches enable row level security;
alter table public.departments enable row level security;
alter table public.profiles enable row level security;
alter table public.sales_orders enable row level security;
alter table public.finance_transactions enable row level security;
alter table public.production_records enable row level security;
alter table public.employees enable row level security;
alter table public.audit_logs enable row level security;

create policy "members read own organization" on public.organizations
for select using (id = public.current_user_organization_id());
create policy "members read branches" on public.branches
for select using (organization_id = public.current_user_organization_id());
create policy "members read departments" on public.departments
for select using (organization_id = public.current_user_organization_id());
create policy "members read profiles in organization" on public.profiles
for select using (organization_id = public.current_user_organization_id() and (id = auth.uid() or exists (
  select 1 from public.profiles me where me.id = auth.uid() and me.role in ('owner','director','hr')
)));
create policy "members read sales orders" on public.sales_orders
for select using (organization_id = public.current_user_organization_id());
create policy "authorized roles manage sales orders" on public.sales_orders
for all using (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','director','department_head','manager')
)) with check (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','director','department_head','manager')
));
create policy "finance roles read finance transactions" on public.finance_transactions
for select using (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','director','finance')
));
create policy "finance roles manage finance transactions" on public.finance_transactions
for all using (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','finance')
)) with check (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','finance')
));
create policy "members read production records" on public.production_records
for select using (organization_id = public.current_user_organization_id());
create policy "operations roles manage production records" on public.production_records
for all using (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','director','department_head','manager')
)) with check (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','director','department_head','manager')
));
create policy "hr roles read employees" on public.employees
for select using (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','director','hr')
));
create policy "hr roles manage employees" on public.employees
for all using (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','hr')
)) with check (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','hr')
));
create policy "members read audit logs" on public.audit_logs
for select using (organization_id = public.current_user_organization_id() and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.role in ('owner','director')
));

grant usage on schema public to authenticated;
grant select on public.organizations, public.branches, public.departments, public.profiles, public.sales_orders, public.finance_transactions, public.production_records, public.employees, public.audit_logs to authenticated;
grant insert, update, delete on public.sales_orders, public.finance_transactions, public.production_records, public.employees to authenticated;
