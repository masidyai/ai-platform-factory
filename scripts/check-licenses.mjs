// Fails if any dependency uses a license outside the allowlist (see AGENTS.md section 12).
// Assumes `pnpm licenses list --json` returns { "<license>": [ { name, versions, ... } ] }.
// Verify this output shape on first run and adjust if pnpm changes it.
//
// Runs in two modes:
//   node scripts/check-licenses.mjs         -- checks all deps (dev + prod)
//   node scripts/check-licenses.mjs --prod  -- checks only production deps (strict; no dev exceptions)
import { execSync } from "node:child_process";

const ALLOWED = new Set([
  "MIT", "Apache-2.0", "BSD-2-Clause", "BSD-3-Clause", "ISC",
  "CC0-1.0", "0BSD", "BlueOak-1.0.0", "Python-2.0", "OFL-1.1", "Unlicense",
]);

// Dev-only exceptions: transitive toolchain deps that cannot be removed.
// These are NEVER allowed in production dependency trees (--prod check).
// Format: prefix string (matched with startsWith) -> { license, reason, reviewedAt }
//
// PENDING HUMAN APPROVAL (marked below): LGPL-3.0 entries require explicit sign-off
// per AGENTS.md §12 and §13 before they can be treated as approved.
const DEV_EXCEPTIONS = [
  {
    prefix: "lightningcss",
    license: "MPL-2.0",
    reason: "Transitive dep of vite/wrangler/vitest toolchain. MPL-2.0 is file-level copyleft; we do not modify or fork these files. No effect on our application code.",
    reviewedAt: "2026-11-20",
    approved: true,
  },
  // AWAITING HUMAN APPROVAL — do not set approved:true until owner confirms.
  // @img/sharp-libvips-* are optional platform-native binaries inside wrangler's image
  // resizing toolchain. We do not modify, link against, or ship them in our product.
  // LGPL-3.0 is on the AGENTS.md §12 forbidden list; adding this exception requires
  // explicit human sign-off (AGENTS.md §13). See T-0-01 second-review discussion.
  {
    prefix: "@img/sharp-libvips-",
    license: "LGPL-3.0-or-later",
    reason: "Optional platform-native binary inside wrangler's sharp dep. Not shipped in product. AWAITING HUMAN APPROVAL.",
    reviewedAt: "PENDING",
    approved: false,
  },
];

const isProd = process.argv.includes("--prod");
const cmd = isProd ? "pnpm licenses list --prod --json" : "pnpm licenses list --json";

const raw = execSync(cmd, { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
const byLicense = JSON.parse(raw);

const bad = [];
for (const [license, pkgs] of Object.entries(byLicense)) {
  const parts = license.replace(/[()]/g, "").split(/\s+(?:OR|AND)\s+/i);
  const ok = parts.some((p) => ALLOWED.has(p.trim()));
  if (ok) continue;

  for (const p of pkgs) {
    if (!isProd && DEV_EXCEPTIONS.some((e) => e.approved && p.name.startsWith(e.prefix))) continue;
    bad.push(`${p.name} (${license})`);
  }
}

if (bad.length) {
  console.error(`Disallowed licenses (${isProd ? "prod" : "all"} deps):\n` + bad.map((b) => " - " + b).join("\n"));
  process.exit(1);
}
console.log(`License check passed (${isProd ? "prod" : "all"} deps).`);
