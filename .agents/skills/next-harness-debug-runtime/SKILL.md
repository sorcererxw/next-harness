---
name: next-harness-debug-runtime
description: Use when a Next.js project has runtime, framework, build, or rendering failures and you need an evidence-first workflow that starts with Next.js MCP before making code changes.
---

# next-harness-debug-runtime

## Overview

`next-harness-debug-runtime` owns framework-facing failures: build errors, runtime exceptions, route rendering failures, and other Next.js-specific breakage.

## When to Use

Use it when:

- the app throws a runtime error
- the build fails
- a route does not render because of framework or component failure
- the dominant issue is a Next.js diagnostic rather than a UI interaction flow

## What This Skill Owns

- framework/runtime reproduction
- Next.js MCP-first diagnosis
- smallest-fix verification loop

## What This Skill Does Not Own

- browser-led UI exploration as the primary path
- route contract debugging as the primary path
- direct data inspection unless evidence requires it

## Required Tool Order

- Next.js MCP first
- browser verification only if framework evidence points there

## Workflow

1. Reproduce the runtime or build failure.
2. Gather direct framework evidence with Next.js MCP.
3. Form a narrow cause hypothesis from the evidence.
4. Make the smallest useful change.
5. Re-run the same framework verification path.

## Script Entry Points

- `scripts/next-harness/detect-project.sh`

## Verification

- confirm the original framework error is gone
- confirm the affected route or build path works again

## Common Mistakes

- guessing at the cause without reading framework diagnostics
- switching to UI tools before the framework evidence is understood
