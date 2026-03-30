---
name: next-harness-debug-route
description: Use when the dominant problem is a route handler, API contract, HTTP response, headers, auth flow, or request lifecycle issue and you need a curl-first inspection workflow.
---

# next-harness-debug-route

## Overview

`next-harness-debug-route` handles HTTP-facing issues. It uses request and response evidence before any code changes.

## When to Use

Use it when:

- an API route is failing
- headers or status codes are wrong
- request or response bodies do not match expectations
- auth or route handler behavior must be inspected directly

## What This Skill Owns

- `curl`-first route inspection
- request and response evidence collection
- contract comparison before fixes

## What This Skill Does Not Own

- browser-led UI debugging as the primary path
- framework diagnostics as the primary path

## Required Tool Order

- `curl` first
- use broader tools only if the HTTP evidence requires escalation

## Workflow

1. Reproduce the route or API issue with `curl`.
2. Capture request and response details.
3. Compare actual behavior against expected behavior.
4. Make the smallest useful change.
5. Re-run the same request path.

## Script Entry Points

- `scripts/next-harness/detect-project.sh`

## Verification

- confirm the failing route or API contract is reproduced directly
- confirm the same request path passes after the fix

## Common Mistakes

- debugging through UI first when the HTTP surface is the real problem
- changing code without recording the original response
