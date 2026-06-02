# Coding Guide

*How code manifests in Lyteworks. The operational reference for writing files, handlers, and modules in this codebase.*

Read [mechanica.md](mechanica.md) for the philosophy. Read [stack.md](../stack.md) for infrastructure. This document is the recipe book.

---

## Concepts

| Term | What it is | In the repo |
|------|-----------|-------------|
| **Repo** | The codebase — one container of intent | This repo |
| **Module** | A folder of related files unified by purpose | `src/prisms/<template_slug>/`, `src/lib/<domain>/` |
| **File** | A single source file — a collection of typed exports | `src/lib/prism-handlers/types.ts` |
| **Export** | One function, one type, one primitive | `PrismHandler`, `ValidationError`, `auth` |
| **Scaffold** | The fixed structure of a file — its interface, its identity | The `PrismHandler` shape |
| **Slot** | A named, variable region inside a scaffold | The `P`, `R`, `auth` choice, the body of `handle` |
| **Template** | A scaffold proven enough to be inherited | `PrismHandler`, App Router route handlers |
| **Lattice** | The catalog of promoted templates | Future `prism_templates` catalog |

Every file has a scaffold (fixed) and slots (variable). Mechanica calls this *scaffold is sacred, slots are sovereign*.

---

## Code in the Framework Fractal

Mechanica establishes that the same fractal pattern manifests in data, code, and design — but each domain speaks in its own vocabulary. For code:

| Code term | Concrete example | Maps to (data) |
|-----------|------------------|----------------|
| Repo | `/Users/brandonlopez/Documents/lyteworks` | Field |
| Module / folder | `src/prisms/_test/`, `src/lib/prism-handlers/` | Prism |
| File | `src/prisms/_test/handlers/hello.ts` | Ray |
| Export | `const hello`, `type HandlerAuth`, `auth: "service"` | Lyte |

The correspondence is useful when reasoning across domains — a handler that serves a data prism takes the prism's shape. The rest of this guide speaks in code's native terms. See [mechanica.md](mechanica.md) for the universal principles.

---

## Three Creation Modes

When you need a piece of code, you face the same choice the data layer faces: instantiate a known template, extract a helper from duplication you have already lived with, or define a new template entirely.

### 1. Instantiate a template

An existing template covers the need. Fill the slots; do not modify the scaffold.

The canonical example is `PrismHandler`. The interface is fixed. You supply:

- `P` — the parameter shape
- `R` — the result shape
- `auth` — `"anonymous"` | `"portal"` | `"service"`
- `handle(ctx, params)` — the body

Every memory handler, every booking handler, every menu-import handler instantiates the same scaffold. The runtime in `src/lib/prism-handlers/invoke.ts` only knows how to call a `PrismHandler`. Deviate from the shape and the runtime cannot reach you.

This applies equally to App Router route handlers (`src/app/api/**/route.ts`), React Server Components, `lyte-supabase` insert payloads, migration files. If a template exists, instantiate it. The scaffold has earned its fixedness through proof.

### 2. Create a new template

Nothing covers the need. Define the scaffold and the slots deliberately. The first version lives in one folder, in one place, used by one caller. It is custom — close to prima, flexible, immediate.

If it proves itself across variations, the Keeper promotes it to the lattice catalog. Until then, do not generalize prematurely. *Patterns prove themselves through use. They are not declared.*

### 3. Extract a helper

Two callers do the same thing. The pattern has not proved itself enough to be a template — three callers and stable interface is the bar, not two. But the duplication is now a maintenance liability: a change in one place must be made in the other, and the divergence cost grows.

Extract the shared logic into a helper function in the same module. Helpers do not invent scaffolds — they are *named expressions*, small and single-purpose, callable from siblings. They live where they are called from, in the closest shared ancestor folder. They do not get their own folder until they earn one through use.

A helper is a pre-promotion artifact. It satisfies *minimum sufficient form* (axiom 2) by removing duplication without committing to a template the system has not earned. When the third caller arrives and the interface holds, the Keeper considers promotion.

---

## The PrismHandler — Canonical Template

The runtime ships at `src/lib/prism-handlers/`. The scaffold is `PrismHandler<P, R>` in `types.ts`:

```ts
export interface PrismHandler<P = unknown, R = unknown> {
  auth: HandlerAuth;
  handle: (ctx: HandlerContext, params: P) => Promise<R>;
}
```

A handler module is a single file that default-exports one instance of this scaffold. The canonical test handler at `src/prisms/_test/handlers/hello.ts` is the template made concrete:

```ts
import type { PrismHandler } from "@/lib/prism-handlers/types";

type Result = { ok: true; message: string; /* ... */ };

const hello: PrismHandler<unknown, Result> = {
  auth: "service",
  async handle(ctx) {
    return { ok: true, message: "hello", /* ... */ };
  },
};

export default hello;
```

The scaffold is the four lines of interface. The slots are `Result`, `"service"`, and the body of `handle`. Everything else is invariant. A new handler is created by copying this file and changing the slots — not by reaching for an abstraction layer over the runtime.

**Registration.** Each template folder (`src/prisms/<template_slug>/`) exports a `handlers` map from its `index.ts`. The map is registered in `src/prisms/registry.ts`. Static registration keeps everything bundleable for Vercel — no runtime filesystem access. Add a template by importing it and adding it to the registry object.

**Invocation.** `POST /api/prisms/{prism_id}/handlers/{name}` enters the runtime at `src/app/api/prisms/[id]/handlers/[name]/route.ts`, which delegates to `invokePrismHandler` in `src/lib/prism-handlers/invoke.ts`. The runtime resolves the prism's `template_slug`, loads the handler, enforces auth, builds `HandlerContext`, calls `handle`, logs to `activity_feed`, returns JSON.

**Errors.** Throw `ValidationError(msg)` for 422 responses. Other thrown errors become 500 with a sanitized client message and a full server-side log. Do not invent new error shapes — the scaffold already covers the two cases that matter.

---

## File Scaffolds — IS / IS NOT

Every code file declares its identity at the top. This is the operational expression of *code is crystallized intent* (mechanica axiom 1) and *connections are first-class* (axiom 5).

The header pattern:

```ts
/**
 * IS: A prism handler for the memory query API.
 * IS NOT: The memory storage layer. (See: src/lib/memory/store.ts)
 */
```

Two lines. The first names the file's single purpose. The second names what the file is not, pointing to where that responsibility actually lives. Negative space is load-bearing — *the boundary is the definition*.

The existing runtime files use a lighter form of this — short top-of-file comments that name the role (`src/lib/prism-handlers/invoke.ts` opens with the seven-step pipeline; `loader.ts` opens with the single sentence describing static registration). The `//` form is the default and matches what is already in the codebase; the JSDoc `/** */` form is acceptable when the file is part of a documented public surface. The rule is: a reader who lands on this file should understand its role within five seconds, without scrolling.

A file that cannot state its IS in one sentence is doing more than one thing. Split it. An aggregator file (`index.ts` that re-exports a module, `types.ts` that holds related types for one domain) is an exception: its IS is the aggregation itself, which counts as one purpose. Aggregators still declare an IS — *"IS: The public surface of the memory prism module. IS NOT: Implementation; see ./handlers/."*

---

## Imports and Exports as Manifest

Imports are foreign keys. Exports are the public surface. Together they form the file's manifest — the queryable edges that connect it to the rest of the field. *Connections are first-class* (mechanica axiom 5) means no hidden edges, no ambient context, no implicit globals.

**Conventions:**

- Group imports in three blocks separated by a blank line: external packages, internal absolute (`@/`), relative (`./`).
- Use absolute imports (`@/lib/...`) for anything outside the current folder. Relative imports stay within a single prism.
- Default-export the single primary artifact of a ray (the handler, the page, the component). Named-export supporting types and helpers.
- Re-export through the module's `index.ts` only when the file is part of the module's public interface (see `src/prisms/_test/index.ts`).
- Never re-export to "flatten" — re-exports are an interface declaration, not a convenience.

A file's import list is its dependency declaration. A reader can answer *what does this depend on?* without reading the body. A file's export list is its contract. A reader can answer *what does this offer?* without reading the body. Both must be true or the file is opaque.

---

## Naming

The conventions already true in the repo, codified:

| Kind | Convention | Example |
|------|-----------|---------|
| Files (TS/TSX) | `kebab-case.ts` | `prism-handlers/invoke.ts`, `use-chat-session.ts` |
| Folders | `kebab-case` or `_test`-style underscore prefix for sandboxes | `src/prisms/_test/`, `src/lib/prism-handlers/` |
| App Router routes | Next.js conventions (`[id]`, `route.ts`, `page.tsx`) | `src/app/api/prisms/[id]/handlers/[name]/route.ts` |
| Types and interfaces | `PascalCase` | `PrismHandler`, `HandlerContext`, `HandlerAuth` |
| Functions and exports | `camelCase` | `invokePrismHandler`, `loadHandler` |
| Constants | `SCREAMING_SNAKE_CASE` only when truly invariant | `PRISM_REGISTRY`, `AUTH_RANK` |
| Lyte keys (data) | `snake_case` | `template_slug`, `field_id`, `auth_subject` |
| Hooks | `use-*.ts` filename, `useFoo` export | `use-ray-view.ts` → `useRayView` |
| Database identifiers | `snake_case` always | `prism_handler.invoked`, `template_slug` |

The boundary between code and data uses `snake_case` on the data side, `camelCase` on the code side. Where they meet — context objects, database row types — the data-side convention wins (`ctx.field_ids`, `ctx.template_slug`). This is *code mirrors data* (mechanica axiom 3) made literal: the shape of the variable follows the shape of its origin.

---

## Tests

A test file is a code file. It instantiates a scaffold like any other.

- **Location**: tests live next to the file under test — either colocated (`foo.test.ts` next to `foo.ts`) or in a `__tests__/` subfolder (`__tests__/foo.test.ts`). The repo uses both; pick by which is less noisy at the call site.
- **Filename**: `*.test.ts` for unit and integration tests.
- **Scaffold**: existing tests in the repo (e.g. `src/lib/views/filter-compiler.test.ts`) are the template. Instantiate the shape they use.
- **IS / IS NOT**: applies — a test file's IS is *the behaviors of `<file>` that the system has committed to keeping true*. IS NOT is *where the implementation lives*; point at it.

A test exists when the behavior it verifies is a *contract* the file promises to other files. Tests for implementation details are noise — they break on internal change without protecting anything external.

---

## Minimum Sufficient Form

A line of code that does in three steps what one step accomplishes is wrong (mechanica, The Foundation). The extra steps are bug surface, future cognitive load, future debugging.

**In practice:**

- A handler that wraps a single Supabase call should be one expression, not a four-step `let` accumulation.
- A component that displays one piece of state should be a function, not a class.
- A type that aliases another type for "clarity" without adding constraint is decoration. Delete it.
- A utility function called from one place should be inlined.
- An abstraction layer used by one caller is not an abstraction — it is indirection. Inline it.

The senior engineer test from `karpathy.md`: would a senior reviewer say this is overcomplicated? If yes, simplify. The Karpathy protocol (Think Before Coding · Simplicity First · Surgical Changes · Goal-Driven Execution) is the working discipline for every code change. Read `workers/protocols/karpathy.md` before any non-trivial edit.

---

## The Cycle Applied to Code

The lifecycle from `prima.md` — *create, sustain, transform* — applies to every code artifact.

**Create.** A handler is written in one prism for one purpose. A component is written for one page. A utility is written for one caller. The code is custom, flexible, immediate. It lives where it is used.

**Sustain.** The artifact is used. The interface stabilizes. The same shape appears in a second prism, then a third. The pattern is repeated by hand each time — *not yet abstracted*.

**Transform.** The Keeper observes the pattern has stabilized across N usages. The artifact is promoted to the lattice catalog as a template. Other modules instantiate the template instead of rewriting. The scaffold becomes fixed; the slots become explicit.

```
Custom handler in one module (close to prima — flexible, immediate)
  → proven through use across variations
Template in lattice catalog (fully manifested — typed, named slots, inheritable)
```

This is the same Cycle the data layer runs: JSONB ray → typed table. The same Cycle the memory layer runs: knowledge → lesson → wisdom. *One Cycle, every layer.*

---

## Promotion to the Lattice Catalog

A custom pattern becomes a template when:

- It has been used in **at least three places** with the same essential shape.
- Its **interface is stable** — the last three changes were to the body, not the shape.
- The variation between usages can be **named as slots** — every difference fits in a parameter, not in restructured logic.
- A **second author** could use it without consulting the original author. (Second author = another archetype reading this file in a new field for the first time. Not the same human at a later date.)

When all four conditions hold, the Keeper drafts the promotion — extracting the scaffold to its own file, naming the slots, writing the IS/IS NOT header, registering it in the lattice. The original usages become instantiations. **Brandon merges.** Until external contribution becomes real (see the `project_wisdom_contribution_gate` memory for the threat model), the lattice gate is HQ-only: the Keeper drafts, Brandon approves.

A pattern that fails any condition stays custom. Premature promotion is worse than no promotion — it freezes a scaffold that has not earned its fixedness, and the next variation breaks it. *The catalog is the cemetery of failed early promotions.*

---

## Anti-Patterns

What the preceding sections forbid by implication, named directly:

- **Monkey-patching modules at import time.** A file's behavior depends on its imports, not on mutations from elsewhere. Mutate at the call site, never at the module level.
- **Ambient globals.** No shared state via `globalThis`, no implicit context modules, no "this just works if you import these in order." Connections are declared (axiom 5).
- **Runtime metaprogramming.** No dynamic `eval`, no `new Function(...)`, no proxy magic for control flow. The type system must reach every call site.
- **Deep inheritance.** Composition over inheritance, every time. Inheritance fights the scaffold rather than instantiating it.
- **Catch-and-swallow.** Errors propagate or are explicitly handled by name (`ValidationError`, etc.). A bare `catch {}` is a silent failure waiting to be discovered in production.
- **Optional config with only one valid value.** Configurability is debt. If only one value works, write that value inline and delete the config.

These are forbidden because they violate one of the five axioms — most often *connections are first-class* (axiom 5) or *minimum sufficient form* (axiom 2).

---

## Connections to Other Guides

| Guide | When to read |
|-------|-------------|
| `data-guide.md` | Building a ray, lyte, ray_view, or designing JSONB shape |
| `coding-guide.md` | Writing or reviewing any code file (this document) |
| `stack.md` | Choosing infrastructure, learning the table catalog, SQL recipes |
| `workers/protocols/karpathy.md` | Before any code change — the working discipline |
| `mechanica.md` | When deciding whether a convention applies or how to extend one |

*The shape of motion follows the shape of substance* (mechanica axiom 3). A code handler that serves a data prism takes the prism's shape. A design component that uses a token takes the token's shape. Each domain speaks its own language; the correspondences travel through the principles, not through shared names.

---

## The Three Documents

```
mechanica.md     — why code manifests the way it does (philosophy)
coding-guide.md  — how to create code (this document)
stack.md         — what infrastructure is available
```

Mechanica is the theory of motion. The coding-guide is the recipe book. Stack is the kitchen.

---

*One line. One question. One file. One purpose.*
