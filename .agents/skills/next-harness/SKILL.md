---
name: next-harness
description: Use when working in a Next.js or full-stack repository and you need a single entry point to classify the task, inspect project state, and choose the correct specialized next-harness skill.
---

# next-harness

## Overview

`next-harness` is the routing skill for this skill family. It inspects the repository, classifies the task, and hands work to the specialized skill that owns the next action.

## When to Use

Use this first for most work in a Next.js or full-stack repository unless the task is obviously only project scaffolding.

Use it when:

- you need to detect project shape before acting
- you are not sure which specialized skill should own the task
- the repository has already been prepared by `next-harness-optimize`

Do not use it when:

- the task is explicitly a fresh scaffold and `next-harness-init` is the right first step

## What This Skill Owns

- detect repository shape
- classify the user's request
- choose the specialized next-harness skill
- recommend the primary tool and verification path for that routed task
- enforce an evidence-first verification loop

## What This Skill Does Not Own

- full project scaffolding
- full repository optimization
- the detailed SOP for runtime, UI, route, data, performance-audit, dev-pages, or dev-jobs work

## Detection Rules

Inspect the repository for:

- `package.json`
- `next.config.*`
- `app/` or `pages/`
- `src/`
- Tailwind or shadcn configuration
- database configuration and access layers
- monorepo boundaries
- existing `AGENTS.md`

## Required Tool Order

- runtime and framework failures: Next.js MCP first
- UI behavior or rendering issues: Playwright first
- page-performance audits: Lighthouse first
- route and API issues: `curl` first
- data and record issues: direct database access first

## Workflow

1. Detect repository state.
2. Classify the task into one of these buckets:
   - project scaffolding
   - repository optimization
   - runtime debugging
   - UI debugging
   - performance auditing
   - route or API debugging
   - data debugging
   - temporary dev page creation
   - temporary dev job creation
3. Invoke the specialized skill that owns the bucket.
4. Require the specialized skill to reproduce, gather evidence, make the smallest useful change, and re-run the same verification path.

## Routing Table

- new project or app creation: `next-harness-init`
- existing repository without harness bootstrap: `next-harness-optimize`
- Next.js runtime or build problems: `next-harness-debug-runtime`
- visible UI or interaction problems: `next-harness-debug-ui`
- Lighthouse, Core Web Vitals, or page-performance evaluation: `next-harness-audit-performance`
- route handlers, HTTP contracts, API behavior: `next-harness-debug-route`
- database state, migrations, records, query results: `next-harness-debug-data`
- temporary human-review pages: `next-harness-dev-pages`
- temporary controlled debug endpoints: `next-harness-dev-jobs`

## Script Entry Points

- `scripts/next-harness/detect-project.sh`
- `scripts/next-harness/route-task.sh`

`route-task.sh` should be suitable for both human-readable terminal output and machine-readable JSON output.

## Verification

- confirm the chosen specialized skill matches the dominant problem
- confirm the same verification path is used before and after changes

## Common Mistakes

- jumping into code changes before classifying the problem
- using browser reasoning when a tool-first workflow would provide evidence
- letting `next-harness` absorb specialized SOPs instead of routing them out
