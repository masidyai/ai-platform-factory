# AI Platform Factory (Core)

AI-native infrastructure on Cloudflare. Owners describe a business in conversation; AI agents build and run it.
The platform operator and the AI never decide money or policy: **the owner does**.

## Start here
1. Read `AGENTS.md` (rules) and `docs/00-overview.md`.
2. Follow `docs/roadmap.md` in order (Phase 0 first).
3. Use `docs/ai-workflow.md` to drive any AI coding tool.

## Layout
```
core/kernel          identity, permissions, approvals, audit, tool registry
core/model-gateway   one entry for all model calls (AI Gateway wrapper)
core/agent-runtime   agents on Durable Objects
core/provisioner     per-tenant environment creation
core/meter           usage and cost tracking
platform-agents/     ops, provisioning, cost, support agents
tools/               MCP tool servers
blueprints/          vertical blueprints (store, clinic, ...)
docs/                specs, decisions, roadmap
```

## Status
Specs written. Code not started. See `docs/roadmap.md`.
