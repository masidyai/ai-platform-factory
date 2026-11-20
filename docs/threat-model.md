# Threat model (initial)

| # | Threat | Impact | Primary controls |
|---|---|---|---|
| T1 | Cross-tenant data access | Severe | Per-tenant D1/R2/Vectorize; tenant_id from session only; isolation tests in CI; Workers for Platforms |
| T2 | Prompt injection via customer message, document, web page, tool result | Severe | Data vs instruction separation; tool args validated by schema; sensitive actions need owner approval; no secrets in model context |
| T3 | Agent executes money/policy action alone | Severe | Kernel risk levels; executor verifies signed approval; payload hash; single use |
| T4 | Operator (us) reads tenant data or approves for owner | Severe | No default access; owner-issued time-limited grants; no super-admin approval path; platform audit |
| T5 | Stolen owner session | High | Step-up 2FA for approvals; short sessions; device/session list; approval links are single-use and expire |
| T6 | Tenant payment keys leaked | Severe | Envelope encryption; decrypt only in executor Worker; never logged; never in model context |
| T7 | Cost explosion (runaway agent loops, abuse) | High | Per-tenant budgets at gateway; step limits per run; rate limits; anomaly alerts |
| T8 | Malicious Blueprint/theme JSON | High | Schema validation; no raw HTML/JS; allowlisted section types; asset IDs only |
| T9 | Webhook spoofing (WhatsApp, payment gateway) | High | Signature verification; replay protection; idempotency keys |
| T10 | Bad migration breaks tenants | High | Versioned migrations; canary tenants; backups/Time Travel; rollback plan |
| T11 | Supply chain (dependency compromise) | High | Pin versions, lockfile, license/vuln scans, no unreviewed new deps |
| T12 | Audit tampering | High | Hash chain; export to locked storage; separate write path |
| T13 | Legal/privacy exposure | High | Data minimization, export/delete flows, lawyer review per target country |

Review this table at the start of every phase and add what you learn.
