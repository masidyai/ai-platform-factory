# ADR-0005: Cloudflare VibeSDK is a reference, not the foundation
Status: accepted
Decision: Study VibeSDK for agent loop, sandbox and deploy patterns. Do not build the Kernel, Provisioner, Meter or approvals on it.
Why: VibeSDK generates and deploys free-form code (conflicts with ADR-0003) and does not provide owner approvals, tenant metering or billing as far as its public description shows. Re-check its repo before relying on this.
