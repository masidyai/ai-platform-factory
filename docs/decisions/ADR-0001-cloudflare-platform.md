# ADR-0001: Build on Cloudflare
Status: accepted
Decision: Use Cloudflare Workers, D1, R2, Durable Objects, Workflows, Queues, AI Gateway, Vectorize, Workers for Platforms.
Why: all layers on one network, isolation per tenant via Workers for Platforms, low ops overhead for a small team.
Trade-offs: vendor dependency. Mitigation: wrap each service behind our own interface (Model Gateway, storage, queues) so it can be swapped.
Action: verify product availability, limits and pricing at the start of every phase.
