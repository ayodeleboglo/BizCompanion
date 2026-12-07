-- DRAFT: never executed. Test on a scratch Supabase project. Source: BIZCOMPANION_MASTER_SPEC.md Sec 5.3
create schema if not exists private;
create extension if not exists vector;
create type public.member_role as enum ('founder','owner','administrator','executive','manager','employee','analyst','external_advisor');

create table public.portfolios (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);
create table public.companies (
  id uuid primary key default gen_random_uuid(),
  portfolio_id uuid not null references public.portfolios(id),
  name text not null,
  jurisdiction text,
  created_at timestamptz not null default now()
);
create table public.business_units (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  unique (company_id, id)
);
create table public.portfolio_members (
  portfolio_id uuid not null references public.portfolios(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.member_role not null,
  primary key (portfolio_id, user_id)
);
create table public.company_members (
  company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.member_role not null,
  primary key (company_id, user_id)
);
create index on public.company_members (user_id, company_id);
create index on public.portfolio_members (user_id, portfolio_id);
create index on public.companies (portfolio_id);

create or replace function private.can_access_company(p_company uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.company_members m where m.company_id = p_company and m.user_id = (select auth.uid()))
      or exists (select 1 from public.companies c join public.portfolio_members pm on pm.portfolio_id = c.portfolio_id
                 where c.id = p_company and pm.user_id = (select auth.uid()) and pm.role in ('founder','owner'));
$$;
create or replace function private.company_role_in(p_company uuid, p_roles public.member_role[])
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.company_members m where m.company_id = p_company and m.user_id = (select auth.uid()) and m.role = any(p_roles))
      or exists (select 1 from public.companies c join public.portfolio_members pm on pm.portfolio_id = c.portfolio_id
                 where c.id = p_company and pm.user_id = (select auth.uid()) and pm.role in ('founder','owner'));
$$;
create or replace function private.portfolio_role_in(p_portfolio uuid, p_roles public.member_role[])
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.portfolio_members pm where pm.portfolio_id = p_portfolio and pm.user_id = (select auth.uid()) and pm.role = any(p_roles));
$$;
revoke all on function private.can_access_company(uuid), private.company_role_in(uuid, public.member_role[]), private.portfolio_role_in(uuid, public.member_role[]) from public;
grant usage on schema private to authenticated;
grant execute on function private.can_access_company(uuid), private.company_role_in(uuid, public.member_role[]), private.portfolio_role_in(uuid, public.member_role[]) to authenticated;

alter table public.portfolios enable row level security;
alter table public.companies enable row level security;
alter table public.business_units enable row level security;
alter table public.portfolio_members enable row level security;
alter table public.company_members enable row level security;

create policy portfolios_select on public.portfolios for select to authenticated
  using ((select private.portfolio_role_in(id, array['founder','owner','administrator','executive','analyst']::public.member_role[])));
create policy portfolios_insert on public.portfolios for insert to authenticated with check (created_by = (select auth.uid()));
create policy companies_select on public.companies for select to authenticated using ((select private.can_access_company(id)));
create policy companies_insert on public.companies for insert to authenticated
  with check ((select private.portfolio_role_in(portfolio_id, array['founder','owner']::public.member_role[])));
create policy companies_update on public.companies for update to authenticated
  using ((select private.company_role_in(id, array['founder','owner','administrator']::public.member_role[])))
  with check ((select private.company_role_in(id, array['founder','owner','administrator']::public.member_role[])));
create policy bu_all_select on public.business_units for select to authenticated using ((select private.can_access_company(company_id)));
create policy bu_write on public.business_units for all to authenticated
  using ((select private.company_role_in(company_id, array['founder','owner','administrator']::public.member_role[])))
  with check ((select private.company_role_in(company_id, array['founder','owner','administrator']::public.member_role[])));
create policy cm_select on public.company_members for select to authenticated using ((select private.can_access_company(company_id)));
create policy cm_write on public.company_members for all to authenticated
  using ((select private.company_role_in(company_id, array['founder','owner','administrator']::public.member_role[])))
  with check ((select private.company_role_in(company_id, array['founder','owner','administrator']::public.member_role[])));
-- Privilege-escalation guard (add before use): trigger preventing a user from granting a role above their own or editing their own membership.
create policy pm_select on public.portfolio_members for select to authenticated
  using (user_id = (select auth.uid()) or (select private.portfolio_role_in(portfolio_id, array['founder','owner']::public.member_role[])));
create policy pm_write on public.portfolio_members for all to authenticated
  using ((select private.portfolio_role_in(portfolio_id, array['founder']::public.member_role[])))
  with check ((select private.portfolio_role_in(portfolio_id, array['founder']::public.member_role[])));

-- Bootstrap: creator becomes portfolio founder (trigger, security definer)
create or replace function private.portfolio_creator_founder() returns trigger language plpgsql security definer set search_path = '' as $$
begin insert into public.portfolio_members values (new.id, new.created_by, 'founder'); return new; end $$;
create trigger portfolio_creator_founder after insert on public.portfolios for each row execute function private.portfolio_creator_founder();

-- Immutable event store (BC-F25)
create table public.business_events (
  event_id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  event_type text not null,
  source_id text not null,
  occurred_at timestamptz not null,
  received_at timestamptz not null default now(),
  correlation_id uuid,
  causation_id uuid,
  actor_id uuid,
  schema_version int not null default 1,
  classification text not null default 'internal',
  idempotency_key text not null,
  payload jsonb not null,
  unique (company_id, source_id, idempotency_key)
);
create index on public.business_events (company_id, occurred_at desc);
alter table public.business_events enable row level security;
create policy ev_select on public.business_events for select to authenticated using ((select private.can_access_company(company_id)));
-- Inserts only via server (service role) so ingestion enforces idempotency and scope; no update/delete policies.
revoke update, delete, truncate on public.business_events from authenticated, anon;

-- Knowledge items with provenance (BC-F26)
create table public.knowledge_items (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  kind text not null,
  statement text not null,
  status text not null default 'proposed' check (status in ('proposed','verified','rejected','superseded','expired','disputed')),
  confidence numeric check (confidence between 0 and 1),
  source_ref text not null,
  source_type text not null,
  extraction_method text not null,
  model_id text,
  observed_at timestamptz not null default now(),
  reviewed_by uuid,
  supersedes uuid references public.knowledge_items(id),
  embedding vector(1536),
  unique (company_id, id)
);
create index on public.knowledge_items (company_id, status);
alter table public.knowledge_items enable row level security;
create policy ki_select on public.knowledge_items for select to authenticated using ((select private.can_access_company(company_id)));
create policy ki_insert on public.knowledge_items for insert to authenticated
  with check ((select private.company_role_in(company_id, array['founder','owner','administrator','executive','manager','analyst']::public.member_role[])) and status = 'proposed');
create policy ki_update on public.knowledge_items for update to authenticated
  using ((select private.company_role_in(company_id, array['founder','owner','administrator','executive']::public.member_role[])))
  with check ((select private.company_role_in(company_id, array['founder','owner','administrator','executive']::public.member_role[])));

-- Portfolio snapshots (derived aggregates for cross-company views, BC-F15/F23)
create table public.portfolio_snapshots (
  id uuid primary key default gen_random_uuid(),
  portfolio_id uuid not null references public.portfolios(id) on delete cascade,
  company_id uuid not null references public.companies(id) on delete cascade,
  taken_at timestamptz not null default now(),
  metrics jsonb not null
);
alter table public.portfolio_snapshots enable row level security;
create policy ps_select on public.portfolio_snapshots for select to authenticated
  using ((select private.portfolio_role_in(portfolio_id, array['founder','owner']::public.member_role[])));
-- written by server jobs only (service role).

-- Preference learning (BC-F22): per founder and company, never shared across portfolios
create table public.preference_signals (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  signal text not null check (signal in ('accepted','edited','rejected')),
  subject_type text not null,
  detail jsonb,
  created_at timestamptz not null default now()
);
alter table public.preference_signals enable row level security;
create policy prefs_own on public.preference_signals for select to authenticated using (user_id = (select auth.uid()) and (select private.can_access_company(company_id)));
