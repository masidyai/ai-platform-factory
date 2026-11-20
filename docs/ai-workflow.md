# Working with any AI coding tool

The repo is tool-agnostic. `AGENTS.md` is the single source of rules. Tool-specific files only point to it.

| Tool | Entry file in this repo |
|---|---|
| Claude Code | `CLAUDE.md` (imports AGENTS.md) |
| Codex, many agents | `AGENTS.md` |
| Cursor | `.cursor/rules/project.mdc` |
| GitHub Copilot | `.github/copilot-instructions.md` |
| Gemini CLI | `GEMINI.md` |
| Any chat model (no repo access) | paste `AGENTS.md` + the one spec you are working on |

Check each tool's current docs: file names and import syntax change over time.

## Loop for every task
1. Pick one task from `docs/roadmap.md` or the spec's task list.
2. Give the tool: AGENTS.md, the spec section, the task card.
3. Ask for **tests first** (including isolation and approval-bypass tests), then the implementation.
4. Run typecheck, tests, license check locally.
5. **Human review** the diff. Mandatory for auth, permissions, approvals, secrets, payments, isolation, provisioning.
6. Merge. CI deploys to staging. Promote to prod manually.

## Master prompt template
```
You are working in the AI Platform Factory repo.
Read AGENTS.md fully. Then read docs/specs/<SPEC> section <N>.
Task: <paste task card>.
Rules: write failing tests first; do not touch files outside the listed paths;
if anything in the spec is unclear or conflicts with AGENTS.md, stop and ask;
never add a dependency without checking its license (AGENTS.md section 12);
never put secrets in code or logs.
Output: the list of files changed, tests added, and anything you were unsure about.
```

## Review checklist (human)
- Does every query filter by tenant_id derived from the session?
- Can any path execute a sensitive action without a valid approval?
- Is any secret or full payment data logged or sent to a model?
- Is text from customers/documents treated as data, not instructions?
- New dependency: license allowed and recorded?
- Tests cover the failure cases, not only the happy path?

## Do not
- Let a tool deploy straight to production.
- Let a tool edit migrations that already ran. Add a new migration instead.
- Accept large "rewrite everything" diffs. Keep tasks small.
