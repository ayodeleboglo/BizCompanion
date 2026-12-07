-- LEGACY v2 DRAFT (tenant_id model, superseded by ADR-0008). Never executed. To migrate: rename tenant_id->company_id and use can_access_company/company_role_in.
-- Biz Companion: multi-tenant schema and RLS (draft; test on a scratch Supabase project first)
create schema if not exists private;
create extension if not exists vector;

create type public.member_role as enum ('owner','admin','member','viewer');

create table public.tenants (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create table public.memberships (
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.member_role not null default 'member',
  created_at timestamptz not null default now(),
  primary key (tenant_id, user_id)
);
create index memberships_user_idx on public.memberships (user_id, tenant_id);

-- Tenant-owned tables (examples; add others using the same pattern)
create table public.capabilities (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now()
);
create table public.value_streams (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name text not null
);
create table public.documents (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  title text not null,
  embedding vector(1536)
);
create table public.proposed_actions (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  description text not null,
  irreversible boolean not null default true,
  status text not null default 'pending' check (status in ('pending','approved','rejected','executed')),
  approved_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);
create table public.audit_log (
  id bigint generated always as identity primary key,
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  actor uuid,
  action text not null,
  detail jsonb,
  created_at timestamptz not null default now()
);
create table public.connector_tokens (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  provider text not null,
  token_ciphertext bytea not null
);

create index capabilities_tenant_idx on public.capabilities (tenant_id);
create index value_streams_tenant_idx on public.value_streams (tenant_id);
create index documents_tenant_idx on public.documents (tenant_id);
create index proposed_actions_tenant_idx on public.proposed_actions (tenant_id);
create index audit_log_tenant_idx on public.audit_log (tenant_id);

-- Helper functions: security definer so they can read memberships without recursion
create or replace function private.is_member(p_tenant uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.memberships m
    where m.tenant_id = p_tenant and m.user_id = (select auth.uid()));
$$;

create or replace function private.has_role(p_tenant uuid, p_roles public.member_role[])
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.memberships m
    where m.tenant_id = p_tenant and m.user_id = (select auth.uid()) and m.role = any(p_roles));
$$;
revoke all on function private.is_member(uuid) from public;
revoke all on function private.has_role(uuid, public.member_role[]) from public;
grant usage on schema private to authenticated;
grant execute on function private.is_member(uuid) to authenticated;
grant execute on function private.has_role(uuid, public.member_role[]) to authenticated;

alter table public.tenants enable row level security;
alter table public.memberships enable row level security;
alter table public.capabilities enable row level security;
alter table public.value_streams enable row level security;
alter table public.documents enable row level security;
alter table public.proposed_actions enable row level security;
alter table public.audit_log enable row level security;
alter table public.connector_tokens enable row level security;

-- tenants
create policy tenants_select on public.tenants for select to authenticated
  using ((select private.is_member(id)));
create policy tenants_insert on public.tenants for insert to authenticated
  with check (created_by = (select auth.uid()));
create policy tenants_update on public.tenants for update to authenticated
  using ((select private.has_role(id, array['owner','admin']::public.member_role[])))
  with check ((select private.has_role(id, array['owner','admin']::public.member_role[])));
create policy tenants_delete on public.tenants for delete to authenticated
  using ((select private.has_role(id, array['owner']::public.member_role[])));

-- memberships: see your tenants' members; owners/admins manage
create policy memberships_select on public.memberships for select to authenticated
  using ((select private.is_member(tenant_id)));
create policy memberships_insert on public.memberships for insert to authenticated
  with check ((select private.has_role(tenant_id, array['owner','admin']::public.member_role[])));
create policy memberships_update on public.memberships for update to authenticated
  using ((select private.has_role(tenant_id, array['owner','admin']::public.member_role[])))
  with check ((select private.has_role(tenant_id, array['owner','admin']::public.member_role[])));
create policy memberships_delete on public.memberships for delete to authenticated
  using ((select private.has_role(tenant_id, array['owner','admin']::public.member_role[])));

-- Bootstrap: creator becomes owner of a new tenant
create or replace function private.add_creator_as_owner()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.memberships (tenant_id, user_id, role) values (new.id, new.created_by, 'owner');
  return new;
end $$;
create trigger tenants_add_owner after insert on public.tenants
  for each row execute function private.add_creator_as_owner();

-- Standard tenant-owned tables: members read; members+ write; viewers read-only
do $$
declare t text;
begin
  foreach t in array array['capabilities','value_streams','documents'] loop
    execute format('create policy %I on public.%I for select to authenticated using ((select private.is_member(tenant_id)))', t||'_select', t);
    execute format('create policy %I on public.%I for insert to authenticated with check ((select private.has_role(tenant_id, array[''owner'',''admin'',''member'']::public.member_role[])))', t||'_insert', t);
    execute format('create policy %I on public.%I for update to authenticated using ((select private.has_role(tenant_id, array[''owner'',''admin'',''member'']::public.member_role[]))) with check ((select private.has_role(tenant_id, array[''owner'',''admin'',''member'']::public.member_role[])))', t||'_update', t);
    execute format('create policy %I on public.%I for delete to authenticated using ((select private.has_role(tenant_id, array[''owner'',''admin'']::public.member_role[])))', t||'_delete', t);
  end loop;
end $$;

-- proposed_actions: members propose; only owner/admin approve (BC-F1); no delete
create policy actions_select on public.proposed_actions for select to authenticated
  using ((select private.is_member(tenant_id)));
create policy actions_insert on public.proposed_actions for insert to authenticated
  with check ((select private.has_role(tenant_id, array['owner','admin','member']::public.member_role[])) and status = 'pending');
create policy actions_update on public.proposed_actions for update to authenticated
  using ((select private.has_role(tenant_id, array['owner','admin']::public.member_role[])))
  with check ((select private.has_role(tenant_id, array['owner','admin']::public.member_role[])));

-- audit_log: readable by owner/admin; append-only (no update/delete policies; also revoke privileges)
create policy audit_select on public.audit_log for select to authenticated
  using ((select private.has_role(tenant_id, array['owner','admin']::public.member_role[])));
create policy audit_insert on public.audit_log for insert to authenticated
  with check ((select private.is_member(tenant_id)));
revoke update, delete, truncate on public.audit_log from authenticated, anon;

-- connector_tokens: no client access at all; server (service role) only
revoke all on public.connector_tokens from authenticated, anon;
-- no policies = deny for non-bypass roles
