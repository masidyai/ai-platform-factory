# Spec 05: Meter and Billing (Phase 5)

Know each tenant's real cost; price transparently; enforce budgets.

## 1. Events
```ts
interface UsageEvent {
  tenantId: string; ts: number;
  kind: "ai_input_tokens" | "ai_output_tokens" | "ai_cached_tokens" | "request" | "do_request" | "storage_bytes" | "vector_query" | "message_out";
  quantity: number;
  model?: string; source: "gateway" | "runtime" | "channel" | "cron";
  estCostMicros: number;     // millionths of USD, from a price table
}
```
Emit from Model Gateway, runtime, channels. Send through Queues; write to Analytics Engine for fast aggregation; roll up daily into `usage_daily`.

## 2. Price table
Config file `core/meter/prices.json` with provider/model unit prices and effective dates. **Prices change: update it from official pricing pages and record the source and date.** Never hardcode prices elsewhere.

## 3. Budgets and plans
- Plan = fixed monthly subscription + included AI budget (cap). Over cap: soft warning, then hard stop or optional owner-approved top-up (a money action: owner approves).
- Owner dashboard shows usage so far, projected month, and what is left.
- Alerts to us when a tenant's cost exceeds an expected ratio of its plan price.

## 4. Our own billing (separate from owners' payments)
- We bill tenants for **our subscription** through a payment provider that is ours. Tenants' customer payments never touch our account (ADR-0002).
- Invoices state: subscription + AI usage, clear single total, no hidden fees.

## 5. Margin view
Daily table: tenant, revenue (plan), cost (sum of est cost), margin, top cost drivers. Use it to tune plans and model routing.

## 6. Tests
- Event ingestion is idempotent (duplicate event ids ignored).
- Daily rollup equals the sum of raw events within tolerance.
- Budget thresholds fire at exact boundaries.
- Price table change affects only events after its effective date.

## 7. Implementation tasks
T-5-01 event schema + queue producer helpers; T-5-02 consumer -> Analytics Engine + D1 rollup; T-5-03 price table + cost estimator; T-5-04 budget evaluation + alerts; T-5-05 owner usage API; T-5-06 margin report; T-5-07 subscription billing integration (our own account).

## 8. Acceptance
The margin report shows each demo tenant's cost per day within a small error of the provider bill, and budgets stop usage at the configured cap.
