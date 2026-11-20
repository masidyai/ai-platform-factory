# Architecture

```
                      Owner / End customers
        (web chat, WhatsApp, voice, API, owner dashboard)
                              |
                         [ Channels ]            Workers
                              |
   +--------------------------+---------------------------+
   |                      Agent Runtime                   |   Agents SDK on Durable Objects
   |   Architect Agent   Operator Agents   (per tenant)   |
   +------------+-----------------------------+-----------+
                |                             |
         [ Model Gateway ]               [ Tool layer ]  MCP servers on Workers
          AI Gateway                           |
                |                              v
          Claude / Workers AI          +---------------+
                                       |    KERNEL     |  deterministic, no AI
                                       | authz, policy |
                                       | approvals,    |
                                       | audit, secrets|
                                       +-------+-------+
                                               |
        +--------------------+-----------------+----------------+
        |                    |                 |                |
   Tenant D1             Tenant R2       Tenant Vectorize   Payment gateway
   (data)                (files)         (memory / RAG)     (OWNER's account)

 Platform side:
   Control Plane (D1)  Provisioner (Workflows + Workers for Platforms)
   Meter (Queues + Analytics Engine + D1 rollups)   Platform Agents (ops, cost, support)
```

## Cloudflare mapping
| Layer | Product |
|---|---|
| Entry points / APIs | Workers (Hono) |
| Per-tenant code isolation | Workers for Platforms (dispatch namespace) |
| SQL data | D1 (control plane DB + one DB per tenant) |
| Files | R2 |
| Fast config/cache | KV |
| Agent state and coordination | Durable Objects, Agents SDK |
| Long jobs, retries | Workflows, Queues, Cron Triggers |
| Models | AI Gateway in front of Claude and Workers AI |
| Memory / search | Vectorize, AI Search |
| Usage analytics | Analytics Engine |
| Team access | Cloudflare Access |
| Abuse protection | WAF, Rate Limiting, Turnstile |

> Verify current limits, availability and pricing of each product before each phase (they change). Record findings in `docs/decisions/`.

## Two data planes
- **Control plane DB** (ours): tenants, resource registry, identities and memberships, plans, usage rollups, support grants, platform audit. No tenant business data.
- **Tenant DB** (theirs, one D1 per tenant): members, delegations, approvals, audit, tool policies, secrets (ciphertext), primitives. Platform staff cannot read it without an owner-issued, time-limited, audited grant.

## Request flow for a sensitive action (refund example)
1. Customer asks for a refund on WhatsApp.
2. Operator Agent gathers facts and calls tool `refund.create` through the Kernel.
3. Kernel sees risk level `sensitive`: stores an `approval_request` (payload hash), notifies the owner.
4. Owner opens a signed link, logs in with step-up 2FA, reviews, approves.
5. Executor Worker verifies approval (status, hash, expiry, single use, authority), then calls the owner's payment gateway with the owner's key, which only the executor can decrypt.
6. Audit entries written at every step. Customer is notified.

## Why brain/body
The AI can be wrong or manipulated (prompt injection). Anything that must be correct (who may do what, amounts, which credentials) is decided by deterministic code that the AI can only call, never replace.
