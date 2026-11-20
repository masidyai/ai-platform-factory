# Spec: Theme Tokens and Section Schema

Location in repo: `/docs/specs/08-theme-and-sections.md`
Implements: shadcn/ui + Tailwind (MIT) design system. Open-source dependencies only (see CLAUDE.md §12).

## 1. Goals

- A tenant's storefront/site look is **pure data (JSON)**: tokens + ordered sections. No free-form HTML, CSS, or JS from AI or tenants.
- The Architect Agent edits this JSON; a validator accepts or rejects it deterministically.
- Arabic (RTL) and English (LTR) are first-class from day one.

## 2. Design tokens

```json
{
  "version": 1,
  "locale": "ar",
  "direction": "rtl",
  "colors": {
    "background": "#FFFFFF",
    "foreground": "#0F172A",
    "primary": "#0E7490",
    "primaryForeground": "#FFFFFF",
    "secondary": "#F1F5F9",
    "secondaryForeground": "#0F172A",
    "accent": "#F59E0B",
    "accentForeground": "#0F172A",
    "muted": "#F8FAFC",
    "mutedForeground": "#475569",
    "border": "#E2E8F0"
  },
  "typography": {
    "headingFont": "Cairo",
    "bodyFont": "Tajawal",
    "baseSize": 16,
    "scale": 1.25
  },
  "shape": { "radius": "md" },
  "density": "comfortable",
  "mode": "light"
}
```

### Token validation rules
- Colors: valid hex only. Required pairs (`primary`/`primaryForeground`, etc.) must meet **WCAG contrast ratio >= 4.5**.
- Fonts: only from the **allowlist** of open-licensed fonts (SIL OFL), e.g. Cairo, Tajawal, Noto Sans Arabic, Inter, IBM Plex Sans Arabic. Verify each license before adding to the list.
- `radius`: one of `none | sm | md | lg | full`.
- `density`: `compact | comfortable | spacious`.
- `mode`: `light | dark`. Dark palette must pass the same contrast rules.
- `direction` must match `locale` (`ar` -> `rtl`).

Tokens are compiled to CSS variables (shadcn convention) at build time.

## 3. Section definition (the registry entry, written by us)

Each section type is defined once in code. Tenants never define new types.

```ts
import { z } from "zod";

export const FieldType = z.enum([
  "text", "textarea", "richtext_limited", "image", "color_token",
  "select", "boolean", "number", "link", "catalog_ref", "collection_ref"
]);

export const SectionDefinition = z.object({
  type: z.string(),                 // e.g. "hero"
  version: z.number().int(),
  verticals: z.array(z.string()),   // e.g. ["store", "clinic"]
  settings: z.record(z.object({
    field: FieldType,
    label: z.object({ ar: z.string(), en: z.string() }),
    required: z.boolean().default(false),
    maxLength: z.number().optional(),
    options: z.array(z.string()).optional(),
    default: z.unknown().optional(),
  })),
  blocks: z.object({
    allowed: z.array(z.string()),   // block types allowed inside
    min: z.number().default(0),
    max: z.number().default(12),
  }).optional(),
  dataBindings: z.array(z.enum(["catalog", "availability", "reviews", "contact"])).default([]),
});
```

## 4. Section instance (what lives in a tenant's page)

```json
{
  "id": "sec_01H...",
  "type": "hero",
  "version": 1,
  "settings": {
    "headline": "ملابس بجودة تدوم",
    "subheadline": "شحن سريع لكل المحافظات",
    "image": { "assetId": "asset_123" },
    "ctaLabel": "تسوق الآن",
    "ctaLink": { "kind": "route", "to": "/products" },
    "align": "center"
  },
  "blocks": []
}
```

## 5. Page

```json
{
  "route": "/",
  "title": { "ar": "الرئيسية", "en": "Home" },
  "sections": ["sec_hero", "sec_featured", "sec_testimonials", "sec_footer"]
}
```
Order of the array is the render order. Pages are validated against vertical rules (e.g. a store home page must include a header and footer).

## 6. Hard validation rules (deterministic, no AI)

1. Section `type` must exist in the registry; unknown types rejected.
2. Settings keys and types must match the definition. Unknown keys rejected.
3. **No raw HTML, CSS, or script** in any text field. `richtext_limited` allows only bold, italic, links, line breaks, lists.
4. Images only via `assetId` from the tenant's own R2 store. No external URLs.
5. Links: `route` (internal), `https` URL (checked), `tel`, `mailto`, or `whatsapp`. No `javascript:` or `data:`.
6. **Prices, discounts, availability, and policies are never typed text.** They appear only through `catalog_ref` / data bindings that read tenant data, so the owner's real values are always shown. Changing them is a sensitive action (owner approval).
7. Max lengths per field; max sections per page (e.g. 25); max blocks per section.
8. Every user-visible string must have `ar` and `en` (or fall back to tenant default locale).
9. Page must pass an automated check: contrast, heading order, alt text on images, tap target size.
10. Publishing a theme or page change creates a **version** with a restore point. Owner can roll back at any time.

## 7. MVP section library (about 14)

Common: `header`, `footer`, `hero`, `rich_text`, `image_with_text`, `testimonials`, `faq`, `contact`, `cta_banner`
Store: `featured_products`, `product_grid`, `product_detail`, `cart_summary`
Clinic/booking (second vertical, later): `services_list`, `booking_widget`, `staff_cards`

Each one needs: definition, React component (shadcn/Tailwind), RTL check, Storybook or preview page, and tests.

## 8. Theme generation flow

1. Owner describes brand ("عيادة أسنان، هادئة، أزرق وأبيض").
2. Architect Agent proposes tokens + page composition as JSON.
3. Validator checks (section 6). Failures are returned to the agent to fix.
4. Preview rendered for the owner.
5. Owner approves, version published.

## 9. Open questions

- Which fonts exactly go on the allowlist (confirm each OFL license file).
- Do we allow tenants to upload a custom font? (default: no)
- Dark mode in MVP or later?

## 10. Acceptance criteria

- The same Blueprint renders correctly in Arabic RTL and English LTR.
- A malicious or malformed theme JSON (injected script, external image URL, unknown section) is rejected with a clear error.
- A store page shows prices that come only from the catalog, never from text typed in a section.
- Two different tenants can have different themes with zero shared mutable state.
