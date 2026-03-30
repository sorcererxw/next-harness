---
name: next-harness-init
description: Use when creating a new Next.js project or app, or when adding a Next.js app into an existing repository, and you need official CLI-based scaffolding followed by harness setup.
---

# next-harness-init

## Overview

`next-harness-init` creates a runnable project or app with official tooling. It must finish by invoking `next-harness-optimize` so the result is both bootable and agent-ready.

## When to Use

Use it when:

- the repository is empty and needs a new Next.js app
- an existing monorepo needs a new Next.js app
- the user wants official CLI initialization rather than handwritten boilerplate

Do not use it when:

- the app already exists and only needs harness setup

## What This Skill Owns

- scaffold detection
- official CLI execution strategy
- app boot verification
- mandatory handoff to `next-harness-optimize`

## What This Skill Does Not Own

- long-term debugging policy
- ongoing debugging after bootstrap

## Detection Rules

Determine:

- empty directory versus existing repository
- monorepo versus single app
- package manager
- whether Tailwind, shadcn, or TypeScript should be initialized through official tooling

## Required Tool Order

- official Next.js CLI first
- official Tailwind and shadcn flows as needed
- local boot verification before repository optimization

## Workflow

1. Detect repository context.
2. Scaffold with official tools rather than handwritten files.
3. Verify the app boots.
4. Invoke `next-harness-optimize`.
5. Verify the harness artifacts exist after optimization.

## Script Entry Points

- `scripts/next-harness/detect-project.sh`
- `scripts/next-harness/init-project.sh`

## Verification

- confirm the scaffolded app boots
- confirm `next-harness-optimize` ran
- confirm the target repository now has the expected harness bootstrap entry points

## Common Mistakes

- hand-writing a Next.js scaffold instead of using official CLIs
- skipping the boot verification step
- treating `next-harness-optimize` as optional
