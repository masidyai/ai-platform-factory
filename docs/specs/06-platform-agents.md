# Spec 06: Platform Agents (Phase 6)

AI agents that help US operate the platform. They act on infrastructure and metadata only. Same principle as tenants: they propose, a human operator approves anything that changes production.

## 1. Hard boundaries (all platform agents)
- No access to tenant business data, tenant secrets, or any money flow.
- Read access limited to metrics, logs with redaction, resource registry, error traces (no customer message bodies).
- Every action is a registered tool with a risk level. Production-changing tools only create an **operator approval request** (same mechanism as the Kernel, for the platform).
- Every action is written to `platform_audit_log`.

## 2. Agents
| Agent | Job | Tools (examples) | Writes |
|---|---|---|---|
| Ops Agent | Watch errors, latency, deploy health; triage; draft fixes and runbook steps | `metrics.query`, `logs.search_redacted`, `deploy.status`; propose `deploy.rollback` | proposals only |
| Provisioning Agent | Follow provisioning workflows, diagnose failures, suggest retries/cleanup | `workflow.status`, `resources.list`; propose `provision.retry`, `provision.cleanup` | proposals only |
| Cost Agent | Detect abnormal spend, suggest limits or model routing changes | `usage.query`, `budget.get`; propose `budget.adjust`, `routing.change` | proposals only |
| Support Agent | Answer tenant technical support questions from docs and public status | `docs.search`, `status.get`; request `support_grant` from the owner when data access is needed | draft replies; never reads data without an owner grant |

## 3. Operator approval queue
Same pattern as the tenant approvals: pending -> approved by an authenticated operator with step-up 2FA -> executed by a deterministic executor. Two-person rule for destructive production actions (optional but recommended).

## 4. Runbooks as data
Each recurring incident type has a runbook file in `docs/runbooks/` (symptoms, checks, safe actions). Agents read runbooks; they do not invent procedures.

## 5. Tests
- Seeded fault (e.g. a failing Worker) is detected and reported with a proposed fix and the evidence used.
- An agent trying to read tenant data or a secret is denied and the attempt is audited.
- A production-changing tool cannot run without operator approval.

## 6. Implementation tasks
T-6-01 platform tool registry and risk levels; T-6-02 operator approvals; T-6-03 Ops Agent with read tools; T-6-04 Cost Agent; T-6-05 Provisioning Agent; T-6-06 Support Agent + grant request flow; T-6-07 runbooks; T-6-08 tests.

## 7. Acceptance
A deliberate failure in staging produces an alert message to you with diagnosis and an approval card for the proposed rollback.
