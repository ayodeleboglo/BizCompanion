# ADR 0019: Founder Preference Learning Loop and Privacy Limits
Status: Proposed

## Context
Assistant should personalise from accepted, edited and rejected proposals.

## Decision
Store preference_signals per user and company; use to rank suggestions; no cross-company or cross-portfolio sharing; user can view and reset.

## Alternatives
No learning; model fine-tuning on user data.

## Consequences
Personalisation with limited privacy risk.

## Security implications
Signals may reveal strategy; restrict to the user.

## Requirements affected
BC-F22

## Implementation implications
preference_signals; ranking function.

## Verification criteria
Reset test; isolation test.
