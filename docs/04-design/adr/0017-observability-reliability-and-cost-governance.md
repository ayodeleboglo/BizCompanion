# ADR 0017: Observability, Reliability and Cost Governance
Status: Approved scope

## Context
AI-heavy software must be measurable and affordable.

## Decision
OpenTelemetry metrics/logs/traces, SLOs, alerts, per-company cost allocation, recovery objectives, restore tests.

## Alternatives
Logs only.

## Consequences
Operational maturity; cost visibility.

## Security implications
Telemetry must exclude business payloads.

## Requirements affected
BC-N4, BC-N10, BC-N11

## Implementation implications
Instrumentation, dashboards, alert rules.

## Verification criteria
Restore test; alert fire test; cost report.
