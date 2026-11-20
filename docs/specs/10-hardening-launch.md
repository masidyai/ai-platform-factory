# Spec 10: Hardening and Launch (Phase 10)

## 1. Security
- Independent review of Kernel, approvals, executor, vault, provisioner, channels.
- Penetration test focusing on: cross-tenant access, approval bypass, SSRF via tools, webhook spoofing, session theft, prompt injection chains.
- Dependency audit, secret scanning history, SBOM generation.
- Rate limiting, WAF rules, Turnstile on signup/login, bot protection where needed.
- Security headers, CSP for dashboard and chat widget.

## 2. Reliability
- Backups and restore drills for control plane and tenant data; documented RPO/RTO targets.
- Load test: N concurrent tenants and conversations; find DO and D1 hotspots.
- Status page and incident process (`docs/runbooks/`).
- Graceful degradation when a model provider is down (fallback, reduced mode, clear messages).

## 3. Privacy and legal (get professional advice for each target country)
- Terms of service, privacy policy, data processing agreement for tenants.
- Data subject requests: export and delete flows per tenant and per customer.
- Data residency and cross-border transfer considerations.
- Payment compliance: because owners use their own gateway accounts, confirm what that implies for us and for them.
- AI disclosure to end customers where required or advisable.
- Check applicable local data-protection law for the countries you will serve.

## 4. Product readiness
- Onboarding flow tested with non-technical owners.
- Pricing page: subscription + AI usage cap, plain language.
- Support process and SLAs; documentation for owners.
- Analytics on activation: time from signup to first working project.

## 5. Closed beta (5-10 tenants)
- Hand-picked owners in the first vertical. Weekly check-ins.
- Track: incidents, approval friction, AI cost per tenant, owner satisfaction, wrong or unsafe agent actions (target: zero unsafe actions executed).
- Exit criteria: two weeks without data or money incident; margins positive at planned pricing; top 5 feedback items resolved.

## 6. Launch checklist
- [ ] Pen-test findings fixed or accepted with sign-off
- [ ] Restore drill passed
- [ ] Budgets and alerts live
- [ ] Legal documents reviewed
- [ ] Runbooks for top 10 incidents
- [ ] Owner-facing docs and support channel
- [ ] Rollback plan for each component
