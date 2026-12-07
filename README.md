# Biz Companion

[![CI](https://github.com/ayodeleboglo/BizCompanion/actions/workflows/ci.yml/badge.svg)](https://github.com/ayodeleboglo/BizCompanion/actions/workflows/ci.yml)
[![Security Scan](https://github.com/ayodeleboglo/BizCompanion/actions/workflows/security.yml/badge.svg)](https://github.com/ayodeleboglo/BizCompanion/actions/workflows/security.yml)

> A multi-company Business Operating System for founders: it keeps a living model of each business and uses it to explain performance, find bottlenecks, support decisions and coordinate governed execution.

## Status
**Pre-implementation.** The repository holds the specification, requirements, ADRs, a draft SysML v2 model and draft Supabase SQL. Nothing here has been executed, parsed or deployed. See `BIZCOMPANION_MASTER_SPEC.md` Section 17 for open items.

## Start here
- `BIZCOMPANION_MASTER_SPEC.md`: controlling specification
- `docs/AI-BRIEF.md`: instructions for any AI tool working in this repo
- `docs/CLAUDE-REVIEW-PROMPT.md`: review prompt for Gate R
- `docs/04-design/adr/`: ADRs 0001-0019
- `models/sysml/`: SysML v2 model (unvalidated)
- `supabase/migrations/`: unified tenancy SQL (draft)

## Tech stack (working baseline, subject to Phase 0 spikes)
| Layer | Technology |
|---|---|
| Frontend | Lovable (React + TypeScript), in `frontend/` |
| Backend/DB | Supabase (own project, not Lovable Cloud): Postgres, Auth, RLS, Edge Functions, pgvector |
| AI | Provider-agnostic model gateway |
| CI/CD | GitHub Actions |
| Observability | OpenTelemetry-compatible |

## Repository structure
See `docs/` (numbered by topic), `models/` (sysml, uml, vdml, bpmn, dfd), `supabase/` (migrations, legacy-v2, policies, tests), `src/`, `frontend/`, `infra/`, `scripts/`, `tests/`, `.github/`.

## Security
Do not open public issues for vulnerabilities; see `SECURITY.md`.

## Contributing
See `CONTRIBUTING.md`. Feature branches and pull requests only.
