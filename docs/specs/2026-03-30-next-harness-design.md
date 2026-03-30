# Next Harness Design

**Date:** 2026-03-30

## Goal

Build an installable English-language skill bundle for Next.js and full-stack projects that gives agents a stable harness for project initialization, debugging, verification, and repository preparation.

## Product Shape

The repository publishes a family of skills centered around a single runtime entry point:

- `next-harness` is the routing skill.
- `next-harness-init` scaffolds a new project and must finish by invoking `next-harness-optimize`.
- `next-harness-optimize` prepares an existing repository for future agent work by writing a `Next Harness` bootstrap section into the target project's `AGENTS.md`.
- Specialized debug and dev skills hold the domain-specific SOPs.

## First-Release Skill Set

- `next-harness`
- `next-harness-init`
- `next-harness-optimize`
- `next-harness-debug-runtime`
- `next-harness-debug-ui`
- `next-harness-debug-route`
- `next-harness-debug-data`
- `next-harness-dev-pages`
- `next-harness-dev-jobs`

## Core Workflow

### New Project

1. Invoke `next-harness-init`.
2. Scaffold with official CLIs rather than handwritten boilerplate.
3. Verify the app boots.
4. Invoke `next-harness-optimize`.
5. Verify harness artifacts.

### Existing Project

1. Invoke `next-harness-optimize`.
2. Add the repository bootstrap rules and dev workspaces.
3. Future work enters through `next-harness`.

### Day-to-Day Work

1. Invoke `next-harness`.
2. Detect project shape and classify the task.
3. Route to the correct specialized skill.
4. Follow the verification loop inside that skill.

## AGENTS.md Strategy

`next-harness-optimize` does not dump every SOP into `AGENTS.md`.

Instead, it creates or updates a narrow `## Next Harness` section that states:

- agents should prefer `next-harness` as the repository entry point
- default debugging priority order
- `/dev/pages/*` is reserved for temporary human-reviewed UI validation pages
- `/dev/jobs/*` is reserved for temporary debug routes or controlled task endpoints

Repository-specific facts may be appended beneath that section, but specialized procedures stay in skills.

## Debugging Priorities

- Runtime and framework errors: Next.js MCP first
- UI interaction and behavior: Playwright first
- Route and API debugging: `curl` first
- Database state and query validation: direct database access first

## Repository Shape

The first release uses `.agents/skills/*` as the primary content layout and keeps reusable shell helpers in `scripts/next-harness/*`.

Expected top-level structure:

```text
.agents/
  skills/
    next-harness/
    next-harness-init/
    next-harness-optimize/
    next-harness-debug-runtime/
    next-harness-debug-ui/
    next-harness-debug-route/
    next-harness-debug-data/
    next-harness-dev-pages/
    next-harness-dev-jobs/
scripts/
  next-harness/
README.md
```

## Scope Boundaries

### `next-harness`

Owns:

- repository discovery
- task classification
- skill routing
- common verification expectations

Does not own:

- full scaffolding steps
- specialized debug SOPs
- target-project repository mutation

### `next-harness-init`

Owns:

- official CLI-based project scaffolding
- boot verification
- mandatory handoff to `next-harness-optimize`

Does not own:

- long-term repository harness policy
- unrelated debugging workflows

### `next-harness-optimize`

Owns:

- creating or updating the `Next Harness` `AGENTS.md` section
- establishing `/dev/pages/*` and `/dev/jobs/*`
- creating stable helper entry points
- making the repository ready for future agent work

Does not own:

- framework scaffolding
- solving every subsequent bug itself

### Specialized Debug Skills

Own one domain each and enforce tool-first evidence collection before changes.

## `next-harness-debug-data` First-Release Scope

The data skill should identify and access common SQL stacks in Next.js projects:

- Postgres
- MySQL
- SQLite

Typical access layers:

- Prisma
- Drizzle
- Kysely
- raw `pg`
- `mysql2`
- `better-sqlite3`
- common hosted clients such as Supabase- or libsql-based projects

The default posture is read-only inspection first, using project-native scripts or CLIs when possible.

## Script Strategy

The skill text should describe decision-making and guardrails. Repetitive command sequences should move into shell helpers.

First-release helper placeholders:

- `scripts/next-harness/detect-project.sh`
- `scripts/next-harness/init-project.sh`
- `scripts/next-harness/route-task.sh`
- `scripts/next-harness/optimize-project.sh`
- `scripts/next-harness/ensure-dev-pages.sh`
- `scripts/next-harness/ensure-dev-jobs.sh`
- `scripts/next-harness/detect-db.sh`

## Success Criteria

The repository is ready for first release when it contains:

- a clear README
- the nine first-release skills
- helper script placeholders
- spec and implementation plan documents
- a coherent description of how `next-harness-init`, `next-harness-optimize`, and `next-harness` work together
