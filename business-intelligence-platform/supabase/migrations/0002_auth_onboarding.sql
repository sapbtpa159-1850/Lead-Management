-- Organization bootstrap for new Supabase Auth users.
-- Apply after 0001_initial_schema.sql. New signups receive an isolated organization
-- and an initial branch; role assignment is server-controlled (owner).
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  new_org_id uuid;
  org_name text;
  branch_name text;
begin
  org_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'organization_name'), ''),
    nullif(trim(new.raw_user_meta_data ->> 'company_name'), ''),
    'My Organization'
  );
  branch_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'branch_name'), ''),
    'Head Office'
  );

  insert into public.organizations (name, currency_code, industry)
  values (org_name, 'INR', 'manufacturing')
  returning id into new_org_id;

  insert into public.branches (organization_id, name, code)
  values (new_org_id, branch_name, 'HQ');

  insert into public.profiles (id, organization_id, full_name, role)
  values (
    new.id,
    new_org_id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), ''),
    'owner'
  );

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Keep organization and structure administration scoped to the current organization.
drop policy if exists "owners update organization" on public.organizations;
create policy "owners update organization"
on public.organizations for update
using (id = public.current_user_organization_id() and public.current_user_role() in ('owner','director'))
with check (id = public.current_user_organization_id() and public.current_user_role() in ('owner','director'));

drop policy if exists "owners manage branches" on public.branches;
create policy "owners manage branches"
on public.branches for all
using (organization_id = public.current_user_organization_id() and public.current_user_role() in ('owner','director'))
with check (organization_id = public.current_user_organization_id() and public.current_user_role() in ('owner','director'));

drop policy if exists "owners manage departments" on public.departments;
create policy "owners manage departments"
on public.departments for all
using (organization_id = public.current_user_organization_id() and public.current_user_role() in ('owner','director'))
with check (organization_id = public.current_user_organization_id() and public.current_user_role() in ('owner','director'));

grant update on public.organizations to authenticated;
grant insert, update, delete on public.branches, public.departments to authenticated;
