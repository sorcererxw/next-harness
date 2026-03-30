---
name: next-harness-debug-ui
description: Use when a Next.js or full-stack project has UI behavior, rendering, interaction, or visible regression issues and you need a browser-first workflow led by Playwright.
---

# next-harness-debug-ui

## Overview

`next-harness-debug-ui` handles visible and interactive failures. It starts in the browser, captures evidence, and only broadens scope if the browser evidence requires it.

## When to Use

Use it when:

- a screen looks wrong
- an interaction is broken
- a user-visible regression must be reproduced
- a flow needs browser verification

## What This Skill Owns

- Playwright-first reproduction
- interaction evidence collection
- deciding whether a temporary `/dev/pages/*` review page is needed

## What This Skill Does Not Own

- framework runtime diagnosis as the primary path
- route or API debugging as the primary path
- score-based Lighthouse or Core Web Vitals auditing as the primary path

## Required Tool Order

- Playwright first
- use `/dev/pages/*` when human review is needed and the normal app surface is not the right validation space

## Workflow

1. Reproduce the issue in the browser.
2. Capture direct evidence.
3. Form a cause hypothesis tied to that evidence.
4. Make the smallest useful change.
5. Re-run the same browser path.
6. Create a `/dev/pages/*` page only when human review needs a stable temporary surface.
7. Escalate to `next-harness-audit-performance` when the dominant question is page speed, Lighthouse scoring, or Core Web Vitals quality rather than visible interaction behavior.

## Script Entry Points

- `scripts/next-harness/ensure-dev-pages.sh`

## Verification

- confirm the broken interaction or rendering issue is reproduced before fixing
- confirm the same interaction path passes after the fix

## Common Mistakes

- reasoning about UI without opening the browser
- creating temporary review pages when the live route is sufficient
- staying in UI debugging when the user is asking for quantitative performance evaluation
