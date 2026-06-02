You are generating a branded AI Visibility Audit scorecard page for the Lyteworks website.

This command runs AFTER `/assess` has already been executed in the same conversation.

## Input: The `audit-data` Block

The `/assess` command outputs a structured `audit-data` code block at the end of its response. This is your input. Find it in the conversation and parse it.

If no `audit-data` block exists in the conversation, tell the user to run `/assess [url]` first. Do NOT attempt to generate an audit from free-form text — the structured block is required.

The block contains:
- `company`, `slug`, `url`, `date`
- `grades`: `seo`, `geo`, `content`, `technical`
- `executive_summary`
- `callout`: `title`, `body`
- `checks[]`: `section`, `status`, `label`, `detail`, `status_text`, `link` (optional), `link_label` (optional)
- `fixes[]`: `label`, `detail`
- `how_it_works`
- `cta`: `heading`, `body`

## What You Produce

A dynamic audit page powered by Notion. The page at `lyte.works/audit/{slug}` pulls data from the Notion Audits database at request time. You write the data to Notion — the page renders it automatically.

## Page Template

The dynamic page component is already deployed at `src/app/audit/[slug]/page.tsx`. You do NOT need to create or modify page files. You only write data to Notion.

Read the template to understand the data shape it expects:

```
src/app/audit/[slug]/page.tsx
```

## Section Configuration

Each section groups checks by the `section` field and renders a header with icon, title, and grade badge:

| Section | Icon | Icon BG | Title | Grade Source |
|---------|------|---------|-------|--------------|
| SEO | 🔍 | `bg-cyan/10` | Search Engine Optimization | `grades.seo` |
| GEO | 🤖 | `bg-purple/10` | Generative Engine Optimization | `grades.geo` |
| Content | ✍️ | `bg-[rgba(255,204,85,0.15)]` | Content & Messaging | `grades.content` |
| Technical | ⚙️ | `bg-[rgba(68,221,170,0.1)]` | Technical & Security | `grades.technical` |

Grade to badge variant mapping:
- A+, A, A-, B+, B, B- → `"pass"`
- C+, C, C- → `"warn"`
- D, F → `"fail"`

## Page Structure (rendered by the dynamic component)

1. **Header** — Lyteworks logo, date, "AI Visibility Audit" label, company name, URL link
2. **Summary scores** — 4-column grid with grades (SEO, GEO, Content, Technical)
3. **Executive summary** — bordered card with the summary text
4. **SEO section** — all checks where `section === "SEO"`
5. **GEO section** — all checks where `section === "GEO"`
6. **Callout** — cyan-bordered card with callout title + body
7. **Content section** — all checks where `section === "Content"`
8. **Technical section** — all checks where `section === "Technical"`
9. **Fixes section** — numbered 1-5 with cyan accent
10. **How It Works** — purple-bordered card with integration pitch
11. **CTA** — heading, body, "Get in Touch" mailto button (subject = company name)
12. **Footer** — copyright, "AI Visibility Audit", "Confidential"

## Evidence Links

Each check can include an optional `link` and `linkLabel` that render as a clickable proof link next to the finding detail. These let the prospect (or you during a presentation) verify every claim with one click.

When converting `audit-data` to the Checks JSON, map `link` → `link` and `link_label` → `linkLabel` (camelCase for the JSON).

## Steps

1. **Parse the `audit-data` block** from the conversation
2. **Validate** — confirm all required fields are present, all checks have valid `status` and `section` values
3. **Write to Notion** — create a page in the Audits database (ID: `563ee1a6eb2741c58725d2a7de764ac0`) with:
   - Company (title), Slug, URL, Date, Status = `ready`
   - SEO, GEO, Content, Technical grades
   - Executive Summary, Callout Title, Callout Body
   - Checks as JSON string (array of `{section, status, label, detail, statusText, link?, linkLabel?}`)
   - Fixes as JSON string (array of `{n, label, detail}`)
   - How It Works, CTA Heading, CTA Body
   - Use the Notion MCP `notion-create-pages` tool with `data_source_id: 563ee1a6eb2741c58725d2a7de764ac0`
4. **Save the `audit-data` block** to `assessments/{slug}.yaml` for local reference

No git commit or push needed — the page is dynamic and pulls from Notion. It will be live at `lyte.works/audit/{slug}` within 60 seconds of the Notion write.

## Validation Rules

Before writing to Notion, verify:
- [ ] The `audit-data` block exists and is parseable
- [ ] All 4 grades are present and are valid values (A+ through F)
- [ ] Every check has `section` ∈ {SEO, GEO, Content, Technical}
- [ ] Every check has `status` ∈ {pass, warn, fail}
- [ ] There are exactly 5 fixes
- [ ] `executive_summary` is not empty
- [ ] `callout.title` and `callout.body` are not empty
- [ ] `how_it_works` is not empty
- [ ] `slug` contains only lowercase letters, numbers, and hyphens
- [ ] Evidence links use valid URLs (not relative paths)

If any validation fails, report the specific error and ask the user to fix the `audit-data` block or re-run `/assess`.

## Output

When complete, report:
- The URL where the page is live: `lyte.works/audit/{slug}`
- The Notion page link for editing/status changes
- Confirm the page is pulling from Notion (no deploy needed)

ARGUMENTS: No arguments needed. The `audit-data` block from a prior `/assess` run provides all input. If a URL is passed and no assessment exists, tell the user to run `/assess {url}` first.
