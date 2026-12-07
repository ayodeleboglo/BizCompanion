# ADR 0007: Assistant proposal workflow
Status: Proposed
- The assistant writes `model_proposals` (operations JSON, rationale, sources, confidence). Status: draft, approved, rejected, applied, stale.
- Only owner/admin can approve or reject (RLS enforced).
- A server function applies approved operations under the approving user's JWT (never the service role), so RLS applies; it checks staleness, sets origin, writes audit entries.
- Rejected proposals are remembered to avoid repeat suggestions.
- Assistant context contains only the active tenant's data.
See docs/03-analysis/interactive-model-building.md.
