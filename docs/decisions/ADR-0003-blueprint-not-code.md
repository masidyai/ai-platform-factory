# ADR-0003: Architect Agent edits Blueprints, not code
Status: accepted
Decision: AI changes tenant projects only by producing a structured Blueprint (JSON) that a deterministic validator checks and a pipeline applies. No AI-written free-form code runs in tenant environments.
Why: safety, reproducibility, reversible versions, ability to migrate data.
Note: a future optional "custom code" tool could be considered later under heavy sandboxing. Not in MVP.
