# BizCompanion Unified Master Specification (v3)
**Document ID:** BC-UNIFIED-001  **Date:** 2026-12-07  **Status:** Draft for multi-LLM review. Nothing here has been implemented, executed or validated.
**Integrates:** (1) the Perplexity pack v2 (value network, scorecard/TBL, OKR, interactive proposals, RLS, market research), (2) the ChatGPT Master Implementation Specification BC-MASTER-SPEC-001, (3) the Copilot Strategic Enhancement Pack.
**Repository:** https://github.com/ayodeleboglo/BizCompanion (blank at time of writing; template: SoftwareDevelopmentTemplate)

## 0. How to use this document
- **Reviewer LLMs:** read all of it, then return (a) defects and contradictions with section/ID, (b) SQL and SysML syntax/security review (neither was ever executed or parsed), (c) missing items, (d) proposed additions as amended sections. Mark anything unverified as "unverified"; do not invent facts, prices, APIs or versions.
- **Implementing agent:** use Section 16 (gated prompt). Do not build beyond the approved gate.
- **Authority order if parts conflict:** SysML v2 model and requirements register (Sec. 4) > accepted ADRs (Sec. 14) > this document's design sections > SQL/code. Never silently change a higher item; propose an ADR amendment.
- **Completion vocabulary:** Designed / Specified / Implemented / Tested / Validated / Deployed. Never claim a state without evidence (ChatGPT rule, adopted).

## 1. Product definition (unified)
**Positioning (Copilot, adopted):** BizCompanion is an AI-powered Business Operating System for founders. It builds and maintains a living model of how each business operates, and uses it to explain performance, find bottlenecks, support decisions and coordinate governed execution. The model is mostly invisible infrastructure; decision support is the product. It is not primarily an email, calendar or generic agent tool.

**Operating cycle (ChatGPT, adopted):** Understand -> Anticipate -> Decide -> Execute -> Improve.

**Five integrated capabilities:** (1) enterprise/business architecture, (2) operational intelligence, (3) executive/founder memory, (4) decision intelligence, (5) governed AI execution.

**Moat hypothesis (unverified):** Business Operating Graph + Decision Intelligence + Founder Memory + cross-company reasoning. Market research (Appendix D) found assistants (Motion, Reclaim, Fyxer, Lindy, suite AI) cover tasks and email, and enterprise-architecture tools (LeanIX, Ardoq, Bizzdesign) cover structure at large-enterprise prices, with no founder-priced product covering both. This must be validated by customer interviews before large investment.

**Success measures:** primary = founder decision quality (time saved, faster decisions, fewer missed commitments, bottleneck reduction, goal achievement; Copilot). Secondary = ChatGPT's product metrics (onboarding time, % context auto-discovered, extraction accuracy, % recommendations with evidence, intelligence cost per company, integration reliability, workflow completion). Model completeness is a quality metric only.

## 2. Reconciliation log (where the three sources differed)
| # | Issue | Resolution |
|---|---|---|
| R1 | Tenant = company (ours) vs Founder > Portfolio > Company > BU (ChatGPT) | Adopt ChatGPT hierarchy. Company is the data-isolation boundary; portfolio is an ownership/aggregation boundary. See Sec. 5. Supersedes ADR-0004. |
| R2 | Cross-company reasoning (Copilot) vs "AI retrieval never crosses tenants" (ChatGPT) | Cross-company access only inside a portfolio the user owns/founds, via derived portfolio snapshots, never raw retrieval; denied to co-owners of single companies, investors, advisors. ADR-0018. |
| R3 | Phase 1 content: model foundation (ours/ChatGPT) vs email+calendar+brief+memory (Copilot) | Copilot MVP value first, on top of ChatGPT tenancy foundation. Sec. 12. |
| R4 | `activity_events` (Copilot) vs `business_events` (ChatGPT) | One immutable `business_events` table (ChatGPT schema). |
| R5 | Our `model_proposals` vs ChatGPT knowledge statuses (proposed/verified/...) | Both: proposals govern changes to the architecture model; knowledge statuses govern facts. Same approval engine. |
| R6 | ChatGPT omits value network/VDML mapping, TBL scorecard, OKR link, KPI-to-stream mapping | Retained as Business Architecture + Performance domain content (Sec. 7, Appendices A-C). |
| R7 | ChatGPT omits learning loop, attention engine, founder-time allocation, cross-company bottlenecks | Added (BC-F22, F15, F23; Sec. 9). |
| R8 | ChatGPT: agent implements everything incl. frontend vs ADR-0003: Lovable owns frontend, Claude backend | Ownership split retained. |
| R9 | "Do not assume stack" (ChatGPT) vs our Supabase decision | Supabase + Postgres + pgvector stays the working baseline, subject to the Phase 0 validation spikes. ADR-0002. |
| R10 | One-shot Phases 0-5 vs validate each phase | Gated phases with evidence and human approval between gates. |
| R11 | `tenant_id` columns in SQL v2 | Rename to `company_id`; add portfolio tables; see Sec. 5.3 and Appendix B migration note. |
| R12 | ADR numbering | 0001-0007 ours, 0008-0017 ChatGPT (ten approved), 0018-0019 proposed here. |

## 3. Scope, stakeholders, boundary
Stakeholders: founder, owner, executive, manager, employee, external advisor, accountant, partner, platform admin, operations admin, AI provider, integration provider. External systems: mail, calendar, CRM, accounting, payments, documents, project tools, communications, LLM providers, analytics, infrastructure. No external system gets unrestricted access; connectors are adapters with scoped tokens.

## 4. Requirements register (unified)
Source: V = Perplexity v2, C = Copilot, G = ChatGPT. IDs are stable; SysML, SQL, tests and ADRs must cite them.
### Functional
| ID | Requirement | Src |
|---|---|---|
| BC-F1 | Irreversible/consequential AI actions require explicit approval by an authorised human. | V,G |
| BC-F2 | Ingest events from mail, calendar, accounting, CRM (and later others) through governed connectors. | V,G |
| BC-F3 | Each company has its own isolated model and data. | V,G |
| BC-F4 | Generate context, DFD, process diagrams from stored data. | V |
| BC-F5 | Value network per company (actors, roles, propositions, deliverable flows), VDML-aligned. | V,G |
| BC-F6 | Value streams as ordered activities realised by capabilities and processes. | V,G |
| BC-F7 | Interactive model building: propose, preview diff, approve, apply; assistant never writes model tables directly. | V,C |
| BC-F8 | Scorecards with configurable perspectives: classic, sustainability-themed, triple bottom line. | V |
| BC-F9 | Map streams/activities/capabilities/propositions to scorecard objectives and measures. | V |
| BC-F10 | KPIs with owner, definition, source, baseline, target, direction, lagging/leading, TBL tag, thresholds. | V,G |
| BC-F11 | OKR cycles linked to scorecard objectives and measures. | V,G |
| BC-F12 | Measure actuals with source and timestamp. | V |
| BC-F13 | Coverage report of unmeasured elements. | V |
| BC-F14 | Generate value network, value stream, capability, strategy-map views. | V |
| BC-F15 | Cross-company executive portfolio dashboard (health, trend, risks, pending approvals, blocked initiatives, attention index). | C |
| BC-F16 | Founder Memory Graph: commitments, decisions, relationships, goals, context, deferred ideas. | C,G |
| BC-F17 | Decision registry: rationale, alternatives, assumptions, owner, expected outcome, review date, lifecycle. | C,G |
| BC-F18 | Scenario planning / what-if with KPI, revenue, staffing, risk impact. | C,G |
| BC-F19 | Daily executive brief including "if you do only three things today". | C |
| BC-F20 | Auto-infer and propose model elements from connected systems, with evidence. | C,G |
| BC-F21 | Explainable outputs: claim, confidence, evidence, assumptions, missing evidence. | C,G |
| BC-F22 | Learn from approvals, edits and rejections (preference memory), within privacy limits. | C |
| BC-F23 | Portfolio-wide bottleneck detection across companies within one portfolio. | C |
| BC-F24 | Hierarchy Founder > Portfolio > Company > Business Unit; users can belong to many companies with different roles. | G |
| BC-F25 | Immutable event store with idempotent processing, replay, dead-letter handling, correlation. | G |
| BC-F26 | Knowledge items with provenance and status (proposed, verified, rejected, superseded, expired, disputed); inference never becomes fact silently. | G |
| BC-F27 | Business digital twin distinguishing intended, observed, inferred, forecast, target state. | G |
| BC-F28 | Risk register: assessments, controls, mitigations. | G |
| BC-F29 | Specialised AI responsibilities through a central orchestrator and model gateway; agents cannot bypass authorisation. | G |
| BC-F30 | AI action classes A-F with matching controls; class E/F need explicit authorisation. | G |
| BC-F31 | Governed workflows with validated state machine (draft ... completed/failed/cancelled/rejected), approvals, retries, outcome verification. | G |
| BC-F32 | Connector lifecycle: authorise, token refresh, scope, sync, rate limit, retry, audit, revoke. | G |
| BC-F33 | Three logically separated environments: production, administration/control, operations/observability. | G |
| BC-F34 | Data governance: classification, retention, deletion, export, consent, PII handling. | G |
| BC-F35 | Initiatives and tracking from approved decisions to outcomes; decision and assumption accuracy reports. | C,G |
### Non-functional
| ID | Requirement | Src |
|---|---|---|
| BC-N1 | Tenant (company) isolation enforced in the database and server-side; frontend restrictions insufficient. | V,G |
| BC-N2 | Immutable audit of agent actions, proposals, approvals, admin actions. | V,G |
| BC-N3 | Least-privilege OAuth scopes. | V |
| BC-N4 | Traces, metrics, logs from all services; SLOs; cost allocation. | V,G |
| BC-N5 | Every measure value stores source, timestamp, manual flag. | V |
| BC-N6 | Model elements record origin and are versioned. | V |
| BC-N7 | No invented numbers; environmental/social figures must cite stored sources. | V |
| BC-N8 | AI security: retrieved content untrusted; tool permissions enforced outside the model; structured output validation; model/prompt versions recorded; no cross-company retrieval except under BC-F15/F23 rules. | G |
| BC-N9 | Privacy: no claim of regulatory compliance without documented controls and assessment. | G |
| BC-N10 | Backup, recovery objectives and tested restore. | G |
| BC-N11 | Cost governance: per-company AI cost tracking and limits. | V,G |
| BC-N12 | API: versioned OpenAPI, typed schemas, idempotency, rate limits, consistent errors. | G |
| BC-N13 | Traceability: Requirement -> SysML -> UML -> domain object -> API/DB -> test -> evidence. | G |

## 5. Tenancy and access (supersedes ADR-0004)
### 5.1 Model
Founder > Portfolio > Company > BusinessUnit > Function > Process. A user may own several portfolios; a portfolio holds companies; a user may be a member of companies in other portfolios with different roles. Roles: founder, owner, administrator, executive, manager, employee, analyst, external_advisor; platform roles (platform_administrator, operations_administrator) are separate, never ordinary business roles.
### 5.2 Isolation rules
1. **Company** is the isolation boundary: every company-owned row has `company_id`; RLS enforces; composite FKs `(company_id, id)` prevent cross-company references.
2. Membership exists at company level (`company_members`) and portfolio level (`portfolio_members`). Portfolio founders/owners get implicit access to companies inside their portfolio.
3. Cross-company reads (portfolio dashboard, bottleneck detection) use only `portfolio_snapshots` (derived aggregates written by server jobs) and only for portfolio founders/owners. External advisors, investors, co-owners of one company and employees never get portfolio-level access.
4. AI retrieval is scoped to one company unless the task is an explicit portfolio task executed under a portfolio-level principal; prompts never mix raw data of different companies.
5. Service-role key: server jobs only, always with explicit company/portfolio scope. Platform admins cannot read business data without a logged, time-boxed break-glass grant.
### 5.3 Core SQL (unified tenancy; DRAFT, never executed)
```sql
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
```
Apply the same pattern (company_id, RLS, composite FKs, denial tests) to every table in Sec. 6. Appendix B (v2 SQL) uses `tenant_id`; rename to `company_id` and replace `private.is_member/has_role` with `can_access_company/company_role_in` when migrating.

## 6. Domain architecture and data
**Bounded contexts (ChatGPT 15, adopted):** Identity, Access Control, Portfolio, Company, Business Architecture, Business Knowledge, Integration, Event Management, Performance, Decision Intelligence, AI Orchestration, Workflow, Risk, Administration, Operations. Logical layers (experience, business context, intelligence, orchestration, execution, data/integration, platform) are NOT separate microservices. Start as a modular monolith (Supabase + edge functions + one worker service when needed).
**Tables by domain (target):**
- Identity/org: users(auth), portfolios, companies, business_units, portfolio_members, company_members, permissions, access_policies, tenant_configuration.
- Business architecture (Appendix B): actors, roles, value_propositions, deliverable_flows, value_streams, activities, capabilities, processes, business_models, customer_segments, revenue_streams, resources, stakeholders, model_links, model_proposals.
- Knowledge: knowledge_items, knowledge_relationships, knowledge_sources, evidence_records, knowledge_versions, verification_records, founder_memory (commitments, goals, deferred ideas as typed knowledge items).
- Events: business_events, event_sources, event_types, event_processing_records, event_failures (dead letter).
- Performance: measures (KPIs), measure_values, targets, scorecards, perspectives, objectives, okr_cycles, okr_objectives, key_results.
- Decisions: decisions, decision_options, scenarios, assumptions, decision_evidence, decision_approvals, decision_reviews.
- AI: agent_definitions, agent_tasks, agent_runs, model_policies, prompt_versions, ai_evaluations, ai_cost_records, preference_signals.
- Execution: workflow_definitions, workflow_instances, tasks, task_assignments, approvals, execution_records, outcome_records, initiatives.
- Risk: risks, risk_assessments, controls, mitigations.
- Operations: service_definitions, service_health_records, incidents, alerts, audit_records, cost_records.
Build tables per phase, not all at once.
**Aggregates (initial):** Portfolio, Company, BusinessModel, BusinessProcess, KnowledgeItem, Decision, WorkflowInstance, Risk. Avoid a Company mega-aggregate.

## 7. Business architecture, value network and strategy layer
- VDML-aligned value network: actors, roles, value propositions, deliverable (value) flows, collaborations, resources, capabilities (not interchangeable with processes), activities. Stored relationally (ADR-0005); VDML XMI and diagrams are generated views.
- Value streams = ordered activities realised by capabilities and processes.
- Scorecard templates per company: classic, sustainability_theme, tbl (Outcomes, Stakeholders, Processes, Enablers; per the HBS triple-bottom-line proposal), custom. KPIs, OKRs and scorecard objectives link to the same model elements (ADR-0006).
- Mapping rules, worked example: Appendix C. Coverage report: BC-F13.
- Environmental/social figures: manual or sourced; provenance mandatory; never invented.

## 8. Knowledge, memory, events, digital twin
- **Provenance fields (every important fact):** source id/type/location, source and observation timestamps, entity, company, extraction method, model id, confidence, verification status, reviewer, version history.
- **Founder Memory Graph (Copilot):** typed knowledge items and relationships for relationships (customers, suppliers, advisors, investors, partners), commitments (promises, follow-ups), strategic intent (goals, initiatives, deferred ideas), historical context (decisions, assumptions, lessons). Example output: recalls past decisions with their reasons. Retrieval = relational + pgvector, company-scoped.
- **Events:** immutable, corrected by additional events; idempotent processing; replay controlled; dead-letter handling; Postgres first, no broker until justified (ADR-0009).
- **Models are derived from events + approved knowledge.** Raw history never rewritten.
- **Digital twin (ADR-0016):** state kinds intended / observed / inferred / forecast / target, time-aware, each with source; forecasts never shown as actuals.
- **Explainability (BC-F21):** every recommendation carries claim, confidence, evidence list, assumptions, missing evidence (JSON contract, Appendix E).

## 9. Intelligence, decisions, AI orchestration
### 9.1 Daily brief and attention engine (Copilot)
Daily brief: urgent email, key meetings, KPI anomalies, OKR status, pending approvals, customer risks, cash warnings, recommendations, and "if you do only three things today". Attention engine answers "which company needs attention today and why", using health score, trend, risk, pending approvals, blocked initiatives; resource insights such as calendar time vs profit contribution, revenue per founder hour, meetings vs execution ratio (needs calendar + accounting data; unverified feasibility).
### 9.2 Decision intelligence (ADR-0012)
Decision lifecycle with options, assumptions, evidence, constraints, risks, approvals, execution plan, actual outcome, review date, lessons learned; scenario comparison; assumption-accuracy and decision-quality reports.
### 9.3 AI orchestration (ADR-0011)
Eight initial responsibilities: Business Discovery, Business Architecture, Knowledge Management, Performance Intelligence, Risk Intelligence, Decision Intelligence, Planning, Execution Coordination. Each declares objective, I/O contracts, tools, data scope, model policy, prompt version, confidence requirement, retry, cost limit, audit, approval need. Implement as a central orchestrator with roles, NOT as separate services. Provider-agnostic model gateway handles routing, structured outputs, tokens/cost, retry/timeout/fallback, evaluation, policy enforcement.
### 9.4 Authority classes
A read/summarise; B analyse/infer (evidence+confidence); C recommend (explanation+evidence); D prepare actions (human review); E execute approved actions (explicit authorisation); F consequential (strong approval, or unavailable). Enforcement outside the model.
### 9.5 Interactive model building and learning loop
Interactive loop (Appendix A): scope, elicit, enrich, propose, preview, decide, apply under the user's JWT, check coverage. Learning loop (BC-F22): store accept/edit/reject signals per user and company; use them to rank future proposals, KPI suggestions and brief content; never train on or share across companies/portfolios; user can view and reset the signals.

## 10. Workflow and execution (ADR-0013)
Lifecycle: draft, submitted, pending_approval, approved, scheduled, executing, completed, failed, cancelled, rejected; server-validated transitions. Every external action needs authenticated actor or authorised system process, authorisation decision, defined scope, audit record, idempotency, error and verification strategy. Postgres-based workflow first; Temporal or similar only when long-running needs are demonstrated (edge-function limits are a Phase 0 spike).

## 11. Environments, operations, security, governance
- **Environments (ADR-0014):** production, administration/control, operations/observability, logically separated at first with an upgrade path. Operations sees minimised telemetry, not business data. Admin uses privileged access and is audited. Dev/staging/prod pipelines per Appendix F.
- **Observability and cost (ADR-0017):** OpenTelemetry, metrics/logs/traces, SLOs, alerts, per-company AI cost allocation, recovery objectives, restore tests.
- **Security:** authN/authZ, RLS, resource checks, session security, secrets management, encryption in transit/at rest, audit, rate limiting, input/output validation, dependency scanning, gitleaks. STRIDE threat model covering tenant breach, privilege escalation, credential theft, API abuse, leakage, prompt injection, tool misuse, insecure integrations, malicious uploads, data poisoning, event replay, workflow abuse, insiders, supply chain.
- **Privacy/governance (ADR-0015):** classification, retention, deletion, consent, connector authorisation, export, PII, AI provider data handling. Legal obligations depend on geography/customers: unverified, needs counsel.
- **Known external risk (unverified):** Google may require OAuth app verification (and possibly a security assessment) for restricted email scopes; confirm early.

## 12. Phased roadmap (re-sequenced; each phase is a gate)
| Phase | Theme | Main deliverables | Gate evidence |
|---|---|---|---|
| 0 | Governance and validation | Repo assessment; requirements baseline; SysML v2 model + toolchain check; ADRs; domain and security architecture; API standards; test strategy; traceability matrix; spikes: Lovable subfolder sync, Supabase RLS + edge-function limits, Google OAuth verification, SysML/VDML/BPMN tooling; 8-10 founder interviews and pricing test | Spike reports; interview summary; approved backlog |
| 1 | Founder value MVP (Copilot order on ChatGPT tenancy) | Auth; founder, portfolio, company, memberships; RLS + tests; Gmail and Calendar connectors; business_events; daily brief; founder memory (commitments, decisions); auto-discovery proposals for one company's model; proposal approval workflow; audit log | RLS denial tests pass; connector revoke works; brief generated from real sandbox data; proposals never apply without approval |
| 2 | Connected business intelligence | CRM and accounting connectors; knowledge reconciliation; value network and streams; KPI engine; scorecards incl. TBL; OKRs; stream-to-scorecard mapping; coverage report; alerts; learning loop v1 | KPI values with provenance; coverage report; tenant tests extended |
| 3 | Strategy and decision intelligence | Decision registry, scenarios, assumptions, risk register, forecasting, decision reviews, portfolio dashboard, attention engine, cross-company bottleneck detection (snapshots only) | Decision lifecycle test; cross-company access tests (founder yes; advisor/co-owner no) |
| 4 | Governed execution | Workflows, tasks, approvals, agent execution controls, initiatives, outcome verification, resource management | State-machine, idempotency, duplicate-execution and retry tests |
| 5 | Enterprise-grade platform | Admin console, hardening, ops environment, advanced observability, DR and backup validation, compliance controls, cost governance, digital twin enhancements, portfolio optimisation | Restore test; security test report; SLO measurements |

## 13. Modelling and traceability
SysML v2 is the authoritative architecture model. Verify toolchain before choosing serialisation; do not present unvalidated syntax as valid (the Appendix D SysML was never parsed). Text sources: .sysml, .puml, .mmd, .bpmn; VDML as generated XMI (tooling risk). Required UML: use cases (23 listed by ChatGPT), class, component, sequence (14 flows), state machines (KnowledgeItem, Decision, WorkflowInstance, Task, Approval, IntegrationConnection, AgentRun, Risk), deployment (three environments). BPMN (17 processes), DFDs (context, level-1, detailed) with trust boundaries and sensitive data. Traceability: requirement -> SysML -> UML -> domain object -> API/DB -> test -> evidence, checked in CI (ADR-0001).

## 14. ADR register
| ADR | Title | Status | Note |
|---|---|---|---|
| 0001 | Modelling formats (text-first, XMI generated, CI validation) | Proposed | ours |
| 0002 | Tech stack: Supabase/Postgres/pgvector, Lovable UI, deferred worker service | Proposed | subject to Phase 0 spikes |
| 0003 | Lovable frontend / Claude backend workflow | Proposed | subfolder-sync spike |
| 0004 | Multi-tenancy | Superseded by 0008 | |
| 0005 | Value network and model graph storage | Proposed | feeds 0010 |
| 0006 | Scorecard, KPI, OKR model | Proposed | |
| 0007 | Assistant proposal workflow | Proposed | feeds 0011 |
| 0008 | Founder, Portfolio, Company tenancy | Approved scope | reconciled R1, R2 |
| 0009 | Event-driven ingestion, immutable store | Approved scope | `business_events` |
| 0010 | Unified business knowledge graph and memory | Approved scope | relational + pgvector first |
| 0011 | AI orchestration and specialised agents | Approved scope | central orchestrator |
| 0012 | Decision intelligence and scenarios | Approved scope | |
| 0013 | Controlled execution and workflows | Approved scope | |
| 0014 | Production / administration / operations environments | Approved scope | |
| 0015 | Data governance, provenance, retention, privacy | Approved scope | |
| 0016 | Business digital twin | Approved scope | |
| 0017 | Observability, reliability, cost governance | Approved scope | |
| 0018 | Portfolio-level cross-company access and aggregation | Proposed here | resolves R2 |
| 0019 | Founder preference learning loop and privacy limits | Proposed here | BC-F22 |
Each ADR file contains: status, context, decision, alternatives, consequences, security implications, requirements affected, implementation implications, verification criteria.

## 15. Testing and verification
Unit, domain, application-service, API/contract, database, RLS, integration, workflow, AI evaluation, security, performance, e2e, DR tests. Mandatory isolation tests: founder A vs founder B; company member vs other company; no self privilege escalation; API authorisation independent of frontend; workers enforce company context; AI retrieval cannot cross companies (except portfolio snapshots for founders); event processing preserves scope; admin access separate; advisor/co-owner/investor denied portfolio views; cross-company FK and link rejection; audit and event tables immutable. AI evaluation: accuracy, evidence attribution, confidence calibration, hallucination, prompt-injection resistance, unauthorised tool calls, schema compliance, cost per operation. Workflow tests: valid/invalid transitions, approvals, duplicate execution, retry, cancel, audit.

## 16. Gated implementation prompt (for Claude Code or similar)
```
You are the implementing engineer for BizCompanion. Controlling documents: BizCompanion-Unified-Master-Spec.md (this file). Authority order: SysML model and requirements register > accepted ADRs > design sections > code.
Context: the GitHub repo is blank except for the SoftwareDevelopmentTemplate structure. Treat the Appendices as a non-validated baseline, not as working code. Frontend is owned by Lovable (frontend/); you own supabase/, src/, tests/, infra/ and docs/models via PR. Use our own Supabase project, not Lovable Cloud.
Run ONLY the gate I name. Do not start the next gate.
GATE 0: (1) inspect the repo and confirm what exists; (2) produce a repository assessment and a dependency-ordered backlog for Phases 0-5; (3) run the Phase 0 spikes and report results with evidence; (4) write ADRs 0008-0019 as individual files; (5) produce a SysML v2 model that parses in the chosen toolchain (state the toolchain and parser output), or label it provisional; (6) stop and report.
For every gate report: files changed, capabilities implemented, migrations (with rollback), tests executed and results, requirement IDs satisfied, outstanding requirements, security risks, deployment instructions. Distinguish designed/specified/implemented/tested/validated/deployed. Never claim completion without evidence. No destructive changes without a migration and rollback strategy. Never invent APIs, versions or numbers. Cross-company access only via ADR-0018.
```
Later gates are issued one at a time (Phase 1, 2, ...), each referencing the previous gate report.

## 17. Open items (honest list)
- Repo BizCompanion is blank; template contents known only from its README.
- SQL (Sec. 5.3, App. B) and SysML (App. D) never executed or parsed; privilege-escalation guard on membership writes is noted but not written.
- VDML tooling and XMI generation unproven.
- Lovable subfolder/monorepo sync unverified.
- Google OAuth verification requirements unverified.
- Market figures and competitor prices come from vendor/analyst web pages and need verification.
- Demand for the architecture layer among solo founders is unvalidated.
- Environmental/social data will often be manual at first.

---
# APPENDICES (carried forward from the Perplexity pack v2; update `tenant_id` -> `company_id` per R11)

## Appendix A. Interactive model building and learning inputs

# How the assistant builds the model interactively

Principle: the stored rows are the source of truth; diagrams are generated views; the assistant only proposes changes (BC-F7).

## Loop
1. **Scope**: assistant asks which company (tenant) and which view to build first (value network, a value stream, capabilities, scorecard).
2. **Elicit**: guided questions, one topic at a time. Example order:
   - Who are the actors (customers, suppliers, partners, regulators, community, environment)?
   - What does each give and receive (deliverables and value propositions)?
   - For one value proposition, what are the stages (activities) from trigger to delivery?
   - Which capabilities and processes realise each stage?
   - What would tell you this stage works (measures)? Any environmental or social impact?
3. **Enrich (optional)**: with consent, read connected sources (invoices, CRM, calendar patterns, documents) to suggest candidates, each with provenance and a confidence score.
4. **Propose**: assistant writes a `model_proposals` row: a list of operations (add, update, link, remove) plus rationale, sources and confidence.
5. **Preview**: UI renders the proposed change as a diff on the generated diagram (new elements highlighted).
6. **Decide**: owner/admin approves, edits or rejects. Rejections are remembered so the assistant does not re-suggest them.
7. **Apply**: a server function applies approved operations under the user's own session, so RLS still protects every write. Origin is set (assistant-proposed, founder-approved). An audit entry is written.
8. **Check**: coverage report (BC-F13) shows gaps, which seed the next questions.
9. **Iterate**: repeat until coverage is acceptable; version snapshot taken at milestones.

## Guardrails
- Assistant output is a draft; nothing changes without approval.
- Proposals cite sources; low-confidence items are labelled.
- No environmental or social numbers without a stored source (BC-N7).
- Proposals expire if the model changed underneath them (stale check on apply).
- Per-tenant isolation: the assistant context contains only the active tenant's data.

## Proposal operation shape (JSON)
```json
{"ops":[
 {"op":"add","type":"actor","temp_id":"a1","data":{"name":"Retail clients","kind":"customer"}},
 {"op":"add","type":"value_proposition","data":{"name":"Fast onboarding","provider_role":"r1","recipient_role":"r2"}},
 {"op":"link","from":{"type":"activity","id":"..."},"to":{"type":"capability","id":"..."},"relation":"realised_by"}
]}
```
Allowed types: actor, role, value_proposition, deliverable_flow, value_stream, activity, capability, process, scorecard, perspective, objective, measure, okr_cycle, okr_objective, key_result.

## Appendix C. Value stream to scorecard mapping

# Mapping value streams to the balanced scorecard

## Mapping rules
| Model element | Scorecard target | Rule |
|---|---|---|
| Value proposition (to a recipient role) | Stakeholders perspective (classic: Customer) | Each proposition gets at least one measure of how the recipient experiences it. |
| Value stream outcome | Outcomes perspective (classic: Financial) | Stream-level results: economic, and where relevant environmental and social. |
| Activity in a stream | Processes perspective | Measure cycle time, quality, cost, resource use per activity. |
| Capability realising an activity | Enablers perspective (classic: Learning & Growth) | Measure maturity, skills, tooling, culture. |
| Deliverable flow between roles | Stakeholders or Processes | Volume, timeliness, satisfaction. |
| Environment / community actors | Outcomes (environmental / social) | Their impacts appear as TBL-tagged measures. |

Perspective sets are templates per tenant: `classic` (Financial, Customer, Process, Learning & Growth), `sustainability_theme` (classic with sustainability objectives in each perspective), `tbl` (Outcomes, Stakeholders, Processes, Enablers). The TBL template follows the Harvard Business School proposal.

## Strategy map reading
Enablers (capabilities) -> Processes (activities) -> Stakeholders (propositions) -> Outcomes (economic, environmental, social). Cause-and-effect links are stored as `model_links` with relation `drives`.

## KPI vs OKR placement
- Scorecard objectives and measures: stable, reviewed continuously/annually.
- OKR cycle: quarterly; key results may reference measures; OKR objectives reference the scorecard objective they advance.

## Worked example (illustrative, not sourced): solo consultancy, "Advisory delivery" stream
| Stage (activity) | Perspective | Example measure | Kind | TBL |
|---|---|---|---|---|
| Lead qualification | Processes | Qualified-lead conversion % | leading | economic |
| Proposal | Processes | Days from request to proposal | leading | economic |
| Delivery | Stakeholders | Client satisfaction score | lagging | social |
| Delivery | Processes | Travel km per engagement | leading | environmental |
| Invoicing | Outcomes | Days sales outstanding | lagging | economic |
| Whole stream | Outcomes | Gross margin % | lagging | economic |
| Capability: knowledge management | Enablers | Reusable assets created per quarter | leading | social |

## Data model hooks
`measures` carries direct links to `value_stream_id`, `activity_id`, `capability_id`, `value_proposition_id`, and `objective_id`, plus `tbl_dimension`. Coverage queries (BC-F13) use these links.

## Appendix B. SQL: value network, scorecards, OKRs, proposals (v2 draft, never executed)

````sql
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

````

## Appendix D. SysML v2 model (v2 draft, never parsed) and market research

````text
package BizCompanion {
  private import ScalarValues::*;

  // ---- Enumerations ----
  enum def TblDimension { enum economic; enum environmental; enum social; }
  enum def MeasureKind { enum lagging; enum leading; }
  enum def ScorecardTemplate { enum classic; enum sustainabilityTheme; enum tbl; enum custom; }
  enum def MemberRole { enum owner; enum admin; enum member; enum viewer; }
  enum def Origin { enum founder; enum assistant; enum imported; }

  // ---- Tenant and access ----
  part def Founder;
  part def Tenant { attribute name : String; }
  part def Membership { attribute role : MemberRole; }

  // ---- Value network (VDML-aligned) ----
  part def Actor { attribute name : String; attribute kind : String; attribute origin : Origin; }
  part def Role { attribute name : String; }
  part def ValuePropositionElement { attribute name : String; }
  part def DeliverableFlow { attribute deliverable : String; }
  part def ValueNetwork { part actors : Actor[0..*]; part roles : Role[0..*]; part propositions : ValuePropositionElement[0..*]; part flows : DeliverableFlow[0..*]; }

  // ---- Value streams, capabilities, processes ----
  part def Capability { attribute name : String; attribute maturity : Integer; }
  part def ProcessModel { attribute bpmnRef : String; }
  part def Activity { attribute seq : Integer; attribute name : String; }
  part def ValueStream { attribute name : String; part activities : Activity[1..*] ordered; }

  // ---- Measurement ----
  part def Measure { attribute name : String; attribute kind : MeasureKind; attribute dimension : TblDimension[0..1]; attribute target : Real[0..1]; }
  part def MeasureValue { attribute value : Real; attribute source : String; attribute isManual : Boolean; }
  part def Objective { attribute title : String; attribute dimension : TblDimension[0..1]; }
  part def Perspective { attribute name : String; part objectives : Objective[0..*]; }
  part def Scorecard { attribute template : ScorecardTemplate; part perspectives : Perspective[1..*]; }
  part def OkrCycle { attribute name : String; }
  part def OkrObjective { attribute title : String; }
  part def KeyResult { attribute title : String; }

  // ---- Assistant and proposals ----
  item def ActivityEvent { attribute source : String; attribute timestamp : String; }
  item def ProposedAction { attribute irreversible : Boolean; attribute rationale : String; }
  item def ModelProposal { attribute operations : String; attribute confidence : Real; attribute status : String; }
  item def ApprovalDecision { attribute approved : Boolean; }
  port def EventPort { in item event : ActivityEvent; }
  port def ProposalPort { out item proposal : ModelProposal; }
  port def ActionPort { out item action : ProposedAction; }
  port def ApprovalPort { in item decision : ApprovalDecision; }

  // ---- External systems ----
  part def MailCalendarProvider;
  part def AccountingSystem;
  part def CrmSystem;
  part def LlmProvider;

  // ---- Logical architecture ----
  part def ConnectorService { port events : ~EventPort; }
  part def ModelRepository {
    part network : ValueNetwork;
    part streams : ValueStream[0..*];
    part capabilities : Capability[0..*];
    part processes : ProcessModel[0..*];
  }
  part def ScorecardService {
    part scorecards : Scorecard[0..*];
    part measures : Measure[0..*];
    part values : MeasureValue[0..*];
    part cycles : OkrCycle[0..*];
  }
  part def DiagramGenerator;
  part def ReasoningEngine { port actions : ActionPort; port proposals : ProposalPort; }
  part def ApprovalGate { port decisions : ApprovalPort; }
  part def AuditLog;
  part def ObservabilityStack;

  part def BizCompanionSystem {
    part connectors : ConnectorService;
    part repository : ModelRepository;
    part scorecardService : ScorecardService;
    part diagrams : DiagramGenerator;
    part engine : ReasoningEngine;
    part gate : ApprovalGate;
    part audit : AuditLog;
    part observability : ObservabilityStack;
  }

  part def Context {
    part founder : Founder;
    part system : BizCompanionSystem;
    part mail : MailCalendarProvider;
    part accounting : AccountingSystem;
    part crm : CrmSystem;
    part llm : LlmProvider;
    part tenants : Tenant[1..*];
  }

  // ---- Requirements (see docs/02-requirements/requirements.md) ----
  requirement def <'BC-F'> FunctionalRequirement { doc /* Base functional requirement */ }
  requirement def <'BC-N'> NonFunctionalRequirement { doc /* Base quality requirement */ }

  requirement <'BC-F1'> approval : FunctionalRequirement { doc /* Irreversible agent actions require owner/admin approval. */ }
  requirement <'BC-F2'> ingest : FunctionalRequirement { doc /* Ingest events from mail, calendar, accounting, CRM. */ }
  requirement <'BC-F3'> modelPerCompany : FunctionalRequirement { doc /* Separate model per company. */ }
  requirement <'BC-F4'> generateArtefacts : FunctionalRequirement { doc /* Generate context, DFD and process diagrams. */ }
  requirement <'BC-F5'> valueNetwork : FunctionalRequirement { doc /* Maintain a value network per company. */ }
  requirement <'BC-F6'> valueStreams : FunctionalRequirement { doc /* Value streams as ordered activities realised by capabilities and processes. */ }
  requirement <'BC-F7'> interactiveBuild : FunctionalRequirement { doc /* Build the model via propose, review, approve, apply. */ }
  requirement <'BC-F8'> scorecardTemplates : FunctionalRequirement { doc /* Configurable scorecard perspectives incl. triple bottom line. */ }
  requirement <'BC-F9'> mapStreamsToScorecard : FunctionalRequirement { doc /* Map streams, activities, capabilities, propositions to measures and objectives. */ }
  requirement <'BC-F10'> kpis : FunctionalRequirement { doc /* KPIs with targets, direction, kind and TBL tag. */ }
  requirement <'BC-F11'> okrs : FunctionalRequirement { doc /* OKR cycles linked to scorecard objectives and measures. */ }
  requirement <'BC-F12'> ingestActuals : FunctionalRequirement { doc /* Measure actuals with source and timestamp. */ }
  requirement <'BC-F13'> coverage : FunctionalRequirement { doc /* Coverage report of unmeasured elements. */ }
  requirement <'BC-F14'> generateViews : FunctionalRequirement { doc /* Generate value network, value stream, capability and strategy-map diagrams. */ }
  requirement <'BC-N1'> tenantIsolation : NonFunctionalRequirement { doc /* Tenant isolation enforced in the database. */ }
  requirement <'BC-N2'> auditability : NonFunctionalRequirement { doc /* Immutable audit log. */ }
  requirement <'BC-N3'> leastPrivilege : NonFunctionalRequirement { doc /* Minimum OAuth scopes. */ }
  requirement <'BC-N4'> observable : NonFunctionalRequirement { doc /* Traces, metrics, logs. */ }
  requirement <'BC-N5'> provenance : NonFunctionalRequirement { doc /* Every measure value has source and timestamp. */ }
  requirement <'BC-N6'> originVersioned : NonFunctionalRequirement { doc /* Elements record origin and are versioned. */ }
  requirement <'BC-N7'> noInventedNumbers : NonFunctionalRequirement { doc /* Assistant must cite stored sources for environmental and social figures. */ }

  part biz : BizCompanionSystem {
    satisfy approval by gate;
    satisfy ingest by connectors;
    satisfy modelPerCompany by repository;
    satisfy valueNetwork by repository;
    satisfy valueStreams by repository;
    satisfy interactiveBuild by engine;
    satisfy scorecardTemplates by scorecardService;
    satisfy mapStreamsToScorecard by scorecardService;
    satisfy kpis by scorecardService;
    satisfy okrs by scorecardService;
    satisfy ingestActuals by connectors;
    satisfy coverage by scorecardService;
    satisfy generateArtefacts by diagrams;
    satisfy generateViews by diagrams;
    satisfy auditability by audit;
    satisfy observable by observability;
  }

  // ---- Behaviour ----
  action def HandleEvent {
    action ingest; action updateModel; action reason; action requestApproval; action execute;
    first ingest then updateModel; first updateModel then reason;
    first reason then requestApproval; first requestApproval then execute;
  }
  action def BuildModelInteractively {
    action scope; action elicit; action enrich; action propose; action preview; action decide; action apply; action check;
    first scope then elicit; first elicit then enrich; first enrich then propose;
    first propose then preview; first preview then decide; first decide then apply; first apply then check;
  }
}

````

### Market and competitors

# Market and competitors
_Status: researched draft, 2026-12-07. Mostly vendor and analyst web pages; prices change and some conflict. Verify before relying on them._

## 1. Problem and target user
Founders who run several companies juggle inboxes, calendars, finance, and the structure of each business. Existing assistants manage tasks; none found manage the business model itself.

## 2. Market size (analyst estimates; they disagree)
| Source | Scope | Figures |
|---|---|---|
| MarketsandMarkets (Oct 2026) | AI assistants | $7.11B in 2026 to $26.75B by 2031, 30.4% CAGR [web:63][web:73] |
| Technavio (Apr 2026) | Personal AI assistants | +$12.36B 2025-2030, 34.8% CAGR [web:66] |
| Research and Markets | Personal AI assistants | $3.4B (2025) to $4.84B (2026); $19.63B by 2030 [web:68] |
| Market.us (Apr 2025) | Personal AI assistants | $2.23B (2024) to $56.3B by 2034, 38.1% CAGR [web:67] |
Takeaway: all show 30-40% growth, but definitions differ widely. Do not use a single figure in a pitch without stating the source.

## 3. Competitor landscape
| Category | Product | What it does | Price seen |
|---|---|---|---|
| Calendar/time | Motion | Auto-schedules tasks, projects, docs | about $19-49/mo [web:5][web:11] |
| Calendar/time | Reclaim.ai | Focus time, habits, buffers | free to about $22/user/mo [web:6][web:11] |
| Email | Fyxer | Drafts replies in your voice, triage, meeting extraction | $22.50-$37 per user/mo (sources differ) [web:49][web:58] |
| Email | Superhuman Mail | Fast email client with AI | $25-$33 per member/mo annual [web:49] |
| Agents | Lindy | No-code agents for email, calendar, CRM, calls; credit-based; outside actions wait for approval | from $29.99 per user/mo (also shown as $49.99) [web:64][web:72][web:75] |
| Suite AI | Microsoft 365 Copilot | AI inside Microsoft 365 | Business add-on $18 promo to Dec 31, 2026, regular $21; enterprise $30 [web:48][web:52][web:55] |
| Suite AI | Gemini Enterprise (Google) | Workspace-centred agents, connectors | Business from $21, Standard/Plus from $30 per seat [web:55] |
| Automation | Zapier | 10,000+ app integrations, AI agents | tiered [web:7] |
| Workspace | Notion AI | Agents over docs and wiki | $20/seat Business [web:11] |
| Enterprise architecture | SAP LeanIX, Ardoq, Bizzdesign, Avolution | Architecture repositories, ArchiMate, BPMN, dependency analysis | $5-15K/yr pilots; $50-200K mid-size; $250-750K large; priced per application; no solo tier [web:62][web:69][web:71] |

## 4. Gap analysis
| Capability | Calendar tools | Email tools | Agent builders | Suite AI | EA tools | Biz Companion |
|---|---|---|---|---|---|---|
| Calendar/tasks | Yes | No | Partly | Partly | No | Yes |
| Inbox | No | Yes | Yes | Yes | No | Yes |
| Business architecture model | No | No | No | No | Yes | Yes |
| Live activity linked to the model | No | No | No | No | Limited | Yes (core idea) |
| Founder-priced, multi-company | Yes | Yes | Yes | Seat-based | No | Yes |
The EA tools are the closest on architecture but cost tens of thousands of dollars a year and target large organisations. The assistants are cheap but ignore the structure of the business. Biz Companion's proposed position is the gap between them. This is a hypothesis; I found no tool covering both, but my search was not exhaustive.

## 5. Pricing implications
Assistant tools cluster at $20-50 per user per month. A founder tier around that range would be competitive; LLM usage cost per tenant (credits model as in Lindy) must be modelled early.

## 6. Risks
- Microsoft and Google can bundle assistants and connectors into suites at about $18-30 per seat.
- Trust and compliance: deep access to email and finance data.
- Lindy-style agents already add approval gates; approval alone is not a differentiator.
- Demand risk: solo founders may not want to maintain an architecture model unless it is generated automatically.

## 7. Validation plan
1. 8-10 founder interviews on whether they would pay for the architecture layer.
2. Landing page and waitlist.
3. MVP: Gmail + Calendar + one company model with auto-generated context diagram.
4. Price test between $20 and $50.

## Appendix E. Explainability contract

```json
{"claim":"Proposal generation speed is slowing","confidence":0.81,"evidence":["Calendar records","CRM opportunity data","Proposal delivery history"],"assumptions":[],"missing_evidence":[]}
```

## Appendix F. Operating environment and CI/CD (v1 draft)

# Operating environment

## Environments
dev (local Docker Compose) -> staging -> production, separated accounts/projects. Infrastructure as code (Terraform).

## CI/CD (GitHub Actions; extends template ci.yml and security.yml)
- On PR: lint, type-check, unit tests (70% coverage gate once src/ has code), model validation (.sysml/.puml/.mmd/.bpmn), gitleaks, dependency and container scans.
- On merge to main: build image, deploy to staging, run smoke and integration tests.
- On tag: promote to production with manual approval; database migrations via Alembic; rollback plan documented.

## Administration
- Admin console: tenant/company management, connector status, token revocation, feature flags, agent kill switch.
- Roles: owner, collaborator, read-only, admin/operator.
- Backups: automated Postgres backups and point-in-time recovery; restore tested quarterly.
- Secrets in a managed secrets store; OAuth tokens encrypted at rest.
- Data export and deletion on request.

## Monitoring and observability
- OpenTelemetry for traces, metrics, logs; Prometheus + Grafana + Jaeger (open source) or Grafana Cloud.
- LLM-specific telemetry (latency, token cost, error rate, tool calls) via OpenLIT/OpenLLMetry-style instrumentation.
- SLOs: API availability, connector sync lag, approval-request latency.
- Alerts: failed syncs, auth failures, cost spikes, anomalous agent action volume.
- Audit log: immutable record of agent actions and approvals (separate from ops logs).

## Security and compliance
Threat model in docs/05-security-privacy; OAuth least privilege; GDPR/CCPA review; Google OAuth app verification for restricted email scopes.

## Support and incident management
Runbook in docs/SECURITY-RUNBOOK.md; severity levels; status page; postmortems.
