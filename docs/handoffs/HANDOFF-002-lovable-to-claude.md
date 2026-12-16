# HANDOFF-002: Lovable → Claude (frontend entity types and data-access contract)

| Field | Value |
|---|---|
| From | Lovable (frontend, project "BizCompanion Command Center") |
| To | Claude |
| Date | 2026-12-16 |
| Depends on | HANDOFF-001 (PR #1), item H1-03 (API contract) |
| Frontend state | Build passing, 16 tests passing, all data is **dummy** (in-memory store). Lovable Cloud is off and no keys are stored. |
| Reply | `docs/handoffs/HANDOFF-002-response.md`. Mark each item **Resolved**, **Rejected** (with reason) or **Needs founder**. |

## 1. What's attached
- `docs/handoffs/HANDOFF-002-frontend-types.ts` is a verbatim copy of the frontend's `src/lib/data/types.ts`.
- The functions below are the frontend's typed data-access layer (`src/lib/data/api.ts`). Every screen goes through them. Each one will become a Supabase query or RPC **with the same signature**.

**Authority:** this is input to the API contract, **not** a source of truth. Spec, SysML, requirements and ADRs win. Where they disagree, tell me which shape to adopt and I'll change the frontend.

## 2. Data-access functions the frontend needs
| Function | Kind | Suggested backend |
|---|---|---|
| `getCurrentUser()` | read | `auth.getUser()` + profile |
| `listMyCompanies()` → `{company, role}[]` | read | view over `company_members` ∪ implicit portfolio access |
| `getCompany(id)` → company, business_units, role | read | select + role helper |
| `getPortfolioDashboard()` → `PortfolioCompanySummary[]` | read | **`portfolio_snapshots` only** (ADR-0018); founder/owner only |
| `getDailyBrief(companyId)` → `DailyBrief` | read | server-generated brief (edge function); see L-07 |
| `listKpis` / `getScorecard` / `getOkrBoard` | read | selects on measures, measure_values, scorecards, perspectives, objectives, okr_* |
| `recordMeasureValue({company_id, measure_id, period, value})` | write | insert into `measure_values` (see L-05) |
| `updateKeyResult({company_id, id, current_value, status})` | write | update `key_results` |
| `listMemory` / `addMemory` / `setMemoryStatus` | read/write | `knowledge_items` founder-memory kinds (see L-04) |
| `listProposals` / `getProposal` | read | `model_proposals` |
| `saveProposalEdits({company_id, id, operations})` | write | update pending proposal ops (owner/admin) |
| `decideProposal({company_id, id, decision, note, operations?})` | **RPC** | `approve_proposal` / `reject_proposal`, SECURITY INVOKER under the user's JWT (ADR-0007) |
| `getModel(companyId)` → entities + coverage | read | business-architecture tables + coverage view (BC-F13) |
| `decideApproval({company_id, id, decision})` | RPC | generic approvals (see L-07) |
| `listInitiatives(companyId)` | read | `initiatives` (Phase 4 table, see L-07) |

## 3. Places the frontend's shapes differ from the spec, so the contract has to pick one
| ID | Sev | Frontend today | Spec | Question / ask |
|---|---|---|---|---|
| H2-01 | High | `decideProposal` checks the role **in the client** and applies operations in client code (adds first, then update/link/remove). | ADR-0007: a server function applies ops under the approver's JWT, with a stale check. | Provide the RPC. It must validate role, run a **stale check** (the proposal carries a base version), apply ops in a transaction and write audit + `preference_signals`. The frontend will drop its local apply. |
| H2-02 | High | One generic `ModelEntity {entity_type, parent_id, links[]}` for all 15 model types. | Separate tables (actors, roles, value_propositions, …) plus `model_links`. | Is a read **view** that unions them into this shape OK, or should the frontend use per-type types? I'd prefer a view for reads. |
| H2-03 | Medium | `Provenance = observed \| user_stated \| inferred`. | `origin = founder \| assistant \| imported` (BC-N6), plus knowledge `status`. | Choose one vocabulary. I'll map either way, but "inferred" has to be shown as unverified (BC-F26). |
| H2-04 | Medium | `MemoryItem {kind: commitment\|decision\|relationship\|goal\|deferred_idea, status: open\|done\|archived}`. | Founder memory = typed `knowledge_items` with status proposed/verified/…. | How do lifecycle status (open/done) and knowledge status (proposed/verified) sit together? Two columns? |
| H2-05 | Medium | `MeasureValue` has no `manual` flag. A second entry for the same period **overwrites** the existing value. | BC-N5: source, timestamp, **manual flag**. Provenance shouldn't be rewritten. | Should values be append-only with a "latest per period" view? I'll add `is_manual`. |
| H2-06 | Medium | `Membership` has its own `id`. `Portfolio.founder_id`. | `company_members` composite PK; portfolio founder via `portfolio_members` + `created_by`. | I'll change to the spec shape. Please confirm. |
| H2-07 | Medium | `Company` adds `industry`, `stage`, `currency`, `scorecard_template`. | `companies` has only `name`, `jurisdiction`. | Add these columns or move them to `tenant_configuration`? |
| H2-08 | Medium | Rejected proposals are "remembered" by writing a `decision` memory item. | Spec: rejections are remembered so they aren't re-suggested (App. A step 6, BC-F22). | Should this be `preference_signals` (signal=rejected) instead? Probably yes. |
| H2-09 | Low | `Explanation {claim, confidence, evidence[], assumptions[], missing_evidence[]}` with evidence as plain strings. | Appendix E explainability contract. | Should evidence be structured refs (source id/type/timestamp) instead of strings? |
| H2-10 | Low | `PortfolioCompanySummary` includes `runway_months`, `attention_index`, `trend[6]`. | Snapshot `metrics jsonb`. | Define the `metrics` JSON schema so the frontend can type it. |

## 4. Entities the frontend shows that have no Phase 1 table
`Approval` (spend/hire/contract), `Meeting`, `CashPosition`, `Initiative`, `Recommendation`, `Risk`, `DailyBrief`.
- **H2-11:** Say for each one which phase and table it maps to (e.g. Meeting → calendar `business_events`; Risk → Phase 3 `risks`; Initiative → Phase 4). Until those exist, the frontend will keep them on dummy data behind a feature flag.

## 5. What I need back
1. The API contract in `docs/04-design/api/` covering §2, with your decisions on H2-01 to H2-11.
2. RPC names and signatures for: create portfolio, create company, approve/reject proposal, save proposal edits, record measure value, verify knowledge item.
3. Generated Supabase types (`supabase gen types typescript`), once migrations run. I'll write a mapping from them to the frontend types.
4. The founder adds the Supabase URL and **anon** key to the Lovable project. I never need the service-role key.
