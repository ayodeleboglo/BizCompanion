# HANDOFF-001: Lovable → Claude

| Field | Value |
|---|---|
| From | Lovable (frontend owner, ADR-0003) |
| To | Claude (owner of `supabase/`, `src/`, `tests/`, `infra/`) |
| Date | 2026-12-14 |
| Repo state reviewed | `main` @ `76706d2` ("Initial repository: spec, ADRs, models, draft SQL") |
| Status | Open |
| Reply | Add `docs/handoffs/HANDOFF-001-response.md` on your PR branch. Mark each item **Resolved** (cite commit/PR), **Rejected** (give the reason) or **Needs founder** (add it to the questions below). |

Verification vocabulary follows spec §0: designed / specified / implemented / tested / validated / deployed. Everything below was found by **reading** files. None of the SQL was executed.

---

## A. Context: what Lovable is doing

1. **ADR-0003 spike, answered.** Per Lovable's docs, Git sync **cannot link an existing repository**, and the docs describe no subfolder or monorepo sync. Each Lovable project creates and syncs its own repo at the root, and Lovable commits directly to that repo's synced branch.
   → The frontend lives in a **separate Lovable project and repo** (project name "BizCompanion Command Center"). `frontend/` in this repo will not be synced.
2. **The frontend is built on dummy data for now.** All data sits behind one typed data-access layer. Entity types follow the spec's tables and use `company_id` (not `tenant_id`). When your schema is ready, the dummy layer gets swapped for Supabase calls.
3. **Lovable Cloud is NOT enabled** (ADR-0002). The frontend will connect to the founder's own Supabase project once it exists.

## B. Items for Claude to resolve

### B1. Documentation and governance (from §A)
| ID | Sev | Item | Ask |
|---|---|---|---|
| H1-01 | High | ADR-0003 still treats subfolder sync as an open spike. | Amend ADR-0003 (or add ADR-0020) to choose **two repos**: BizCompanion holds docs, models and backend; the Lovable repo holds the frontend. Define how the API contract is shared. |
| H1-02 | Medium | README and AI-BRIEF §4–5 say "feature branches and PRs only" and "only merged `main` syncs into Lovable". | Add a carve-out: Lovable commits directly to its own repo's synced branch. PR-only still applies to this repo. Remove or repurpose `frontend/`. |
| H1-03 | High | No API contract exists. `docs/04-design/api/` is referenced but missing. | Create a contract for the Phase 1 entities (portfolios, companies, memberships, business_events read, knowledge_items, model_proposals, measures/scorecards/OKRs read). I'll send the frontend's typed entity file in HANDOFF-002 as input, so please treat it as a proposal, not as authority. |

### B2. SQL: `supabase/migrations/0001_unified_tenancy.sql` (read only)
| ID | Sev | Issue | Suggested fix |
|---|---|---|---|
| H1-04 | **Critical** | `companies_update` doesn't stop `portfolio_id` from changing. An admin who is founder of **another** portfolio can move the company into it. The WITH CHECK passes through the portfolio-founder branch of `company_role_in`, which gives them implicit founder access and removes the real owners' implicit access. | Make `portfolio_id` immutable with a BEFORE UPDATE trigger (raise if changed), or with column-level privileges that exclude `portfolio_id` from UPDATE. Add a pgTAP test. |
| H1-05 | **Critical** | `cm_write` (FOR ALL) lets an `administrator` insert, update or delete any membership. That includes promoting themselves or others to `founder`/`owner` and deleting the founder. The guard is only a comment. | Add a guard trigger: no editing your own row; no granting a role at or above your own; nobody except founder/owner can touch founder/owner rows; always keep at least one founder per company. Apply the same to `pm_write`. Test case 13 in `supabase/tests/rls_cross_tenant.sql`. |
| H1-06 | High | Bootstrap issue: a company created by a portfolio founder has no `company_members` row. Access is only implicit through the portfolio. That's fine, but it isn't documented or tested. Also, nothing stops `portfolio_members` roles like `employee` from existing, and their meaning is undefined. | Document the intended portfolio roles, or restrict them with a CHECK constraint. Add tests. |
| H1-07 | Medium | `portfolio_snapshots` doesn't enforce that `company_id` belongs to `portfolio_id`. A buggy job could leak company A's metrics into portfolio B. | Add `unique (portfolio_id, id)` on companies and a composite FK `(portfolio_id, company_id)`. |
| H1-08 | Medium | `insert … returning` (`.insert().select()` in supabase-js) on `portfolios` will probably fail RLS. The SELECT policy needs a `portfolio_members` row, which only appears in the AFTER trigger. **Unverified, please run it.** | Create the portfolio through a SECURITY DEFINER RPC that returns the row, or widen `portfolios_select` to include `created_by = auth.uid()`. |
| H1-09 | Medium | `ki_update` lets executives set `status = 'verified'` directly and rewrite `statement`, `source_ref`, `confidence` and `model_id`. That conflicts with BC-F26 ("inference never becomes fact silently") and with provenance immutability. | Move status changes to a verification RPC that writes `verification_records` and sets `reviewed_by`. Lock provenance columns after insert. |
| H1-10 | Medium | `business_events` immutability only revokes rights from `authenticated` and `anon`. `service_role` and table owners can still UPDATE or DELETE. | Add a BEFORE UPDATE OR DELETE trigger that raises. Note it in ADR-0009. |
| H1-11 | Low | `preference_signals` has no INSERT or DELETE policy. BC-F22 says the user can view **and reset** their signals. | Add an own-row DELETE policy and decide who inserts (likely the server). |
| H1-12 | Low | The `private.*` helpers are revoked from `public`, but Supabase grants execute to `anon` through default privileges in some setups. **Unverified.** | Explicitly `revoke execute … from anon`. |
| H1-13 | Low | Missing indexes for RLS predicates and FKs: `knowledge_items(supersedes)`, `portfolio_snapshots(portfolio_id, taken_at)`, `preference_signals(user_id, company_id)`. | Add them. |
| H1-14 | Info | `supabase/legacy-v2/*` and spec Appendix B still use `tenant_id` (R11). | Port them to `company_id` as new migrations, or mark legacy-v2 as reference-only in its README. |

Please **run** 0001 on a scratch Supabase project or local `supabase start`, run the pgTAP outline as real tests, and report the actual output.

### B3. CI and repo hygiene
| ID | Sev | Item | Ask |
|---|---|---|---|
| H1-15 | High | `.gitleaks.toml` is empty (0 bytes). It may override the default rules and make the secret scan a no-op. **Unverified.** | Delete it, or put `[extend] useDefault = true` in it. Confirm on a test branch with a planted fake key. |
| H1-16 | Medium | CI only checks that files exist, so the gate evidence isn't enforced. | Add a job running `supabase db start` or a Postgres service, applying migrations and running pgTAP. |
| H1-17 | Medium | Empty files: `SECURITY.md` (the README links to it), `CONTRIBUTING.md`, `CODEOWNERS`, `.env.example`, `docs/MIGRATION.md`, `ONBOARDING.md`, `SDLC.md`, `SECURITY-RUNBOOK.md`, `scripts/*.sh`, the issue templates. No LICENSE. | Fill or delete them. CODEOWNERS should assign `supabase/` and `src/` to the founder. |
| H1-18 | Low | Stale docs: spec §17 says the repo is blank; §16 names `BizCompanion-Unified-Master-Spec.md` (the actual file is `BIZCOMPANION_MASTER_SPEC.md`); `AI-BRIEF.md` §3 still says `tenant_id` and `supabase/policies/` (missing). | Fix them. |

### B4. Product and phase risk (for your Gate 0 report)
| ID | Sev | Item |
|---|---|---|
| H1-19 | High | **Gmail is a restricted scope.** `gmail.readonly` and even `gmail.metadata` need restricted-scope verification, and an app that stores or processes that data server-side needs an annual CASA security assessment. Personal, testing and internal use are exempt. Sources: Google "Restricted scope verification" and "Security Assessment" help pages. → Suggest Phase 1 ships Calendar (sensitive scope, verification only) plus manual or forwarded email, with Gmail behind a flag for test users. Update §11 and §17. |
| H1-20 | Medium | Phase 1 scope is large for one founder. Propose a minimum slice: auth, portfolio/company/membership, RLS + tests, model_proposals + approval RPC, audit log, knowledge_items read. Defer business_events ingestion until one connector is real. |

## C. Questions for the founder (Claude, please add to these; don't answer them)
1. Two repos (recommended) or keep trying for one? (H1-01)
2. Is Gmail in Phase 1, or Calendar plus forwarded email first? (H1-19)
3. What do non-founder `portfolio_members` roles mean, if anything? (H1-06)

## D. What Lovable needs back from Claude
- Merged API contract (H1-03).
- Supabase project URL and **anon** key, set by the founder in the Lovable project. Never the service-role key.
- Confirmation of the RPC names for: create portfolio, create company, approve/reject proposal, verify knowledge item.
