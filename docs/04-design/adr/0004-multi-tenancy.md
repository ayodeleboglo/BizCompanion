# ADR 0004: Multi-tenancy
Status: SUPERSEDED by ADR-0008 (Founder, Portfolio, Company tenancy) and ADR-0018.

Status: Proposed
- Tenant = company; user may belong to many tenants with a role per membership (owner, admin, member, viewer).
- Pooled model: shared schema, `tenant_id` on every tenant-owned table, RLS in Postgres.
- Policies call security-definer helpers wrapped in `select`, index tenant_id, name roles, use `with check`.
- NEW: cross-table integrity uses composite FKs (tenant_id, id); polymorphic links are validated by trigger.
- NEW: views use `security_invoker = true` so RLS applies to the caller.
- Service-role key is server-only and must set the tenant explicitly. Audit log append-only. Per-tenant export/deletion required.
- CI gate: cross-tenant denial tests for every table (supabase/tests).
