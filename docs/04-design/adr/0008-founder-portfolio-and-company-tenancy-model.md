# ADR 0008: Founder, Portfolio and Company Tenancy Model
Status: Approved scope

## Context
Founders run several companies; user identity, portfolio ownership and company tenancy must not be conflated.

## Decision
Hierarchy Founder > Portfolio > Company > Business Unit with company_members and portfolio_members, roles and permissions. Company is the isolation boundary; portfolio founders/owners get implicit access to their companies.

## Alternatives
Tenant = user; tenant = portfolio; database per company.

## Consequences
Multi-company is foundational; access enforced server-side and by RLS; supersedes ADR-0004.

## Security implications
Cross-company leakage; privilege escalation via membership edits (guard required).

## Requirements affected
BC-F3, BC-F24, BC-N1

## Implementation implications
Tables portfolios, companies, business_units, portfolio_members, company_members; helper functions; denial tests.

## Verification criteria
RLS tests: other founder, other company, self-escalation, API without frontend.
