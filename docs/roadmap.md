# Roadmap

Rules: finish phases in order. A phase is done only when its **exit criteria** pass. Timelines are rough estimates for one person with AI coding tools.

| Phase | Spec | Estimate | Exit criteria (short) |
|---|---|---|---|
| 0 Foundation | specs/00 | 1-2 wk | CI deploys a hello Worker to staging and prod |
| 1 Kernel | specs/01 | 3-5 wk | Owner signs up, adds delegate, approves a test action, all in audit; isolation tests pass |
| 2 Model Gateway | specs/02 | 1-2 wk | Per-tenant budget stops calls gracefully |
| 3 Agent Runtime | specs/03 | 3-4 wk | Agent proposes a refund, nothing executes before approval |
| 4 Provisioner | specs/04 | 3-4 wk | One click makes a full tenant; delete wipes it |
| 5 Meter | specs/05 | 2-3 wk | Daily per-tenant cost and margin visible |
| 6 Platform Agents | specs/06 | 3-4 wk | Seeded fault is detected and reported with a proposed fix |
| 7 Blueprint Engine | specs/07 | 4-6 wk | Spoken description becomes a running store |
| 8 Theme and Sections | specs/08 | (parallel with 7) | RTL and LTR render; malicious JSON rejected |
| 9 Channels | specs/09 | 2-4 wk | Owner approves a WhatsApp-triggered refund via secure link |
| 10 Hardening and Launch | specs/10 | 3-4 wk | Pen test passed; closed beta of 5-10 tenants |

## Task format (for any AI tool)
Each task = one small, reviewable change.
```
ID: T-<phase>-<nn>
Spec: docs/specs/<file> section <n>
Goal: one sentence
Files to touch: paths
Tests first: list of failing tests to write
Done when: acceptance checks
Needs human review: yes/no (yes if auth, permissions, approvals, secrets, payments, isolation, provisioning)
```

## Phase 0 tasks
- T-0-01 Create monorepo, install TypeScript, Hono, Zod, Drizzle, Vitest, Wrangler (latest stable; record versions in docs/licenses.md).
- T-0-02 Hello Worker per env (dev, staging, prod) with Wrangler config.
- T-0-03 CI deploys staging on merge to main; prod on manual approval.
- T-0-04 Secrets policy: list of secrets, where stored, rotation notes.
- T-0-05 License check passes in CI.

## Phase 1 tasks (Kernel)
- T-1-01 Apply control-plane and tenant migrations (core/kernel/migrations).
- T-1-02 Typed DB layer with mandatory tenant scoping helper (a query without tenant scope fails to compile or throws).
- T-1-03 Auth: signup, login, passkey/TOTP 2FA, sessions.
- T-1-04 Memberships and roles: owner, delegate, staff. Delegation with scopes, limits, expiry, revoke.
- T-1-05 Tool registry in code with risk levels; default deny.
- T-1-06 `invokeTool` gateway: authz -> policy -> (execute | create approval).
- T-1-07 Approval flow: create, notify, decide with step-up auth, single-use execution, expiry.
- T-1-08 Audit log with hash chain and daily export.
- T-1-09 Secrets vault: envelope encryption, executor-only decrypt.
- T-1-10 Isolation and bypass test suite (see spec 01 section 9).
- T-1-11 Support grants: time-limited, owner-issued, audited.

Later phases: see each spec's "Implementation tasks" section.
