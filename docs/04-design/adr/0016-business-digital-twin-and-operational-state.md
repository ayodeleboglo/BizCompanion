# ADR 0016: Business Digital Twin and Operational State
Status: Approved scope

## Context
The business must be understood as an interconnected system.

## Decision
Time-aware state of intended, observed, inferred, forecast and target; each with source; forecasts never shown as actuals.

## Alternatives
Current-state tables only.

## Consequences
State history; inferences labelled.

## Security implications
Incorrect inference presented as fact.

## Requirements affected
BC-F27

## Implementation implications
Derived state views from events and verified knowledge.

## Verification criteria
UI/API label tests; provenance checks.
