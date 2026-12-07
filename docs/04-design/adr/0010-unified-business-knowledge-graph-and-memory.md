# ADR 0010: Unified Business Knowledge Graph and Memory
Status: Approved scope

## Context
Business context must be interconnected, traceable and distinguishable from AI inference.

## Decision
Relational entities + explicit relationships + evidence + provenance + pgvector retrieval, company-scoped; knowledge statuses proposed/verified/rejected/superseded/expired/disputed. Incorporates ADR-0005 model storage and the Founder Memory Graph.

## Alternatives
Separate graph database; unstructured notes only.

## Consequences
Provenance mandatory; Postgres is system of record until evidence supports a graph DB.

## Security implications
Cross-company retrieval; prompt injection through ingested content.

## Requirements affected
BC-F16, BC-F20, BC-F21, BC-F26

## Implementation implications
knowledge_items, relationships, evidence_records; embeddings; reconciliation job.

## Verification criteria
Inference never becomes verified without review; retrieval isolation test.
