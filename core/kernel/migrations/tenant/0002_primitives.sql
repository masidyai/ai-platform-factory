-- Shared business primitives. Verticals configure and combine them; they do not fork them.
-- Money: integer minor units + currency. Timestamps: epoch ms.

CREATE TABLE parties (            -- customer, supplier, employee, patient...
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  display_name TEXT NOT NULL,
  phone TEXT,
  email TEXT,
  attributes_json TEXT NOT NULL DEFAULT '{}',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
CREATE INDEX idx_parties_tenant ON parties(tenant_id, kind);

CREATE TABLE catalog_items (      -- product, service, resource
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  sku TEXT,
  name_ar TEXT,
  name_en TEXT,
  description_ar TEXT,
  description_en TEXT,
  price_minor INTEGER,
  currency TEXT,
  status TEXT NOT NULL CHECK (status IN ('draft','active','archived')) DEFAULT 'draft',
  attributes_json TEXT NOT NULL DEFAULT '{}',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
CREATE INDEX idx_catalog_tenant ON catalog_items(tenant_id, kind, status);

CREATE TABLE availability (       -- stock level or time slot
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  catalog_item_id TEXT NOT NULL REFERENCES catalog_items(id),
  kind TEXT NOT NULL CHECK (kind IN ('stock','slot')),
  quantity INTEGER,
  starts_at INTEGER,
  ends_at INTEGER,
  capacity INTEGER,
  reserved INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX idx_availability_item ON availability(tenant_id, catalog_item_id, starts_at);

CREATE TABLE transactions (       -- order, booking, subscription
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  party_id TEXT REFERENCES parties(id),
  status TEXT NOT NULL,
  total_minor INTEGER NOT NULL DEFAULT 0,
  currency TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
CREATE INDEX idx_transactions_tenant ON transactions(tenant_id, kind, status);

CREATE TABLE transaction_lines (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  transaction_id TEXT NOT NULL REFERENCES transactions(id),
  catalog_item_id TEXT REFERENCES catalog_items(id),
  availability_id TEXT REFERENCES availability(id),
  quantity INTEGER NOT NULL DEFAULT 1,
  unit_price_minor INTEGER NOT NULL,
  currency TEXT NOT NULL
);

-- Record of payments that happened at the OWNER's gateway. We store references, never card data.
CREATE TABLE payment_records (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  transaction_id TEXT REFERENCES transactions(id),
  gateway TEXT NOT NULL,
  gateway_ref TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('charge','refund','payout')),
  amount_minor INTEGER NOT NULL,
  currency TEXT NOT NULL,
  status TEXT NOT NULL,
  approval_request_id TEXT REFERENCES approval_requests(id),  -- required for refunds
  created_at INTEGER NOT NULL,
  UNIQUE (tenant_id, gateway, gateway_ref)
);

CREATE TABLE conversations (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  channel TEXT NOT NULL,
  party_id TEXT REFERENCES parties(id),
  status TEXT NOT NULL CHECK (status IN ('open','closed','handoff')) DEFAULT 'open',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE messages (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL REFERENCES conversations(id),
  direction TEXT NOT NULL CHECK (direction IN ('in','out')),
  sender_kind TEXT NOT NULL CHECK (sender_kind IN ('customer','agent','member','system')),
  body TEXT NOT NULL,
  external_id TEXT,
  created_at INTEGER NOT NULL,
  UNIQUE (tenant_id, external_id)
);

CREATE TABLE documents (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  title TEXT,
  asset_id TEXT REFERENCES assets(id),
  text_content TEXT,
  created_at INTEGER NOT NULL
);

-- Blueprint versions (see spec 07). One row per applied version; enables rollback.
CREATE TABLE blueprint_versions (
  version INTEGER PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  blueprint_json TEXT NOT NULL,
  applied_by_kind TEXT NOT NULL,
  approved_by_member_id TEXT REFERENCES members(id),
  created_at INTEGER NOT NULL
);
