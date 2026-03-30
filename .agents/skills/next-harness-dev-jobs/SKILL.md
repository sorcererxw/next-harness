---
name: next-harness-dev-jobs
description: Use when a temporary controlled debug endpoint or task route is needed under /dev/jobs to safely trigger otherwise awkward, unsafe, or external-facing verification steps.
---

# next-harness-dev-jobs

## Overview

`next-harness-dev-jobs` manages temporary controlled endpoints under `/dev/jobs/*`. These endpoints exist to make verification or controlled actions easier without turning them into permanent product surfaces.

## When to Use

Use it when:

- a temporary endpoint is needed for safe verification
- a workflow is awkward to trigger through the normal UI
- an external or risky action needs a narrow, controlled path

## What This Skill Owns

- creating temporary `/dev/jobs/*` endpoints
- making them easy to invoke with `curl`
- keeping their intent explicit and temporary
- generating router-aware starter templates for app-router or pages-router repositories
- documenting the recommended real endpoint mapping for each temporary job

## What This Skill Does Not Own

- permanent production API design
- unrelated route debugging

## Required Tool Order

- define the narrowest possible temporary action
- prefer invocation through `curl`
- keep the cleanup story explicit

## Workflow

1. Define the exact action that needs a controlled endpoint.
2. Create the smallest temporary `/dev/jobs/*` route or endpoint.
3. Document how it should be called.
4. Verify it through the intended request path.
5. Remove or retire it when the need is gone.

## Script Entry Points

- `scripts/next-harness/ensure-dev-jobs.sh`

## Verification

- confirm the endpoint is callable in the intended way
- confirm its scope is narrow and temporary

## Common Mistakes

- turning a temporary debug endpoint into an accidental long-lived API
- creating a job endpoint without an explicit invocation path
