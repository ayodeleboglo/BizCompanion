# ADR 0006: Scorecard, KPI and OKR model
Status: Proposed
## Decision
- Scorecards are per tenant with configurable perspectives from templates: classic, sustainability_theme, tbl (Outcomes, Stakeholders, Processes, Enablers), custom.
- Measures (KPIs) carry kind (lagging/leading), direction, target, optional tbl_dimension, and direct links to value stream, activity, capability, value proposition and scorecard objective.
- OKR cycles are quarterly; OKR objectives may reference a scorecard objective; key results may reference a measure.
- Every measure value stores source, timestamp and manual flag (BC-N5).
- Coverage reporting (BC-F13) is a first-class view.
## Rationale
BSC/KPIs are the stable strategy-health layer; OKRs are the quarterly change layer; both must point at the same model elements.
## Consequences
Environmental and social data will often be manual at first; the app must make provenance visible and never fabricate figures (BC-N7).
