# Spec 00: Foundation (Phase 0)

Goal: a repo and delivery pipeline where every later phase can ship safely.

## 1. Environments
| Env | Purpose | Cloudflare account/project | Data |
|---|---|---|---|
| dev | local + personal preview | local Wrangler, remote bindings as needed | fake only |
| staging | integration, pen-test rehearsal | separate account or clearly separated resources | synthetic tenants |
| prod | real tenants | production account | real |

Never share D1/R2/KV/secrets between environments. Name resources `<env>-<component>-<purpose>`.

## 2. Repo rules
- pnpm workspaces monorepo (see root files). TypeScript strict.
- Libraries (verify license before adding; record in docs/licenses.md): Hono, Zod, Drizzle, Vitest and the Workers test pool, Wrangler.
- Each package: `src/`, `test/`, `package.json` with `typecheck`, `test`, `lint` scripts.
- Conventional commits. Small PRs (<400 changed lines where possible).
- Migrations are append-only. Never edit one that has run in any shared environment.

## 3. CI/CD
- PR: install (frozen lockfile), typecheck, tests, license check, secret scan, dependency audit.
- Merge to main: deploy to staging.
- Production: manual approval step; deploy with rollback instructions in the PR description.
- Deploy tokens: least privilege, per environment, stored as CI secrets, rotated on a schedule.

## 4. Secrets policy
Write a table in `docs/secrets.md` listing every secret, owner, where stored, rotation period. Rules: never in code, logs, error messages, or model context. Local dev uses `.dev.vars` (git-ignored).

## 5. Observability baseline
- Structured JSON logs with `request_id`, `tenant_id`, `actor`. No secrets, no full payloads.
- Workers Logs enabled. Alert on error-rate spikes.

## 6. Definition of done (every task)
Tests added and passing; typecheck and license check pass; docs/spec updated if behavior changed; human review done for sensitive areas; deployed to staging and smoke-tested.

## 7. Implementation tasks
See docs/roadmap.md Phase 0 (T-0-01 to T-0-05).

## 8. Acceptance
A hello-world Worker deploys to staging and prod through CI. A PR with a disallowed license fails CI.
