# ADR 0002: Tech stack (amended)
Status: Proposed. Supersedes the earlier FastAPI-first draft.

## Decision
- Database and backend platform: **Supabase (own project)**: Postgres 16, Auth, RLS, Edge Functions, pgvector.
- Frontend: **Lovable** (React + TypeScript), connected to the own Supabase project.
- Backend code: Claude-authored migrations, RLS policies, edge functions in `supabase/`.
- Long-running agent workflows: a separate service (Python/FastAPI or Temporal worker) **deferred** until edge functions prove insufficient.
- LLM access: provider-agnostic gateway inside server-side code.
- IaC: Terraform for anything outside Supabase; GitHub Actions for CI/CD.

## Rationale
One Postgres to operate; RLS gives database-enforced tenant isolation; pgvector keeps embeddings transactional with records; Lovable integrates with Supabase natively.

## Consequences
- Do not enable Lovable Cloud: it cannot later be switched to an external Supabase project and does not expose DB URL or service-role key to outside tools.
- Edge functions have runtime limits; plan the worker service for long jobs.
- Revisit a dedicated vector DB past roughly 5-10M vectors.
