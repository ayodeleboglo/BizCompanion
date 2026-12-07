-- LEGACY v2 DRAFT (tenant_id model, superseded by ADR-0008). Never executed. To migrate: rename tenant_id->company_id and use can_access_company/company_role_in.
-- Biz Companion: value network, value streams, scorecards, OKRs, proposals. Depends on 001. Draft: test first.
-- Make tenant-scoped composite foreign keys possible on existing tables
alter table public.value_streams add column if not exists description text;
alter table public.value_streams add column if not exists origin text not null default 'founder' check (origin in ('founder','assistant','imported'));
alter table public.capabilities add column if not exists origin text not null default 'founder' check (origin in ('founder','assistant','imported'));
alter table public.value_streams add constraint value_streams_tenant_id_uq unique (tenant_id, id);
alter table public.capabilities add constraint capabilities_tenant_id_uq unique (tenant_id, id);

create table public.actors (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name text not null,
  kind text not null check (kind in ('company','customer','supplier','partner','regulator','community','environment','employee','investor')),
  origin text not null default 'founder' check (origin in ('founder','assistant','imported')),
  unique (tenant_id, id)
);
create table public.roles (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  actor_id uuid not null,
  name text not null,
  unique (tenant_id, id),
  foreign key (tenant_id, actor_id) references public.actors (tenant_id, id) on delete cascade
);
create table public.value_propositions (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  name text not null,
  description text,
  provider_role_id uuid not null,
  recipient_role_id uuid not null,
  unique (tenant_id, id),
  foreign key (tenant_id, provider_role_id) references public.roles (tenant_id, id),
  foreign key (tenant_id, recipient_role_id) references public.roles (tenant_id, id)
);
create table public.deliverable_flows (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  from_role_id uuid not null,
  to_role_id uuid not null,
  deliverable text not null,
  value_proposition_id uuid,
  foreign key (tenant_id, from_role_id) references public.roles (tenant_id, id),
  foreign key (tenant_id, to_role_id) references public.roles (tenant_id, id),
  foreign key (tenant_id, value_proposition_id) references public.value_propositions (tenant_id, id)
);
alter table public.value_streams add column if not exists value_proposition_id uuid;
alter table public.value_streams add constraint value_streams_vp_fk
  foreign key (tenant_id, value_proposition_id) references public.value_propositions (tenant_id, id);

create table public.processes (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name text not null,
  bpmn_ref text,
  unique (tenant_id, id)
);
create table public.activities (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  value_stream_id uuid not null,
  seq int not null,
  name text not null,
  capability_id uuid,
  process_id uuid,
  unique (tenant_id, id),
  unique (value_stream_id, seq),
  foreign key (tenant_id, value_stream_id) references public.value_streams (tenant_id, id) on delete cascade,
  foreign key (tenant_id, capability_id) references public.capabilities (tenant_id, id),
  foreign key (tenant_id, process_id) references public.processes (tenant_id, id)
);

create table public.scorecards (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name text not null,
  template text not null check (template in ('classic','sustainability_theme','tbl','custom')),
  unique (tenant_id, id)
);
create table public.perspectives (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  scorecard_id uuid not null,
  name text not null,
  kind text not null check (kind in ('financial','customer','process','learning','outcomes','stakeholders','enablers','custom')),
  sort int not null default 0,
  unique (tenant_id, id),
  foreign key (tenant_id, scorecard_id) references public.scorecards (tenant_id, id) on delete cascade
);
create table public.objectives (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  perspective_id uuid not null,
  title text not null,
  tbl_dimension text check (tbl_dimension in ('economic','environmental','social')),
  unique (tenant_id, id),
  foreign key (tenant_id, perspective_id) references public.perspectives (tenant_id, id) on delete cascade
);
create table public.measures (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  name text not null,
  unit text,
  kind text not null check (kind in ('lagging','leading')),
  direction text not null default 'higher_better' check (direction in ('higher_better','lower_better')),
  tbl_dimension text check (tbl_dimension in ('economic','environmental','social')),
  target numeric,
  objective_id uuid,
  value_stream_id uuid,
  activity_id uuid,
  capability_id uuid,
  value_proposition_id uuid,
  unique (tenant_id, id),
  foreign key (tenant_id, objective_id) references public.objectives (tenant_id, id),
  foreign key (tenant_id, value_stream_id) references public.value_streams (tenant_id, id),
  foreign key (tenant_id, activity_id) references public.activities (tenant_id, id),
  foreign key (tenant_id, capability_id) references public.capabilities (tenant_id, id),
  foreign key (tenant_id, value_proposition_id) references public.value_propositions (tenant_id, id)
);
create table public.measure_values (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  measure_id uuid not null,
  value numeric not null,
  observed_at timestamptz not null default now(),
  source text not null,
  is_manual boolean not null default false,
  recorded_by uuid,
  foreign key (tenant_id, measure_id) references public.measures (tenant_id, id) on delete cascade
);

create table public.okr_cycles (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name text not null,
  starts_on date not null,
  ends_on date not null,
  unique (tenant_id, id)
);
create table public.okr_objectives (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  cycle_id uuid not null,
  title text not null,
  scorecard_objective_id uuid,
  unique (tenant_id, id),
  foreign key (tenant_id, cycle_id) references public.okr_cycles (tenant_id, id) on delete cascade,
  foreign key (tenant_id, scorecard_objective_id) references public.objectives (tenant_id, id)
);
create table public.key_results (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  okr_objective_id uuid not null,
  title text not null,
  measure_id uuid,
  start_value numeric,
  target_value numeric,
  current_value numeric,
  foreign key (tenant_id, okr_objective_id) references public.okr_objectives (tenant_id, id) on delete cascade,
  foreign key (tenant_id, measure_id) references public.measures (tenant_id, id)
);

-- Generic links (e.g. drives, realised_by). Polymorphic, so a trigger enforces same-tenant endpoints.
create table public.model_links (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  from_type text not null,
  from_id uuid not null,
  to_type text not null,
  to_id uuid not null,
  relation text not null
);
create or replace function private.link_table(p_type text) returns text
language sql immutable set search_path = '' as $$
  select case p_type
    when 'actor' then 'actors' when 'role' then 'roles' when 'value_proposition' then 'value_propositions'
    when 'value_stream' then 'value_streams' when 'activity' then 'activities' when 'capability' then 'capabilities'
    when 'process' then 'processes' when 'objective' then 'objectives' when 'measure' then 'measures'
    when 'okr_objective' then 'okr_objectives' when 'key_result' then 'key_results' end;
$$;
create or replace function private.check_link_tenant() returns trigger
language plpgsql security definer set search_path = '' as $$
declare ft text; tt text; t1 uuid; t2 uuid;
begin
  ft := private.link_table(new.from_type); tt := private.link_table(new.to_type);
  if ft is null or tt is null then raise exception 'unknown link type'; end if;
  execute format('select tenant_id from public.%I where id = $1', ft) into t1 using new.from_id;
  execute format('select tenant_id from public.%I where id = $1', tt) into t2 using new.to_id;
  if t1 is distinct from new.tenant_id or t2 is distinct from new.tenant_id then
    raise exception 'link endpoints must belong to the same tenant';
  end if;
  return new;
end $$;
create trigger model_links_check before insert or update on public.model_links
  for each row execute function private.check_link_tenant();

-- Assistant proposals (interactive model building, BC-F7)
create table public.model_proposals (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  session_id uuid not null,
  operations jsonb not null,
  rationale text,
  sources jsonb,
  confidence numeric check (confidence between 0 and 1),
  status text not null default 'draft' check (status in ('draft','approved','rejected','applied','stale')),
  created_by uuid,
  reviewed_by uuid,
  created_at timestamptz not null default now()
);

-- Indexes on tenant_id for every new table
do $$
declare t text;
begin
  foreach t in array array['actors','roles','value_propositions','deliverable_flows','processes','activities','scorecards','perspectives','objectives','measures','measure_values','okr_cycles','okr_objectives','key_results','model_links','model_proposals'] loop
    execute format('create index %I on public.%I (tenant_id)', t||'_tenant_idx', t);
  end loop;
end $$;
create index measure_values_measure_time_idx on public.measure_values (measure_id, observed_at desc);

-- RLS: members read; owner/admin/member write; owner/admin delete
do $$
declare t text;
begin
  foreach t in array array['actors','roles','value_propositions','deliverable_flows','processes','activities','scorecards','perspectives','objectives','measures','measure_values','okr_cycles','okr_objectives','key_results','model_links'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy %I on public.%I for select to authenticated using ((select private.is_member(tenant_id)))', t||'_select', t);
    execute format('create policy %I on public.%I for insert to authenticated with check ((select private.has_role(tenant_id, array[''owner'',''admin'',''member'']::public.member_role[])))', t||'_insert', t);
    execute format('create policy %I on public.%I for update to authenticated using ((select private.has_role(tenant_id, array[''owner'',''admin'',''member'']::public.member_role[]))) with check ((select private.has_role(tenant_id, array[''owner'',''admin'',''member'']::public.member_role[])))', t||'_update', t);
    execute format('create policy %I on public.%I for delete to authenticated using ((select private.has_role(tenant_id, array[''owner'',''admin'']::public.member_role[])))', t||'_delete', t);
  end loop;
end $$;

-- model_proposals: members create drafts; only owner/admin approve/reject (BC-F1, BC-F7); no deletes
alter table public.model_proposals enable row level security;
create policy proposals_select on public.model_proposals for select to authenticated
  using ((select private.is_member(tenant_id)));
create policy proposals_insert on public.model_proposals for insert to authenticated
  with check ((select private.has_role(tenant_id, array['owner','admin','member']::public.member_role[])) and status = 'draft');
create policy proposals_update on public.model_proposals for update to authenticated
  using ((select private.has_role(tenant_id, array['owner','admin']::public.member_role[])))
  with check ((select private.has_role(tenant_id, array['owner','admin']::public.member_role[])));
-- Note: measure_values.value is writable by members; for stricter integrity route ingestion through server functions.

-- Coverage view (BC-F13): measures per activity, runs with caller rights
create or replace view public.v_activity_coverage with (security_invoker = true) as
select a.tenant_id, a.id as activity_id, a.name, a.value_stream_id, count(m.id) as measure_count
from public.activities a
left join public.measures m on m.activity_id = a.id and m.tenant_id = a.tenant_id
group by a.tenant_id, a.id, a.name, a.value_stream_id;
