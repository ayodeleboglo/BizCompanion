# ADR 0003: Lovable frontend and Claude backend workflow
Status: Proposed

## Context
Lovable generates the frontend and syncs two-way with GitHub, but only the synced branch (`main`), and cannot import an existing repository. Claude Code builds backend logic. Both must not collide.

## Decision
1. Frontend lives in `frontend/` (Lovable-owned). Backend in `supabase/` and `src/` (Claude-owned).
2. **Spike first**: confirm whether Lovable can sync a subfolder or monorepo. If not, use two repos (BizCompanion for docs/models/backend; a frontend repo created by Lovable) and keep the API contract in BizCompanion.
3. API contract (OpenAPI/typed schema) in `docs/04-design/api/` is shared and versioned.
4. Claude works on feature branches, merges via PR; Lovable consumes merged `main`.
5. Secrets and third-party calls only in edge functions/backend.
6. `docs/AI-BRIEF.md` is the common instruction set for all tools.

## Consequences
Clear ownership reduces merge conflicts; the monorepo question is an open risk until the spike is done.
