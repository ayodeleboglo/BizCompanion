# Operating environment

## Environments
dev (local Docker Compose) -> staging -> production, separated accounts/projects. Infrastructure as code (Terraform).

## CI/CD (GitHub Actions; extends template ci.yml and security.yml)
- On PR: lint, type-check, unit tests (70% coverage gate once src/ has code), model validation (.sysml/.puml/.mmd/.bpmn), gitleaks, dependency and container scans.
- On merge to main: build image, deploy to staging, run smoke and integration tests.
- On tag: promote to production with manual approval; database migrations via Alembic; rollback plan documented.

## Administration
- Admin console: tenant/company management, connector status, token revocation, feature flags, agent kill switch.
- Roles: owner, collaborator, read-only, admin/operator.
- Backups: automated Postgres backups and point-in-time recovery; restore tested quarterly.
- Secrets in a managed secrets store; OAuth tokens encrypted at rest.
- Data export and deletion on request.

## Monitoring and observability
- OpenTelemetry for traces, metrics, logs; Prometheus + Grafana + Jaeger (open source) or Grafana Cloud.
- LLM-specific telemetry (latency, token cost, error rate, tool calls) via OpenLIT/OpenLLMetry-style instrumentation.
- SLOs: API availability, connector sync lag, approval-request latency.
- Alerts: failed syncs, auth failures, cost spikes, anomalous agent action volume.
- Audit log: immutable record of agent actions and approvals (separate from ops logs).

## Security and compliance
Threat model in docs/05-security-privacy; OAuth least privilege; GDPR/CCPA review; Google OAuth app verification for restricted email scopes.

## Support and incident management
Runbook in docs/SECURITY-RUNBOOK.md; severity levels; status page; postmortems.
