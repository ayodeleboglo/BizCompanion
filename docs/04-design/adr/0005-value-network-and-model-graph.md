# ADR 0005: Value network and model graph storage
Status: Proposed
## Decision
- The company model (VDML-aligned value network, value streams, activities, capabilities, processes) is stored as typed relational tables per tenant, with composite foreign keys (tenant_id, id) so cross-tenant references are impossible.
- Free-form relations (drives, realised_by) go in `model_links`, protected by a same-tenant trigger.
- Diagrams are generated views (Mermaid/PlantUML/BPMN/VDML XMI) from stored data; they are never the source of truth.
- Elements carry `origin` (founder, assistant, imported).
- The assistant proposes changes through `model_proposals` (ADR 0007); it never writes model tables directly.
## Alternatives
Graph database (rejected for MVP: extra system, harder tenant isolation); JSON blob per diagram (rejected: no integrity, no coverage queries).
## Consequences
Recursive queries and coverage reports run in SQL; VDML XMI export is a generator to build and validate (tooling risk remains). Revisit a graph DB if traversal queries get slow.
