# Spec 02: Model Gateway (Phase 2)

One entry point for every model call. No code calls a model provider directly.

## 1. Interface
```ts
interface ModelRequest {
  tenantId: string;            // from context
  actor: { kind: "agent" | "platform_agent" | "system"; id: string };
  task: "plan" | "build_blueprint" | "chat_reply" | "classify" | "summarize" | "embed" | "extract";
  tier: "high" | "standard" | "cheap";
  messages: ChatMessage[];
  tools?: ToolSchema[];
  maxOutputTokens: number;
  responseSchema?: ZodType;    // structured output validation
  idempotencyKey?: string;
}
run(req): Promise<ModelResult>   // includes usage, model used, cost estimate, cached flag
```

## 2. Routing
Config (not code) maps `task + tier -> ordered list of models`. Example intent: Architect and planning on a strong model; simple classification and replies on a cheaper one (Workers AI or a small hosted model). Fallback to the next model on provider errors or timeouts. Record which model answered.

## 3. Budgets
- Before each call: check the tenant's remaining budget (soft and hard limits in `tenant_budgets`). Soft: warn owner. Hard: refuse with a clear, translatable message; essential owner-facing functions continue in a reduced mode.
- Track in a Durable Object per tenant (atomic counters) and reconcile with Meter.
- Per-run limits: max steps, max tokens, max wall time. Prevent infinite loops.

## 4. Safety features
- Never include secrets or full payment data in prompts. A redaction layer scrubs known patterns (card numbers, API keys, tokens) before sending.
- Structured outputs are validated; invalid output is retried at most N times, then fails safely.
- Log metadata (tenant, task, model, tokens, latency, cost, cache hit), not full prompts by default. Prompt logging is opt-in per tenant and time-limited.

## 5. Cloudflare pieces
AI Gateway in front of providers for caching, rate limiting, analytics and fallbacks. Our wrapper adds tenant budgets and audit. Verify supported providers and limits at build time.

## 6. Tests
- Budget exhaustion stops calls gracefully with a clear message.
- Fallback works when the primary model errors.
- Redaction removes seeded secrets from prompts.
- Invalid structured output triggers retry then safe failure.
- No code path calls a provider without going through `run()` (lint rule or test scanning for provider SDK imports outside the gateway).

## 7. Implementation tasks
T-2-01 interface and config schema; T-2-02 provider adapters; T-2-03 AI Gateway wiring; T-2-04 budget Durable Object; T-2-05 redaction; T-2-06 usage events to Meter; T-2-07 tests above.

## 8. Acceptance
A demo tenant with a tiny budget makes calls until the hard limit, then receives a clean refusal; Meter shows exact usage.
