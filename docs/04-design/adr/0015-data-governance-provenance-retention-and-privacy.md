# ADR 0015: Data Governance, Provenance, Retention and Privacy
Status: Approved scope

## Context
Trustworthy intelligence needs governed data.

## Decision
Classification, retention, deletion, export, consent, PII handling, connector authorisation, AI-provider data handling. No compliance claims without controls and assessment.

## Alternatives
Ad hoc handling.

## Consequences
Deletion/export per company; retention schedule.

## Security implications
Legal obligations vary by geography (unverified, needs counsel).

## Requirements affected
BC-F34, BC-N9

## Implementation implications
Classification column on events/knowledge; deletion jobs.

## Verification criteria
Deletion and export tests; retention job tests.
