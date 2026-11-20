# Spec 04: Provisioner (Phase 4)

Creates, upgrades, suspends, exports and deletes a tenant's isolated environment, automatically and repeatably.

## 1. Resources per tenant
- D1 database (tenant schema from `core/kernel/migrations/tenant`)
- R2 bucket or a strict per-tenant prefix (decide by checking current limits; record in an ADR)
- Vectorize index or per-tenant namespace (same decision; verify current limits)
- Tenant Worker deployed into a Workers for Platforms **dispatch namespace**, with only that tenant's bindings
- Hostname: `<slug>.<our-domain>`; custom domains through Cloudflare for SaaS (custom hostnames)
- Secrets entries: tenant data key (wrapped)
- Initial Blueprint version and seed data

Verify at build time: Workers for Platforms availability and plan, D1 database count limits, Vectorize limits, custom hostname limits.

## 2. Create flow (Workflow with durable steps)
1. Insert `tenants` row with status `provisioning` (idempotency key = signup id).
2. Create D1 -> record in `tenant_resources`.
3. Apply tenant migrations -> record `tenant_migrations`.
4. Create R2 and Vectorize resources.
5. Generate tenant data key; wrap with master key.
6. Deploy tenant Worker to the dispatch namespace with bindings.
7. Create hostname and verify DNS/TLS.
8. Seed Blueprint v1 (empty or vertical starter) and `tenant_meta`.
9. Create owner membership, require 2FA enrollment.
10. Set status `active`; audit `tenant.provisioned`.

Every step is idempotent and has a compensating action. On failure: retry with backoff, then roll back created resources and set `failed` with a clear reason. A reconciliation job compares `tenant_resources` with Cloudflare reality and reports drift.

## 3. Migrations across tenants
- Versioned, forward-only, each with a tested rollback or a restore plan.
- Rollout in waves: internal tenants -> canary tenants -> 10% -> all. Halt automatically on error rate.
- Backups before risky migrations (D1 Time Travel or export; verify current capabilities).
- Never run a migration without recording status per tenant in `tenant_migrations`.

## 4. Lifecycle
- **Suspend** (non-payment, abuse, owner request): block traffic and agents, keep data.
- **Export**: owner can export all data (JSON/CSV + files) on request.
- **Delete**: owner-initiated, with confirmation and a short grace period; then delete D1, R2, Vectorize, Worker, hostname, secrets; write a signed deletion record in the platform audit (no tenant data inside).

## 5. Security
- Provisioner uses a scoped API token (least privilege), stored as a secret, never available to agents.
- Tenant Worker can only access its own bindings. Verify by test.

## 6. Tests
- Full create in staging under a time budget; full delete leaves zero resources.
- Kill the workflow mid-way: retry converges or rolls back cleanly.
- Two tenants provisioned at once do not interfere.
- Migration wave halts when a canary fails.
- Tenant Worker cannot reach another tenant's bindings.

## 7. Implementation tasks
T-4-01 resource adapters (D1, R2, Vectorize, WfP, hostnames) behind interfaces; T-4-02 create Workflow; T-4-03 compensation + reconciliation; T-4-04 migration runner with waves; T-4-05 suspend/export/delete; T-4-06 tests.

## 8. Acceptance
One API call creates a working tenant in minutes; deleting it removes every trace; a deliberately failed step leaves no orphans.
