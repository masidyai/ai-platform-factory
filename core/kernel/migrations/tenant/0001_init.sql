-- Tenant D1 (one database per tenant). tenant_id is repeated on every table as defense in depth:
-- code must assert it equals the tenant of the current request on every query.
PRAGMA foreign_keys = ON;

CREATE TABLE tenant_meta (
  tenant_id TEXT PRIMARY KEY,
  schema_version TEXT NOT NULL,
  blueprint_version INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);

CREATE TABLE members (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  identity_id TEXT NOT NULL,                 -- refers to control-plane identities.id
  role TEXT NOT NULL CHECK (role IN ('owner','delegate','staff')),
  display_name TEXT,
  status TEXT NOT NULL CHECK (status IN ('active','revoked')) DEFAULT 'active',
  created_at INTEGER NOT NULL,
  UNIQUE (tenant_id, identity_id)
);

-- Owner-controlled delegation. Only the owner may create or revoke.
CREATE TABLE delegations (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  member_id TEXT NOT NULL REFERENCES members(id),
  scopes_json TEXT NOT NULL,                 -- e.g. {"tools":["refund.create"],"max_amount_minor":50000,"currency":"EGP"}
  valid_from INTEGER NOT NULL,
  expires_at INTEGER,
  revoked_at INTEGER,
  granted_by_member_id TEXT NOT NULL REFERENCES members(id),  -- must be role=owner (enforced in code and tests)
  created_at INTEGER NOT NULL
);

-- Per-tool tenant policy. DEFAULT for sensitive tools = always_ask. Owner-set only.
CREATE TABLE tool_policies (
  tenant_id TEXT NOT NULL,
  tool TEXT NOT NULL,
  enabled INTEGER NOT NULL DEFAULT 0,        -- 0/1. Tools are off until the owner enables them.
  mode TEXT NOT NULL CHECK (mode IN ('auto','always_ask','auto_under_limit')) DEFAULT 'always_ask',
  limit_amount_minor INTEGER,
  currency TEXT,
  set_by_member_id TEXT NOT NULL REFERENCES members(id),
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (tenant_id, tool),
  CHECK (mode <> 'auto_under_limit' OR (limit_amount_minor IS NOT NULL AND currency IS NOT NULL))
);

CREATE TABLE approval_requests (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  tool TEXT NOT NULL,
  risk_level TEXT NOT NULL CHECK (risk_level IN ('write_low','sensitive')),
  payload_json TEXT NOT NULL,                -- exact arguments to be executed
  payload_hash TEXT NOT NULL,                -- sha256 of canonical payload; executor re-checks
  summary TEXT NOT NULL,                     -- human-readable, shown to owner
  reason TEXT,                               -- why the agent proposes it
  proposed_by_kind TEXT NOT NULL CHECK (proposed_by_kind IN ('agent','member','system')),
  proposed_by_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending','approved','rejected','expired','executing','executed','failed','cancelled')) DEFAULT 'pending',
  expires_at INTEGER NOT NULL,
  decided_by_member_id TEXT REFERENCES members(id),
  decided_at INTEGER,
  decision_proof_json TEXT,                  -- step-up auth evidence (method, time, session id)
  idempotency_key TEXT NOT NULL,
  executed_at INTEGER,
  result_json TEXT,
  created_at INTEGER NOT NULL,
  UNIQUE (tenant_id, idempotency_key)
);
CREATE INDEX idx_approvals_status ON approval_requests(tenant_id, status, expires_at);

-- Append-only audit with hash chain.
CREATE TABLE audit_log (
  seq INTEGER PRIMARY KEY AUTOINCREMENT,
  tenant_id TEXT NOT NULL,
  ts INTEGER NOT NULL,
  actor_kind TEXT NOT NULL CHECK (actor_kind IN ('member','agent','system','operator_grant','customer')),
  actor_id TEXT NOT NULL,
  action TEXT NOT NULL,                      -- e.g. tool.invoked, approval.created, approval.decided, approval.executed
  target_type TEXT,
  target_id TEXT,
  summary_json TEXT NOT NULL,                -- NEVER secrets or full payment data
  prev_hash TEXT NOT NULL,
  hash TEXT NOT NULL
);
CREATE INDEX idx_audit_ts ON audit_log(tenant_id, ts);

-- Secrets: only ciphertext here. Data key is wrapped by a master key held outside the DB.
CREATE TABLE secrets (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  name TEXT NOT NULL,                        -- e.g. payments.paymob.api_key
  ciphertext BLOB NOT NULL,
  iv BLOB NOT NULL,
  wrapped_key BLOB NOT NULL,
  key_version INTEGER NOT NULL,
  created_by_member_id TEXT NOT NULL REFERENCES members(id),
  created_at INTEGER NOT NULL,
  rotated_at INTEGER,
  UNIQUE (tenant_id, name)
);

CREATE TABLE assets (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  r2_key TEXT NOT NULL,
  mime TEXT NOT NULL,
  size_bytes INTEGER NOT NULL,
  alt_text_ar TEXT,
  alt_text_en TEXT,
  created_at INTEGER NOT NULL
);
