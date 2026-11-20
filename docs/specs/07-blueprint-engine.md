# Spec 07: Blueprint Engine and Architect Agent (Phase 7)

The Blueprint is the single source of truth for what a tenant's project is. The Architect Agent edits it; deterministic code validates and applies it.

## 1. Blueprint shape (v1)
```json
{
  "schemaVersion": 1,
  "meta": { "name": "Nour Shoes", "vertical": "store", "locale": "ar", "currency": "EGP" },
  "entities": {
    "primitives": ["parties", "catalog_items", "availability", "transactions", "payment_records", "conversations", "documents"],
    "attributes": {
      "catalog_items": [ { "key": "size", "type": "select", "options": ["38","39","40","41","42"] },
                          { "key": "color", "type": "text" } ]
    }
  },
  "tools": [
    { "name": "catalog.search", "enabled": true },
    { "name": "order.create", "enabled": true },
    { "name": "refund.create", "enabled": true, "mode": "always_ask" }
  ],
  "policies": [
    { "id": "returns", "kind": "returns", "status": "needs_owner_input" }
  ],
  "channels": [ { "type": "whatsapp", "enabled": false }, { "type": "web_chat", "enabled": true } ],
  "agents": [ { "id": "customer_operator", "tools": ["catalog.search", "order.create", "refund.create"], "instructions_ref": "prompts/store/customer_operator.md" } ],
  "theme": { "ref": "theme.json" },
  "pages": [ { "ref": "pages/home.json" } ]
}
```
A formal Zod/JSON Schema lives in `blueprints/schema/`. Every field has a type, limits, and defaults.

## 2. Hard rules enforced by the validator
1. No free-form code or HTML/JS anywhere.
2. Tools must exist in the Kernel registry; risk levels cannot be lowered by a Blueprint.
3. A sensitive tool cannot have mode `auto` (only `always_ask` or owner-set `auto_under_limit` with explicit limit).
4. **Policies (prices, discounts, returns, cancellation, terms) are `needs_owner_input` until the owner writes or approves the text.** The agent may draft; nothing is active until the owner approves.
5. Money amounts in entities/policies come only from owner-approved values.
6. Primitives are a closed set; attributes are typed and limited in number.
7. Agents can only reference tools enabled in the same Blueprint.
8. Channels need owner-provided credentials before `enabled` becomes true.

## 3. Applying a change (pipeline)
1. Architect proposes a **patch** (JSON Patch) against the current Blueprint.
2. Validator checks the result (section 2). Errors go back to the agent to fix (bounded retries).
3. Diff + plain-language summary shown to the owner, plus a **migration plan** (new columns/tables, data impact).
4. Owner approves (changes that touch policies, money, or data deletion always require approval; cosmetic changes may follow tenant settings).
5. Workflow applies: dry run on a copy, migrate, activate, store new `blueprint_versions` row.
6. One-click rollback to the previous version (data migrations are additive by default; destructive ones need a backup and explicit approval).

## 4. Migration safety
Additive-first: new nullable columns, new tables. Renames/deletes are multi-step (add, copy, switch, wait, remove). Always backup before destructive steps. Show the owner the data impact in plain words.

## 5. Architect conversation flow
1. Listen: owner describes the idea (text/voice).
2. Ask at most 3-5 clarifying questions (business type, channels, how customers pay, what must never happen automatically).
3. Pick the closest Vertical starter Blueprint, adapt it.
4. Show a preview and a plain summary. Ask for the owner's policy decisions explicitly.
5. Apply after approval.

## 6. Vertical starters
`blueprints/store/` first, `blueprints/clinic/` or `booking/` second to prove the primitives are general. Each vertical ships: blueprint, prompts, sample data, section selection, eval cases.

## 7. Evaluation
Build a set of 30+ test conversations per vertical (owner descriptions -> expected Blueprint properties). Score with automated checks (valid, safe, complete) plus human review. Track regressions on every prompt/model change.

## 8. Tests
- Invalid or malicious Blueprints (code injection, lowering risk levels, auto mode on refund) are rejected.
- A Blueprint patch that deletes a column requires backup + owner approval.
- Rollback restores the previous behavior.
- Two verticals run on the same primitives without schema changes to the core.

## 9. Implementation tasks
T-7-01 Blueprint schema + validator; T-7-02 patch/diff + plain-language summary; T-7-03 migration planner; T-7-04 apply Workflow + versions + rollback; T-7-05 store vertical starter; T-7-06 Architect Agent prompts + flow; T-7-07 evals; T-7-08 second vertical.

## 10. Acceptance
A non-technical owner describes a shoe store in one session, approves the preview, and gets a working store with agent, pages and no active prices/policies until they approve them.
