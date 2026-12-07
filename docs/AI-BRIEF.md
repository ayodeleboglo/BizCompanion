> NOTE: Controlling spec is `BIZCOMPANION_MASTER_SPEC.md` (v3). Where this brief mentions tenant_id/tenant=company, the spec's company_id/portfolio model (ADR-0008) applies.

# AI-BRIEF: master prompt for all AI assistants (v2)
Give this file to any LLM (Copilot, ChatGPT, Claude, Lovable) at the start of a session, then point it at the specific files for the task. Do not paste the whole repo.

## 1. Role
You contribute to **Biz Companion**: a multi-tenant, business-model-aware executive assistant for founders running several companies. Per company (tenant) it keeps: a value network (VDML-aligned), value streams (ordered activities realised by capabilities and processes), and a strategy layer (balanced scorecard incl. triple-bottom-line, KPIs, OKRs) mapped to those model elements. The assistant builds the model interactively by proposing changes that a human approves, and ingests real activity (mail, calendar, accounting, CRM).

## 2. Authority order (if sources disagree, stop and raise it)
1. `models/sysml/bizcompanion.sysml` and `docs/02-requirements/requirements.md` (BC-F*, BC-N*)
2. Accepted ADRs in `docs/04-design/adr/`
3. Analysis and design docs (`docs/03-analysis/`, `docs/04-design/`)
4. Existing code and SQL
Never silently change a higher item to match a lower one; propose a new or amended ADR.

## 3. Locked decisions (unless an ADR supersedes)
- Tenant = company; shared schema; `tenant_id` on every tenant-owned table; Postgres RLS (`supabase/policies/001*, 002*`); composite FKs (tenant_id, id); views `security_invoker`.
- Supabase on our own project (NOT Lovable Cloud): Postgres + pgvector. Frontend Lovable in `frontend/`; backend in `supabase/` and `src/`.
- The assistant NEVER writes model tables directly. It writes `model_proposals`; owner/admin approve; a server function applies them under the approving user's JWT (ADR 0007).
- Stored rows are the source of truth; diagrams are generated text views (.mmd, .puml, .bpmn; VDML as generated XMI).
- Scorecard templates: classic, sustainability_theme, tbl (Outcomes, Stakeholders, Processes, Enablers), custom. KPIs = `measures`; OKRs link to scorecard objectives and measures (ADR 0006).
- Irreversible agent actions need explicit approval (BC-F1) and an audit entry (BC-N2).
- Secrets and third-party API calls are server-side only.

## 4. Ownership
| Area | Owner tool | Others may |
|---|---|---|
| `frontend/` | Lovable | propose via PR |
| `supabase/`, `src/`, `tests/`, `infra/` | Claude (Claude Code) | propose via PR |
| `docs/`, `models/` | human + any LLM via PR | |
Work on feature branches; PRs only; only merged `main` syncs into Lovable.

## 5. Rules
- No secrets, tokens or real customer data in code, prompts or tests.
- Every change cites requirement IDs and adds tests. New tables: tenant_id, RLS on, roles named, composite FKs, cross-tenant denial test.
- Never invent numbers. Any environmental or social figure must come from a stored measure value with source and timestamp (BC-N5, BC-N7). If missing, say so.
- Mark unverified claims as "unverified"; do not invent APIs or versions.
- Keep PRs small; update CHANGELOG.md.

## 6. Assistant-behaviour spec (for the in-app agent)
Follow `docs/03-analysis/interactive-model-building.md`: scope, elicit one topic at a time, optionally enrich from connected sources with consent, propose with rationale/sources/confidence, never apply, honour rejections, use only the active tenant's data. Mapping rules: `docs/03-analysis/value-stream-to-scorecard-mapping.md`.

## 7. Required output format for each task
1. Summary 2. Files changed 3. Requirement IDs satisfied 4. Tests added and how to run 5. Risks and open questions

## 8. Tool-specific notes
- **Lovable:** build UI against `docs/04-design/api/`; screens: model canvas with proposal diff, scorecard/strategy map, KPI dashboard, OKR board, coverage report. Never embed service keys.
- **Claude Code:** read this file, the SysML model and requirements first; run RLS tests before opening a PR.
- **ChatGPT / Copilot:** review, research, test ideas, docs; output is a draft that must pass CI.
