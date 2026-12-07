# ADR 0018: Portfolio-Level Cross-Company Access and Aggregation
Status: Proposed

## Context
Founders need cross-company views, yet company data must stay isolated.

## Decision
Cross-company data only through portfolio_snapshots written by server jobs, readable only by portfolio founders/owners; no raw cross-company AI retrieval; advisors, investors, co-owners excluded.

## Alternatives
Direct cross-company queries; no portfolio features.

## Consequences
Enables BC-F15/F23 without breaking isolation.

## Security implications
Snapshot leakage if metrics too detailed; limit to aggregates.

## Requirements affected
BC-F15, BC-F23, BC-N1, BC-N8

## Implementation implications
portfolio_snapshots, snapshot job, portfolio principal.

## Verification criteria
Access tests for founder vs advisor vs co-owner.
