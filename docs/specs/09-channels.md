# Spec 09: Channels (Phase 9)

How owners and end customers talk to the system.

## 1. Channels (order)
1. Web chat widget (WebSocket to a Durable Object session).
2. WhatsApp (Business Cloud API through Worker webhooks).
3. Owner dashboard (approvals, usage, review).
4. Voice and API later.

## 2. Common channel contract
```ts
interface InboundEvent { tenantId: string; channel: string; externalId: string; from: string; text?: string; media?: MediaRef[]; ts: number }
interface OutboundMessage { tenantId: string; channel: string; to: string; text: string; templateId?: string }
```
Inbound -> normalize -> dedupe by `(tenant_id, external_id)` -> conversation -> agent runtime. Outbound goes through a rate-limited sender with delivery status tracking.

## 3. WhatsApp specifics
- Verify the webhook signature on every request; reject invalid or replayed events.
- Respect Meta's current rules for conversation windows, message templates, opt-in and opt-out. **Verify the latest policy and pricing before launch.**
- Store consent state per customer. Honor opt-out immediately.
- Tenant owner connects their own WhatsApp Business account (credentials stored in the vault).
- Map each phone number id to exactly one tenant. Unknown ids are rejected.

## 4. Owner approvals over chat (important)
Never execute from a plain "yes" reply. The owner receives a short message with a **signed single-use link**. The link opens the authenticated approval page (step-up 2FA), showing the exact action and amount. After approval, the executor runs and the owner gets a confirmation.

## 5. Owner dashboard (minimal, for review not operation)
- Approval queue with full detail and history.
- Usage and cost this month, remaining budget.
- Conversations needing handoff.
- Blueprint versions with diff and rollback.
- Delegations and support grants (create/revoke).
Built from the section library and shadcn/ui (spec 08). Arabic RTL first.

## 6. Human handoff
Any conversation can flip to `handoff`: the agent stops replying and the owner/staff takes over. Triggers: customer asks for a human, repeated agent failure, sensitive complaint keywords (configurable).

## 7. Tests
- Spoofed webhook rejected; replayed event ignored.
- Duplicate inbound event creates one message.
- Opt-out blocks further outbound.
- Phone number mapped to tenant A can never write into tenant B.
- Approval link: single use, expires, rejects without step-up 2FA.

## 8. Implementation tasks
T-9-01 channel contract + normalizer; T-9-02 web chat DO; T-9-03 WhatsApp adapter + signature check; T-9-04 consent/opt-out; T-9-05 approval links + page; T-9-06 owner dashboard; T-9-07 handoff.

## 9. Acceptance
A customer asks for a refund on WhatsApp; the owner gets a secure link, approves with 2FA, and the customer is notified; every step is audited.
