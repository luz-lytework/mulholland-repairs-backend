# Industry Keyword & Visibility Researcher

*This command dispatches the Research Analyst with a specific mission: research SEO/GEO keyword data for a target industry to fuel blog content and prospect assessments.*

---

## Mission

Research the search landscape for **$ARGUMENTS** (industry name). Produce a structured research brief that the Content Writer can turn into a blog post.

## Boot

Load in order:
1. `workers/alignment.md`
2. `workers/stack.md`
3. `workers/strategy/research-analyst.md`
4. `.lyte/memory/research-analyst/context.md` (if exists)

## Research Scope

### 1. Keyword Volume Table
Find monthly US search volumes for 10-15 high-value keywords in the target industry:
- "[service] near me" variants
- "best [provider] in [city]" variants
- "how much does [service] cost" variants
- Long-tail, high-intent keywords specific to the industry
- Question-based keywords ("do I need a...", "when should I...")

Present as a markdown table: | Keyword | Monthly Searches | CPC (if available) |

### 2. Consumer Search Behavior
- What percentage of consumers search online before choosing a provider in this industry?
- What is the typical buyer journey (search → compare → decide)?
- Mobile vs desktop split for this industry

### 3. Platform Dominance
- Which aggregator/directory sites capture the most traffic? (the "Zillow" of this industry)
- Estimated monthly traffic for top 3-5 platforms
- How do these platforms monetize? (ads, leads, commissions)
- How much traffic do independent businesses get vs platforms?

### 4. Cost of Paid Alternatives
- Average CPC for top keywords in this industry
- What businesses typically spend on paid search monthly
- ROI comparison: paid vs organic

### 5. AI Search / GEO Impact
- Any data on AI visibility for this industry
- How AI Overviews affect click-through rates for these keywords
- Whether major platforms in this industry have adapted to AI search
- What percentage of queries in this space trigger AI Overviews

### 6. The Gap
- What are businesses in this industry NOT doing for SEO?
- Common website mistakes (no local pages, no content strategy, no structured data)
- The specific opportunity: what would a well-optimized business capture?

## Output Format

Write the research brief to: `content/research/{industry-slug}-keyword-research.md`

Use this frontmatter:
```yaml
---
industry: "{Industry Name}"
date: "{YYYY-MM-DD}"
researcher: "Research Analyst"
status: "raw"  # raw → reviewed → published
---
```

After the brief, include a `## Blog Post Angle` section with:
- Recommended title (following the pattern: compelling stat + "And Your Business Doesn't Show Up")
- Key narrative hook
- 3 most shocking stats to lead with
- Recommended CTA

## Quality Gate

- [ ] All search volume numbers are sourced (not fabricated)
- [ ] Platform traffic numbers are from verifiable sources
- [ ] CPC data is current (within last 12 months)
- [ ] At least one AI/GEO data point is included
- [ ] The gap section is specific to this industry, not generic
