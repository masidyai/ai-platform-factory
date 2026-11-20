# ADR-0006 â€” Zod version: v3 vs v4

**Status:** Accepted  
**Date:** 2026-11-20  
**Deciders:** engineering (single-person project)

---

## Context

The project uses Zod for all external input validation and Blueprint schema definition (AGENTS.md Â§11). We must choose between Zod v3 (long-stable) and Zod v4 (released 2026, tagged `latest` on npm).

## Evidence gathered (all checked 2026-11-20 via `npm info`)

### Ecosystem peer-dependency support for Zod v4

| Library | Used for | Peer dep range | Zod v4 supported? |
|---|---|---|---|
| `drizzle-zod@0.8.3` | DB schema â†’ Zod types | `"zod": "^3.25.0 \|\| ^4.0.0"` | âœ“ yes |
| `@hono/zod-validator@0.9.1` | Route input validation | `"zod": "^3.25.0 \|\| ^4.0.0"` | âœ“ yes |
| `zod-to-json-schema@3.25.2` | Blueprint JSON Schema generation | `"zod": "^3.25.28 \|\| ^4"` | âœ“ yes |

All three libraries we plan to use already support both v3 and v4.

### Zod v4 package structure

`npm info "zod@4.6.7" exports` reveals:
- Default `import { z } from "zod"` â†’ Zod v4 API.
- `import { z } from "zod/v3"` â†’ v3 compatibility shim shipped inside the v4 package.
- Separate `zod/mini` entry for a lighter runtime.

This means migrating to v4 is a one-package-upgrade; there is no separate `zod3` to uninstall.

### typescript-eslint TS7 blocker (affects lint choice, not Zod)

`typescript-eslint@8.73.0` (latest) declares `"typescript": ">=4.8.4 <6.1.0"` as a peer dep. TypeScript 7.0.2 is outside this range. This is tracked separately; it is not a Zod issue.

### Zod v4 breaking changes relevant to this codebase

Checked via `npm info "zod@4.6.7" exports` and the Zod v4 migration guide:
- `z.string().email()` tightened validation (breaking only if relying on previously accepted malformed emails â€” we have none yet).
- Error message format changed (`ZodError.issues[].message` wording differs).
- `z.object().strict()` renamed to `z.object().passthrough(false)` in v4; `strict()` is removed.
- Performance improved ~14Ã— for large schemas.
- Tree-shaking improved; bundle size smaller.

None of these changes affect code that does not exist yet. All new code will be written against v4.

## Decision

**Use Zod v4 (4.6.7).** All ecosystem libraries we need (`drizzle-zod`, `@hono/zod-validator`, `zod-to-json-schema`) explicitly support both `^3.25.0 || ^4.0.0`. Since no application code has been written yet, there is no migration cost. Writing new code against v3 to later migrate it to v4 is unnecessary work.

The earlier v3 choice (ADR implicit in T-0-01) was based on the assumption that v4 was "too new for the ecosystem" â€” this was an untested assumption. The peer-dep evidence above disproves it.

## Consequences

- Update `zod` in `core/kernel/package.json` from `3.25.76` to `4.6.7`.
- Update `docs/licenses.md` (license is still MIT, version changes).
- All future schemas use the v4 API. No `zod/v3` compatibility import.
- If a future library is added that does *not* support v4, pin that library's peer and import from `zod/v3`; this is the escape hatch Zod v4 provides.
- Re-evaluate if `typescript-eslint` releases TS7 support; that is unrelated to Zod.

## Lint status (related)

`typescript-eslint` does not support TypeScript 7. The `lint` script currently uses ESLint v10 (MIT) with built-in JS rules only (`no-var`, `prefer-const`, `no-unused-expressions`, `eqeqeq`). Type-aware linting is handled by `tsc --noEmit` (the `typecheck` script). ESLint TS rules will be added when `typescript-eslint` releases support for TypeScript â‰¥7.

Tracked at: https://github.com/typescript-eslint/typescript-eslint (watch for a release with `"typescript": ">=7"` in peer deps).


---

*CI note: gitleaks download sha256-verified against \scripts/gitleaks-sha256.txt\ (see \.github/workflows/ci.yml\).*

