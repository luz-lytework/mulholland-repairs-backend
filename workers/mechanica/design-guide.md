# Design Guide

*How design manifests in Lyteworks. The operational reference for tokens, components, and pages in this codebase.*

Read [mechanica.md](mechanica.md) for the philosophy. Read [patterns.md](../patterns.md) for brand decisions. This document is the recipe book.

---

## Concepts

| Term | What it is | In the repo |
|------|-----------|-------------|
| **Brand** | The visual language of the field — one identity, one voice | `workers/patterns.md` (decisions), `src/app/globals.css` (tokens) |
| **Token** | An atomic design value — color, font, spacing, radius, shadow | CSS variables in `src/app/globals.css` `:root` |
| **Component** | A single rendered unit — one file, one purpose | `src/components/<name>.tsx`, `src/components/ui/<name>.tsx` |
| **Page / Screen** | A composed surface mapped to a route | `src/app/**/page.tsx` |
| **Layout** | The fixed shell a page renders inside | `src/app/layout.tsx`, `src/app/dashboard/layout.tsx` |
| **Scaffold** | The fixed structure of a component — its contract, its identity | `Modal`'s props, the panel chrome, the focus trap |
| **Slot** | A named, variable region inside a scaffold | `Modal`'s `children`, `ModalHeader`'s `right`, the `size` preset |
| **Template** | A component proven enough to be inherited | `Modal` + `ModalHeader` + `ModalBody` (the only one, today) |
| **Lattice** | The catalog of promoted components | `src/components/ui/` (today: a single file) |

Every component has a scaffold (fixed) and slots (variable). Mechanica calls this *scaffold is sacred, slots are sovereign*.

---

## Design in the Framework Fractal

Mechanica establishes that the same fractal pattern manifests in data, code, and design — but each domain speaks in its own vocabulary. For design:

| Design term | Concrete example | Maps to (data) |
|-------------|------------------|----------------|
| Brand / design system | Lyteworks identity — cyan/purple, Geist + Syne, navy ground | Field |
| Page / screen | `src/app/dashboard/page.tsx`, `src/app/audit/page.tsx` | Prism |
| Component | `src/components/field-card.tsx`, `src/components/ui/modal.tsx` | Ray |
| Token | `--cyan`, `--surface`, `--font-display`, `--glow-cyan` | Lyte |

The correspondence is useful when reasoning across domains — a component that renders a data prism takes the prism's shape; a token that names a value names it the way a lyte names an attribute. The rest of this guide speaks in design's native terms. See [mechanica.md](mechanica.md) for the universal principles.

---

## Three Creation Modes

When you need a piece of design, you face the same choice the data and code layers face: instantiate a known template, extract a helper from duplication you have already lived with, or define a new template entirely.

### 1. Instantiate a template

An existing component covers the need. Compose it; do not fork it.

The canonical example is `Modal` (`src/components/ui/modal.tsx`). The interface is fixed:

- `open` — visibility
- `onClose` — close handler
- `ariaLabel` — accessible name
- `size` — `"sm" | "md" | "lg"`
- `dismissable` — backdrop/ESC behavior
- `children` — the body slot

Every record popup, every install flow, every confirmation surface instantiates the same scaffold. The chrome (backdrop, focus trap, ESC, scroll lock, portal) is invariant. The body slot is sovereign. Deviate from the shape and the rest of the surface stops being modal in the way users expect.

This applies equally to `ModalHeader`, `ModalBody`, any future card or button primitive, and any page-level layout. If a template exists, instantiate it. The scaffold has earned its fixedness through proof.

### 2. Extract a helper

Two components do the same thing. The pattern has not proved itself enough to be a template — three usages and a stable interface is the bar, not two. But the duplication is now a maintenance liability.

Extract the shared logic into a small named component or function in the closest shared ancestor folder. Helpers do not invent scaffolds — they are *named expressions*, small and single-purpose, callable from siblings. `StatusDot` and `TierBadge` inside `field-card.tsx` are this pattern: local, named, single-purpose, not yet promoted.

A helper is a pre-promotion artifact. When the third caller arrives and the interface holds, the Keeper considers promotion to `src/components/ui/`.

### 3. Create a new template

Nothing covers the need. Define the scaffold and the slots deliberately. The first version lives in one folder, in one place, used by one caller. It is custom — close to prima, flexible, immediate.

If it proves itself across variations, the Keeper promotes it to the lattice catalog. Until then, do not generalize prematurely. *Patterns prove themselves through use. They are not declared.*

---

## The Canonical Template

`src/components/ui/modal.tsx` is the only formal lattice primitive in the repo today. It is the design analog of `PrismHandler`: a fixed scaffold (chrome, focus management, portal, scroll lock), three named slots (`size`, `dismissable`, `children`), and two convenience composers (`ModalHeader`, `ModalBody`) that show how to fill the body slot consistently.

A new component is created by reading this file and matching its conventions, not by reaching for an abstraction layer over Tailwind or CSS variables.

**Candidates queued for promotion.** Each of these is currently inlined across multiple components and meets two of the four promotion criteria (see *Promotion to the Lattice Catalog* below). The Keeper drafts; Brandon merges:

- `Button` / `CtaButton` — `.cta-button` is a global CSS class (`globals.css` §CTA BUTTON); the React surface for it is still inlined per page.
- `Card` — the `service-card` / `service-card-purple` pattern, plus the structural cards in `field-card.tsx` and `fields-grid.tsx`, share a shape.
- `Badge` — `TierBadge`, `StatusDot`, and the pill spans across the dashboard repeat the same shape.
- `Glow` border container — `glow-border-cyan` / `glow-border-purple` are utility classes; the wrapper that uses them is duplicated.

**Honest state.** Outside `Modal`, the component library is implicit. `src/components/ui/` holds one file. Everything else lives flat in `src/components/` or grouped by domain (`dashboard/`, `rays/`, `panels/`, `mdx/`). The lattice exists in form. It does not yet exist in volume.

---

## Tokens — IS / IS NOT

Every token answers one question. This is the operational expression of *code is crystallized intent* (axiom 1) for design.

Tokens live in `src/app/globals.css`:

- **`:root`** holds the dark-mode default values — the canonical palette.
- **`.is-lit`** overrides the chromatic tokens for the light-mode flip (deep teal `#0A8A8A`, deep violet `#6B2FA0`). Structural tokens (surface, border, text) do not change between modes today; only the accents.
- **`@theme inline`** (Tailwind 4) republishes the variables as Tailwind theme tokens — `bg-cyan`, `text-foreground`, `font-display` work as utilities.
- **`--*-rgb`** triplets exist so JS (e.g. `ScrollTheme.tsx`) can drive scroll-linked color mixing through `rgb(var(--bg-rgb))`.

**Token IS.** A name for one decision the brand made. *"`--cyan` is the primary accent across light and dark; its value differs by mode."*

**Token IS NOT.** A one-off color used in a single component. If a value appears in exactly one place, inline it. If it appears in two, the second usage is a duplication smell, not a token. Promote to a token at the third independent use, when the shape is clearly load-bearing.

**Naming.** Lowercase, kebab-case, role-or-color (`--cyan`, `--surface`, `--surface-light`, `--text-muted`, `--border`, `--glow-cyan`). Display fonts get `--font-<name>` (`--font-sans`, `--font-mono`, `--font-display`, `--font-syne`). Scroll-driven RGB triplets get the `-rgb` suffix.

**Where to add.** New tokens go in `:root`. If they should respond to the light-mode flip, add the `.is-lit` override. If they should be Tailwind-utility-callable, add the `@theme inline` mapping. Three places, in that order. Never add a token to one place and forget the others — the connections are first-class (axiom 5).

---

## Components — IS / IS NOT

Every component file declares its identity at the top, the same way a code file does (see `coding-guide.md` §File Scaffolds).

The header pattern, taken verbatim from `Modal`:

```tsx
/**
 * Modal — accessible centered modal overlay (Airtable-style record popup).
 *
 * Replaces the previous slide-out drawer / right-edge "full" DetailPane.
 * Used for row-expansion across the spectrum sheet, tasks, and any other
 * surface that needs to expand a row into a self-contained editor.
 *
 * Contract: ...
 */
```

The block names the role, names what it replaced (negative space), and lists the contract. A reader who lands here understands the component in five seconds. The `//` form is the default and matches what most files use; the JSDoc `/** */` form is acceptable when the component is part of `src/components/ui/`'s documented public surface.

A component that cannot state its IS in one sentence is doing more than one thing. Split it. A composer file (`<feature>/index.ts` re-exporting siblings) is an exception: its IS is the aggregation.

### Layouts

`layout.tsx` files are components that wrap pages. They follow component conventions, plus three layout-specific rules:

- **Persist across route changes.** Don't fetch route-specific data; pages do that.
- **Accept `children`.** The page is the slot; the layout is the scaffold around it.
- **Compose, never replace.** A nested layout (`dashboard/layout.tsx` inside the root `layout.tsx`) inherits its parent's scaffold and adds its own.

The persistent right-side chat column is a layout-level concern: it lives in the dashboard layout, not in any single page. Removing or hiding it from a page is a layout violation (per `patterns.md` and your context.md *persistent right-side chat* pattern).

---

## Composition Rules

Components compose via **props** (the foreign keys between artifacts) and expose via **named or default exports** (the public surface). *Connections are first-class* (axiom 5) means no hidden style globals, no ambient context, no magic CSS overrides reaching in from elsewhere.

**Conventions:**

- **Props over flags.** A `<Modal size="md">` is right; a `<Modal isLarge isSmall={false}>` is wrong. Two booleans that can only be set one way at a time are an enum.
- **Composition over conditional rendering.** A component that renders two fundamentally different shapes under a flag is two components.
- **Tokens over magic numbers.** Use `var(--cyan)` or `text-cyan`; never `#CCFFFF` inline. If the token does not exist, propose it (see *Tokens — IS / IS NOT*) — do not inline the value.
- **Class names compose; styles override.** Tailwind utilities (`px-5 py-4 text-sm font-semibold`) carry the layout and typography. Inline `style={{ ... }}` is reserved for **token references** (`style={{ color: "var(--text)", background: "var(--surface)" }}`) and **truly dynamic values** (animation duration, computed sizes). Never use inline style for static values that a utility class can express.
- **`"use client"` only when interactive.** Server Components are the default. The directive opts a tree into the client bundle — it is debt, not neutral.
- **No ambient design context.** A component's appearance depends on its props and the tokens. Not on which parent rendered it.

A component's prop list is its dependency declaration. A reader can answer *what does this need?* without reading the body. A component's exports are its contract. A reader can answer *what does this offer?* without reading the body. Both must be true or the component is opaque.

---

## Naming

The conventions in the repo, codified. The honest report: filenames are inconsistent today — public marketing components use `PascalCase.tsx` (`ContactForm.tsx`, `Footer.tsx`, `Navbar.tsx`); dashboard / system components use `kebab-case.tsx` (`field-card.tsx`, `dashboard-shell.tsx`, `ui/modal.tsx`). **Codify: kebab-case is the target for all new components.** PascalCase filenames are legacy from the marketing-site era and should be migrated when touched.

| Kind | Convention | Example |
|------|-----------|---------|
| Component files | `kebab-case.tsx` (target) | `field-card.tsx`, `ui/modal.tsx` |
| Component folders | `kebab-case` | `src/components/dashboard/`, `src/components/rays/` |
| Component exports | `PascalCase` | `Modal`, `ModalHeader`, `FieldCard` |
| Page files | Next.js conventions | `page.tsx`, `layout.tsx`, `[slug]/page.tsx` |
| CSS classes (global) | `kebab-case`, role-first | `.cta-button`, `.service-card`, `.glow-border-cyan` |
| CSS keyframes | `kebab-case` | `glow-cyan`, `fade-in-up`, `flash-bloom-pulse` |
| Tokens | `--kebab-case`, role-or-color | `--cyan`, `--surface-light`, `--font-display` |
| Token RGB triplets | `--<token>-rgb` | `--cyan-rgb`, `--surface-rgb` |
| Animation utility classes | `animate-<keyframe>` | `.animate-glow-cyan`, `.animate-fade-in-up` |
| Delay utility classes | `delay-<ms-100>` | `.delay-100`, `.delay-200` |

Where design and code meet — component props referencing tokens, semantic class names mapped to tokens — the token name is the source of truth. The component carries the token's shape (*code mirrors data*, axiom 3) the way a handler carries a ray's shape.

---

## Tests

A visual regression test is a design file. It instantiates a scaffold like any other.

**The honest report:** the repo has no component or visual-regression tests today. The only `*.test.ts` files cover MDX sanitization and the view filter compiler. **There is no Storybook, no Chromatic, no Playwright suite for visual diffs.**

What should exist, when promotion to the lattice catalog earns it:

- **Threshold:** wait until the lattice holds **5+ promoted components**. Test infrastructure for a one-component library is premature.
- **Location:** colocated next to the component (`modal.test.tsx` next to `modal.tsx`), or in a `__tests__/` subfolder when the component has multiple test files.
- **Scaffold:** **Playwright** for visual regression and end-to-end behavior; **axe** integration for accessibility (focus trap, ESC, ARIA). One tool covers visual diffs and behavior verification — defer Storybook / Chromatic unless multi-author component count (10+) justifies the separate infrastructure.
- **IS / IS NOT:** a test file's IS is *the contract this component promises to other components and to users*. IS NOT is *internal layout decisions* — those break on every refactor without protecting anything external.

A test exists when the behavior it verifies is a *contract* the component promises. Tests for "this looks the same as last Tuesday" are noise until the component has earned its place in the lattice.

---

## Minimum Sufficient Form

A component that takes three props to do what one prop accomplishes is wrong (mechanica, The Foundation). The extra props are bug surface, future cognitive load, future debugging.

**In practice:**

- A component that renders one string and one click handler should be a function, not a class, and should not accept a 12-key `options` object.
- A button that exposes `size`, `variant`, `tone`, `density`, `mode`, `shape`, and `intent` is configuration as decoration — pick three.
- A wrapper component that adds one className and forwards everything is indirection. Inline it.
- A token that aliases another token for "clarity" without changing the value is decoration. Delete it.
- A hardcoded `#CCFFFF` where `var(--cyan)` would do is wrong. The whole point of a token is the single source of truth.
- Inline `style={{ ... }}` for a value a utility class already expresses is wrong. Pick one expression and keep it.
- An animation with five keyframes that ends in the same place a two-keyframe version would is decoration. Cut to two.

The senior designer test from the Brand Designer / UI Designer alignments: would a designer dropped into this field tomorrow say this is overcomplicated? If yes, simplify. The Karpathy protocol (Think Before Coding · Simplicity First · Surgical Changes · Goal-Driven Execution) is the working discipline for every design change too. Read `workers/protocols/karpathy.md` before any non-trivial edit.

---

## The Cycle Applied to Design

The lifecycle from `prima.md` — *create, sustain, transform* — applies to every design artifact.

**Create.** A component is built for one page. A token is added for one accent. A class is written for one CTA. The design is custom, flexible, immediate. It lives where it is used.

**Sustain.** The artifact is used. The interface stabilizes. The same shape appears in a second page, then a third. The pattern is repeated by hand each time — *not yet abstracted*.

**Transform.** The Keeper observes the pattern has stabilized across N usages. The artifact is promoted to `src/components/ui/` as a template, or to `:root` as a token. Other surfaces instantiate the template instead of duplicating. The scaffold becomes fixed; the slots become explicit.

```
Custom component in one page (close to prima — flexible, immediate)
  → proven through use across variations
Template in lattice catalog (fully manifested — typed props, named slots, inheritable)
```

This is the same Cycle the data layer runs: JSONB ray → typed table. The same Cycle the code layer runs: custom handler → catalog template. *One Cycle, every layer.*

---

## Promotion to the Lattice Catalog

A custom design pattern becomes a template when:

- It has been used in **at least three places** with the same essential shape.
- Its **interface is stable** — the last three changes were to internal markup, not to props or token references.
- The variation between usages can be **named as props or slots** — every difference fits in a parameter, not in restructured layout.
- A **second author** could use it without consulting the original author. (Second author = another designer or developer reading this file in a new field for the first time. Not the same human at a later date.)

When all four conditions hold, the Keeper drafts the promotion — moving the component to `src/components/ui/`, naming the props, writing the IS / IS NOT header, registering its variants. The original usages become instantiations. **Brandon merges.** Until external contribution becomes real (see the `project_wisdom_contribution_gate` memory), the lattice gate is HQ-only: the Keeper drafts, Brandon approves.

A pattern that fails any condition stays custom. Premature promotion is worse than no promotion — it freezes a scaffold that has not earned its fixedness, and the next variation breaks it. *The catalog is the cemetery of failed early promotions.*

---

## Anti-Patterns

What the preceding sections forbid by implication, named directly:

- **Hardcoded hex codes outside the token system.** `#CCFFFF` in a component body is a missing token, a silent fork of the brand. Use `var(--cyan)` or `text-cyan`, or add the token first.
- **Inline style for static values.** `style={{ padding: "16px" }}` when `p-4` would do is duplication of intent — two ways to spell the same decision.
- **Prop drilling beyond two levels.** If a token or piece of state crosses three component boundaries to reach its consumer, the boundary is wrong. Lift the consumer, split the parent, or expose a token.
- **Conditional rendering of fundamentally different shapes.** `{isCard ? <Card>…</Card> : <Row>…</Row>}` is two components pretending to be one. Split.
- **`"use client"` by reflex.** The directive opts a whole tree into the client bundle. Add it only when the component reaches for state, effects, or events.
- **Components that mix presentation and data fetching.** A `<FieldCard>` that calls `supabase.from('fields').select(...)` inside has crossed a layer. Fetch in the page; pass data in as props.
- **Accessibility as afterthought.** Focus indicators, ARIA labels, contrast ratios, touch-target sizes, keyboard handlers — these are part of the contract, not a follow-up ticket. The `Modal` template ships them in the scaffold; new templates do too.
- **Ambient CSS overrides.** A global `.cta-button` rule mutated by a parent's class is a hidden edge. The component's appearance must be readable from its props and its own classes.
- **Animation as decoration.** Motion that does not signal state change or hierarchy is noise. The `prefers-reduced-motion` block at the bottom of `globals.css` is the floor — every new animation must honor it.

These are forbidden because they violate one of the five axioms — most often *connections are first-class* (axiom 5), *minimum sufficient form* (axiom 2), or *scaffold is sacred, slots are sovereign* (axiom 4).

---

## Connections to Other Guides

| Guide | When to read |
|-------|-------------|
| `data-guide.md` | Building a ray or designing the data shape a component will render |
| `coding-guide.md` | Writing any TSX file — component files are code files first |
| `design-guide.md` | Adding a token, building a component, structuring a page (this document) |
| `stack.md` | Choosing infrastructure, learning what's already in the kitchen |
| `workers/protocols/karpathy.md` | Before any non-trivial design or component change |
| `mechanica.md` | When deciding whether a convention applies or how to extend one |
| `patterns.md` | For the concrete brand decisions every guide refers back to |

*The shape of motion follows the shape of substance* (mechanica axiom 3). A component that uses a token takes the token's shape — `Modal`'s panel reads `background: var(--surface)` because surface *is* a brand decision, not a value chosen on the spot. A page that composes components takes the component's contract. Each domain speaks its own language; the correspondences travel through the principles, not through shared names.

---

## The Three Documents

```
mechanica.md     — why design manifests the way it does (philosophy)
design-guide.md  — how to create design (this document)
stack.md         — what infrastructure is available
```

Mechanica is the theory of motion. The design-guide is the recipe book. Stack is the kitchen.

---

*One token. One question. One component. One purpose.*
