# ADR 0014: Production, Administration and Operations Environments
Status: Approved scope

## Context
Customer operations, platform governance and service operations have different security needs.

## Decision
Three logically separated environments with distinct access policies, restricted telemetry, break-glass admin access; physical separation later.

## Alternatives
Single undifferentiated environment.

## Consequences
Distinct controls and audit.

## Security implications
Operators must not read business data by default.

## Requirements affected
BC-F33, BC-N2, BC-N4

## Implementation implications
Separate roles, projects and pipelines.

## Verification criteria
Access tests per environment; break-glass audit.
