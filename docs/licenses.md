# Dependency and license register

Policy: AGENTS.md section 12. Add a row **before** adding a dependency. Verify the LICENSE file in the actual repository/package, not a summary.

## Phase 0 (T-0-01) — verified 2026-11-20

| Package | Purpose | Version | License | Notes |
|---|---|---|---|---|
| typescript | TypeScript compiler | 7.0.2 | Apache-2.0 | LICENSE file verified in microsoft/TypeScript repo |
| hono | HTTP framework on Workers | 4.13.19 | MIT | LICENSE file verified in honojs/hono repo |
| zod | Validation (v4; ecosystem support confirmed — see ADR-0006) | 4.6.7 | MIT | LICENSE file verified in colinhacks/zod repo |
| drizzle-orm | D1 queries | 0.45.4 | Apache-2.0 | LICENSE file verified in drizzle-team/drizzle-orm repo |
| drizzle-kit | Drizzle migrations CLI | 0.31.11 | MIT | LICENSE file verified in drizzle-team/drizzle-orm repo |
| vitest | Tests (v5; compatible with new vitest-plugin) | 5.1.1 | MIT | LICENSE file verified in vitest-dev/vitest repo |
| @cloudflare/vitest-plugin | Workers test plugin (replaces deprecated vitest-pool-workers) | 1.8.5 | MIT | LICENSE file verified in cloudflare/workers-sdk repo |
| wrangler | Deploy CLI | 4.165.0 | MIT OR Apache-2.0 | LICENSE file verified in cloudflare/workers-sdk repo |
| @cloudflare/workers-types | Workers global types | 5.20261104.1 | MIT OR Apache-2.0 | Pinned to version ≥14 days old (published 2026-11-04; verified via `npm view time`). LICENSE in cloudflare/workers-types repo |

## Reviewed transitive exceptions (not direct dependencies)
| Package | License | Why excepted | Reviewed |
|---|---|---|---|
| lightningcss* (all platform variants) | MPL-2.0 | Transitive dep of vite/wrangler/vitest toolchain. MPL-2.0 is file-level copyleft; we do not modify or fork these files. Exception only applies to devDependencies; prod check (`--prod`) has no exceptions. | 2026-11-20 |

## Explicitly rejected CI actions
| Tool | Reason | Alternative used |
|---|---|---|
| gitleaks/gitleaks-action@v2+ | Commercial license since v2.0.0; requires paid key for org repos. Violates AGENTS.md §12. | gitleaks CLI v8.30.1 (MIT) installed directly in CI. |

## Pending decisions (not yet installed)
| Package | Purpose | Status |
|---|---|---|
| shadcn/ui (copied components) | UI components | Pending Phase 7/8; MIT verified in shadcn-ui/ui repo |
| Tailwind CSS | Styling | Pending Phase 7/8; MIT |
| Radix UI | UI primitives | Pending Phase 7/8; MIT |
| Auth library | Auth (passkey/TOTP) | Pending ADR (spec 01); license must be verified before install |
| WebAuthn library | Passkeys | Pending ADR (spec 01) |

## Fonts (SIL OFL; verify each before use)
Cairo, Tajawal, Noto Sans Arabic, IBM Plex Sans Arabic, Inter — pending Phase 7/8.

## Forbidden without human approval
GPL, AGPL, LGPL, source-available/custom licenses (e.g. Shopify Dawn theme), paid template licenses, unlicensed code.
