---
name: next-harness-dev-pages
description: Use when a temporary human-reviewed UI validation page is needed inside a Next.js repository and the page should live under /dev/pages with a discoverable index entry.
---

# next-harness-dev-pages

## Overview

`next-harness-dev-pages` manages temporary UI validation pages inside `/dev/pages/*`. These pages exist to make human review easy and controlled.

## When to Use

Use it when:

- a UI variation needs direct human confirmation
- a temporary review surface is safer than editing the main product route
- the repository needs a discoverable list of temporary validation pages

## What This Skill Owns

- creating temporary `/dev/pages/*` pages
- updating the page index or link registry
- explaining the intended review action
- generating router-aware starter templates for app-router or pages-router repositories
- documenting the recommended real route mapping for each temporary page

## What This Skill Does Not Own

- permanent product UI implementation
- generic UI debugging outside the need for a temporary review page

## Required Tool Order

- create the smallest page that captures the review question
- keep the page discoverable from a local index

## Workflow

1. Define the exact review question.
2. Create a temporary page under `/dev/pages/*`.
3. Add the page to the local index or link registry.
4. Explain what the reviewer should verify.
5. Remove or retire the page when it is no longer needed.

## Script Entry Points

- `scripts/next-harness/ensure-dev-pages.sh`

## Verification

- confirm the page is reachable
- confirm the index exposes it
- confirm the review question is explicit

## Common Mistakes

- creating temporary pages with no index entry
- leaving behind unlabeled review pages that no longer serve a purpose
