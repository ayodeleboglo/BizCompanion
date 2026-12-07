# ADR 0011: AI Orchestration and Specialised Agents
Status: Approved scope

## Context
Specialisation helps maintainability; central governance controls permissions and cost.

## Decision
Central orchestrator with eight responsibilities, provider-agnostic model gateway, action classes A-F, proposal workflow from ADR-0007, enforcement outside the model.

## Alternatives
Unrestricted autonomous agents; one agent service per role.

## Consequences
Agents cannot bypass authorisation; runs auditable; prompt/model versions tracked.

## Security implications
Prompt injection, tool misuse, cost abuse.

## Requirements affected
BC-F1, BC-F7, BC-F29, BC-F30, BC-N8

## Implementation implications
agent_definitions, agent_runs, model_policies, prompt_versions, cost records.

## Verification criteria
Unauthorised tool call blocked; schema validation; injection test set.
