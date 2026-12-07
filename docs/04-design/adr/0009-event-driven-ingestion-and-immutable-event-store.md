# ADR 0009: Event-Driven Ingestion and Immutable Event Store
Status: Approved scope

## Context
Intelligence depends on change over time.

## Decision
Immutable business_events in Postgres with idempotency key, correlation/causation ids; corrections via new events; dead-letter handling; no broker until justified.

## Alternatives
Message broker from day one; mutable state only.

## Consequences
Stable event ids, idempotent processing, controlled replay.

## Security implications
Event replay abuse; payload may contain PII; insert via server only.

## Requirements affected
BC-F2, BC-F25

## Implementation implications
business_events, event_failures, processing records; ingestion function.

## Verification criteria
Duplicate key rejected; update/delete denied; replay test.
