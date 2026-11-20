# Spec 01: Kernel (Phase 1)

The Kernel is deterministic code (no AI inside). It is the guard: identity, permissions, tool gateway, approvals, audit, secrets.

## 1. Schemas
See `core/kernel/migrations/control-plane/0001_init.sql` and `core/kernel/migrations/tenant/*.sql`. Read them first. Change only via new migrations.

## 2. Identity and auth
- Email-based signup with verification. Passkeys (WebAuthn) and/or TOTP for 2FA. Owners must enroll 2FA before enabling any sensitive tool.
- Sessions: short-lived, httpOnly, secure cookies; session list with revoke.
- Library choice is a pending decision. Candidates must be open source with an allowlisted license, work on Workers + D1, and support passkeys/TOTP. Evaluate 2-3 and record an ADR. Fallback: implement with vetted primitives (Web Crypto, a WebAuthn library) behind our own `AuthService` interface.
- Operator (staff) auth is separate: Cloudflare Access plus operator table.

## 3. Roles and delegation
- Roles: `owner` (exactly one per tenant), `delegate`, `staff`.
- Delegation row = explicit scopes (tool allowlist, max amount, currency), validity window, revocable at any time. Only the owner can create or revoke. A delegate cannot delegate.
- Ownership transfer is a sensitive flow: current owner signs with step-up 2FA, new owner accepts with 2FA, audited.
- Backup recovery for a lost owner account: documented identity-verification process, owner-side only, audited, never "operator approves in their place" for money/policy.

## 4. Tool registry and gateway
Tools are defined in code, never by tenants or agents.
```ts
type RiskLevel = "read" | "write_low" | "sensitive";
interface ToolDef<I, O> {
  name: string;                 // "refund.create"
  risk: RiskLevel;
  input: ZodType<I>;
  output: ZodType<O>;
  summarize(input: I): string;  // human text for approvals
  amountOf?(input: I): { minor: number; currency: string } | null;
  execute(ctx: ExecCtx, input: I): Promise<O>;   // runs ONLY in executor context
}
```
`invokeTool(ctx, name, rawInput)` algorithm:
1. Resolve `tenant_id` from the authenticated context (never from input).
2. Tool exists? Enabled for the tenant (`tool_policies.enabled`)? Else deny.
3. Validate input with Zod. Reject on failure.
4. Caller authorized? (agent identity's allowed tools; or member/delegation scopes and limits.)
5. By risk:
   - `read`: execute.
   - `write_low`: execute if policy `auto`; else create approval.
   - `sensitive`: **always** create an approval unless the owner set `auto_under_limit` and the amount is strictly below the limit and currency matches. Default is `always_ask`. No code path may skip this.
6. Write audit entries (`tool.invoked`, `approval.created`, ...).

## 5. Approval lifecycle
`pending -> approved -> executing -> executed` (or `rejected`, `expired`, `failed`, `cancelled`).
- Creation: store canonical payload + `payload_hash` (sha256 of canonical JSON), `expires_at` (default 24h; configurable), `idempotency_key`.
- Notify owner (and eligible delegates) with a **signed, single-use link** to the authenticated approval page. Never approve by replying "yes" in a chat.
- Decision: approval page requires fresh step-up 2FA (within N minutes). Store `decision_proof_json` (method, time, session id). Show the exact `summary` and amounts.
- Authority check: decider is the owner, or a delegate whose active delegation covers the tool, amount, and currency.
- Execution (executor Worker, separate from the agent runtime):
  1. Atomically move `approved -> executing` (compare-and-set; one winner).
  2. Recompute `payload_hash`; must match stored hash.
  3. Check not expired and not revoked.
  4. Decrypt needed secret inside the executor only. Call the owner's gateway.
  5. Store result; `executed` or `failed`. Audit.
- Retries are safe through idempotency keys end to end (including calls to the payment gateway).
- A rejected, expired, or cancelled approval can never be executed.

## 6. Audit
- Append-only table with hash chain: `hash = sha256(prev_hash || canonical(entry))`.
- Written only through `audit.append()`. No update/delete code paths exist.
- Daily export to object storage with retention lock if available (verify R2 bucket lock capabilities).
- Verification job recomputes the chain and alerts on mismatch.
- Never store secrets or full payment data. Store summaries and references.

## 7. Secrets vault
- Envelope encryption: random data key per secret (AES-GCM via Web Crypto), wrapped by a master key kept outside the DB (Workers secret / Secrets Store). Store ciphertext, iv, wrapped key, key version.
- Only the executor/payments module can decrypt. Agent runtime, model gateway, logs and operators never receive plaintext.
- Rotation and re-wrap procedure documented and tested.

## 8. Operator access
No standing access to tenant DBs. Support flow: owner creates `support_grants` (scope, reason, short expiry) -> operator uses a scoped read path -> every access audited in both the platform and tenant logs. Grants are revocable instantly.

## 9. Mandatory tests (CI must run these)
1. Tenant A session cannot read/write tenant B data through any Kernel API.
2. Calling a sensitive tool without approval never executes.
3. Tampering with the payload after approval makes execution fail (hash mismatch).
4. Expired, rejected, cancelled approvals cannot execute.
5. Double execution attempt: exactly one succeeds.
6. A delegate cannot exceed scope, amount, currency, or expiry; revoked delegation stops working immediately.
7. No operator/super-admin route can approve on behalf of an owner.
8. Auto-approve limit: amount equal to the limit requires approval; currency mismatch requires approval.
9. Audit chain verification detects a modified row.
10. Secrets never appear in logs, audit rows, or error responses.
11. A tool not in the registry is denied.

## 10. Implementation tasks
T-1-01 to T-1-11 in docs/roadmap.md. Suggested order: migrations -> tenant-scoped DB helper -> auth -> roles/delegation -> registry + invokeTool -> approvals + executor -> audit -> secrets -> support grants -> full test suite.

## 11. Acceptance
An owner signs up, enrolls 2FA, adds a delegate with a 500 EGP refund limit, an agent proposes a 300 EGP refund (delegate can approve) and a 900 EGP refund (only owner can approve); everything appears in the audit chain; all 11 tests pass.
