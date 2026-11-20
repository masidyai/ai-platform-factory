# Secrets register

Fill during Phase 0. Never put secret values here.

| Secret | Used by | Stored in | Env | Owner | Rotation |
|---|---|---|---|---|---|
| CLOUDFLARE_API_TOKEN (deploy) | CI | CI secret store | per env | you | 90 days |
| CLOUDFLARE_API_TOKEN (provisioner, scoped) | Provisioner Worker | Workers secret | per env | you | 90 days |
| MASTER_KEY (wraps tenant data keys) | Kernel vault | Workers secret / Secrets Store | per env | you | per policy, with re-wrap procedure |
| MODEL_PROVIDER_KEYS | Model Gateway | AI Gateway / Workers secret | per env | you | 90 days |
| SESSION_SIGNING_KEY | Auth | Workers secret | per env | you | 90 days |
| APPROVAL_LINK_SIGNING_KEY | Kernel | Workers secret | per env | you | 90 days |
| OUR_BILLING_PROVIDER_KEYS | Meter billing | Workers secret | prod | you | per provider |
| WHATSAPP_APP_SECRET (platform app) | Channels | Workers secret | per env | you | per provider |

Tenant-owned secrets (payment keys, WhatsApp tokens) live encrypted in each tenant's DB (spec 01 section 7), never here.
