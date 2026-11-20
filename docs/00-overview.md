# Overview

## One sentence
Ready infrastructure where an owner (company or idea holder) describes a business in conversation, and AI agents build it, run it day to day, and grow it, while the owner keeps every financial and policy decision.

## What we are building
A **factory of platforms**, not one product. Think "Shopify or Wix", but AI-native from the first day: no add-on apps, no template marketplace, no complex settings screens. The interface is **intent** ("add a Black Friday offer, 20% off shoes") and the system executes through safe, validated tools.

## Non-negotiable principles
1. The owner is the only decision-maker for money and policy. Not the platform operator, not the AI.
2. AI proposes, owner approves, deterministic code executes.
3. Money flows directly to the owner's own payment-gateway account. The platform never holds customer funds.
4. Strict tenant isolation. `tenant_id` everywhere.
5. The Architect Agent edits a validated Blueprint (JSON), never free-form code.
6. Open-source dependencies only (allowlisted licenses).
7. Transparent single pricing: subscription + capped AI usage. Not "free": AI has real cost.
8. We do not compete feature-for-feature with anyone. We offer a different model: intent instead of screens.

## Glossary
- **Tenant**: one customer business and its isolated environment.
- **Owner**: the single accountable human of a tenant.
- **Delegate**: a person the owner authorizes with limited, revocable powers.
- **Blueprint**: structured JSON describing a project (entities, tools, policies, channels, theme, pages).
- **Vertical**: a business domain with its own blueprint (store, clinic, booking...).
- **Primitive**: shared building block (party, catalog item, availability, transaction, payment record, conversation, document).
- **Tool**: a named action an agent may request (search, book, refund...). Has a risk level.
- **Approval**: owner-signed permission to execute one specific sensitive action.
- **Kernel**: deterministic core that enforces identity, permissions, approvals, audit.
- **Control plane**: our own platform-level system (tenants, resources, usage, billing).
- **Brain / Body**: AI (brain) proposes; deterministic code (body) enforces and executes.
