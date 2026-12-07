# ADR 0013: Controlled Execution and Workflow Orchestration
Status: Approved scope

## Context
AI recommendations must not become uncontrolled actions.

## Decision
Governed workflows with validated state machine, explicit approval, idempotent external actions; Postgres first, durable engine (e.g. Temporal) only when justified.

## Alternatives
Direct agent execution; Temporal from day one.

## Consequences
Recoverable failures; full audit.

## Security implications
Workflow abuse; duplicate execution; connector misuse.

## Requirements affected
BC-F1, BC-F31, BC-F32

## Implementation implications
workflow tables; action executors; retry policy.

## Verification criteria
Valid/invalid transitions; duplicate-execution prevention.
