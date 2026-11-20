-- Control-plane D1 (platform level). NO tenant business data here.
-- Conventions: ids are ULID text; timestamps are integer epoch milliseconds; money in integer minor units.
PRAGMA foreign_keys = ON;

CREATE TABLE plans (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  monthly_price_minor INTEGER NOT NULL,
  currency TEXT NOT NULL,
  ai_budget_minor INTEGER NOT NULL,          -- capped AI usage included, in currency minor units
  limits_json TEXT NOT NULL DEFAULT '{}',    -- storage, seats, channels...
  created_at INTEGER NOT NULL
);

CREATE TABLE tenants (
  id TEXT PRIMARY KEY,
  slug TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('provisioning','active','suspended','deleting','deleted','failed')),
  vertical TEXT,
  plan_id TEXT REFERENCES plans(id),
  locale TEXT NOT NULL DEFAULT 'ar',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE tenant_resources (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL REFERENCES tenants(id),
  kind TEXT NOT NULL CHECK (kind IN ('d1','r2','vectorize','worker','hostname','queue','kv')),
  external_id TEXT NOT NULL,
  config_json TEXT,
  status TEXT NOT NULL CHECK (status IN ('creating','ready','failed','deleting','deleted')),
  created_at INTEGER NOT NULL,
  UNIQUE (tenant_id, kind, external_id)
);
CREATE INDEX idx_tenant_resources_tenant ON tenant_resources(tenant_id);

-- Login identities. Credentials (passkeys/TOTP/sessions) live in the auth library's tables (see spec 01).
CREATE TABLE identities (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  email_verified_at INTEGER,
  disabled_at INTEGER,
  created_at INTEGER NOT NULL
);

CREATE TABLE memberships (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL REFERENCES tenants(id),
  identity_id TEXT NOT NULL REFERENCES identities(id),
  role TEXT NOT NULL CHECK (role IN ('owner','delegate','staff')),
  status TEXT NOT NULL CHECK (status IN ('active','revoked')) DEFAULT 'active',
  created_at INTEGER NOT NULL,
  UNIQUE (tenant_id, identity_id)
);
-- Exactly one active owner per tenant. Ownership transfer is a sensitive flow (see spec 01).
CREATE UNIQUE INDEX one_active_owner_per_tenant ON memberships(tenant_id) WHERE role = 'owner' AND status = 'active';

-- Platform staff. Separate from tenant identities.
CREATE TABLE operators (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  role TEXT NOT NULL CHECK (role IN ('admin','support','finance','readonly')),
  disabled_at INTEGER,
  created_at INTEGER NOT NULL
);

-- Operator access to tenant data exists ONLY through an owner-issued, time-limited grant.
CREATE TABLE support_grants (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL REFERENCES tenants(id),
  operator_id TEXT NOT NULL REFERENCES operators(id),
  scope_json TEXT NOT NULL,                 -- what may be read (e.g. {"tables":["messages"],"mode":"read"})
  reason TEXT NOT NULL,
  granted_by_identity_id TEXT NOT NULL REFERENCES identities(id),  -- must be the tenant owner
  expires_at INTEGER NOT NULL,
  revoked_at INTEGER,
  created_at INTEGER NOT NULL
);
CREATE INDEX idx_support_grants_tenant ON support_grants(tenant_id, expires_at);

CREATE TABLE usage_daily (
  tenant_id TEXT NOT NULL REFERENCES tenants(id),
  day TEXT NOT NULL,                        -- YYYY-MM-DD (UTC)
  kind TEXT NOT NULL,                       -- ai_input_tokens, ai_output_tokens, requests, storage_bytes, do_requests...
  quantity REAL NOT NULL,
  est_cost_micros INTEGER NOT NULL DEFAULT 0,   -- estimated cost in millionths of USD
  PRIMARY KEY (tenant_id, day, kind)
);

CREATE TABLE tenant_budgets (
  tenant_id TEXT PRIMARY KEY REFERENCES tenants(id),
  period TEXT NOT NULL DEFAULT 'month',
  soft_limit_micros INTEGER NOT NULL,
  hard_limit_micros INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE tenant_migrations (
  tenant_id TEXT NOT NULL REFERENCES tenants(id),
  version TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending','applied','failed','rolled_back')),
  applied_at INTEGER,
  error TEXT,
  PRIMARY KEY (tenant_id, version)
);

-- Append-only platform audit with hash chain (written only by the Kernel audit module).
CREATE TABLE platform_audit_log (
  seq INTEGER PRIMARY KEY AUTOINCREMENT,
  ts INTEGER NOT NULL,
  actor_kind TEXT NOT NULL CHECK (actor_kind IN ('operator','platform_agent','system','identity')),
  actor_id TEXT NOT NULL,
  tenant_id TEXT,
  action TEXT NOT NULL,
  summary_json TEXT NOT NULL,               -- never secrets or full payment data
  prev_hash TEXT NOT NULL,
  hash TEXT NOT NULL
);
CREATE INDEX idx_platform_audit_tenant ON platform_audit_log(tenant_id, ts);
