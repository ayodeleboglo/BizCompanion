# Requirements (consolidated, v2)
IDs are referenced from the SysML model, SQL, tests and ADRs. F = functional, N = non-functional.

## Functional
| ID | Requirement |
|---|---|
| BC-F1 | Every irreversible agent action requires explicit approval by an owner/admin before execution. |
| BC-F2 | Ingest events from connected mail, calendar, accounting and CRM sources. |
| BC-F3 | Maintain a separate model per company (tenant). |
| BC-F4 | Generate context, data flow and process diagrams from the model. |
| BC-F5 | Maintain a value network per company: actors, roles, value propositions, deliverable flows (VDML-aligned). |
| BC-F6 | Maintain value streams as ordered activities realised by capabilities and processes. |
| BC-F7 | Build and edit the model interactively with the assistant (propose, review diff, approve, apply). Assistant never writes model elements directly. |
| BC-F8 | Support scorecards with configurable perspectives: classic BSC, sustainability-themed, and triple bottom line (Outcomes, Stakeholders, Processes, Enablers). |
| BC-F9 | Map value streams, activities, capabilities and value propositions to scorecard perspectives, objectives and measures. |
| BC-F10 | Support KPIs (measures with targets, direction, lagging/leading) and tag each with a TBL dimension (economic, environmental, social) where relevant. |
| BC-F11 | Support OKR cycles; objectives can link to scorecard objectives, key results can link to measures. |
| BC-F12 | Ingest measure actuals from connected systems or manual entry, each with source and timestamp. |
| BC-F13 | Coverage report: show value-stream elements with no measure, objectives with no measure, and measures with no recent value. |
| BC-F14 | Generate diagrams (value network, value stream, capability map, strategy map) as text sources from stored data. |

## Non-functional
| ID | Requirement |
|---|---|
| BC-N1 | Tenant isolation enforced in the database (RLS); cross-tenant references are impossible. |
| BC-N2 | Immutable audit log of agent actions, proposals, approvals. |
| BC-N3 | Connectors use least-privilege OAuth scopes. |
| BC-N4 | All services emit traces, metrics, logs. |
| BC-N5 | Every measure value records source and timestamp; manual values are flagged as manual. |
| BC-N6 | Model elements record origin (founder, assistant, imported) and are versioned. |
| BC-N7 | Assistant output that states environmental or social figures must cite the stored source; no invented numbers. |
