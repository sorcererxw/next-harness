---
name: next-harness-optimize
description: Use when a Next.js or full-stack repository already exists and needs to be prepared for reliable future agent work through AGENTS.md bootstrap rules, dev workspaces, and helper entry points.
---

# next-harness-optimize

## Overview

`next-harness-optimize` prepares an existing repository for future agent work. Its main job is to write or update a narrow `Next Harness` bootstrap section inside the target repository's `AGENTS.md` and establish the expected temporary workspaces.

## When to Use

Use it when:

- a repository exists but does not yet have the `next-harness` bootstrap entry point
- the repository needs stable agent-facing conventions
- a fresh scaffold from `next-harness-init` has finished boot verification

Do not use it when:

- the primary task is still project scaffolding

## What This Skill Owns

- repository audit for harness readiness
- creating or updating a `## Next Harness` section in `AGENTS.md`
- establishing `/dev/pages/*` and `/dev/jobs/*` conventions
- adding stable helper entry points

## What This Skill Does Not Own

- full project scaffolding
- solving later debugging tasks directly
- dumping all specialized SOPs into `AGENTS.md`

## Detection Rules

Audit the target repository for:

- `AGENTS.md`
- app structure
- package manager
- monorepo boundaries
- existing debug or dev workspaces
- existing scripts
- likely database stack

## Required Tool Order

- repository inspection first
- bootstrap text update second
- helper workspace and script setup third
- verification last

## Workflow

1. Audit the repository.
2. Create or update the `## Next Harness` section in `AGENTS.md`.
3. Establish `/dev/pages/*` and `/dev/jobs/*` conventions.
4. Add or update stable helper entry points and router-aware workspace templates.
5. Verify the repository is now harness-ready.

## AGENTS.md Policy

Write only the narrow bootstrap section:

- prefer `next-harness` as the default entry point
- state the default debugging priority order
- reserve `/dev/pages/*` for temporary human-reviewed UI validation pages
- reserve `/dev/jobs/*` for temporary controlled debug endpoints

Keep specialized SOPs in skills, not in `AGENTS.md`.

## Script Entry Points

- `scripts/next-harness/optimize-project.sh`
- `scripts/next-harness/ensure-dev-pages.sh`
- `scripts/next-harness/ensure-dev-jobs.sh`
- `scripts/next-harness/detect-db.sh`

## Verification

- confirm the `Next Harness` section exists in `AGENTS.md`
- confirm the repository has discoverable dev workspaces
- confirm future work has a clear `next-harness` entry point

## Common Mistakes

- replacing the entire `AGENTS.md` when only one section needs to be managed
- copying specialized debug SOPs into `AGENTS.md`
- declaring success before the bootstrap entry point is actually present
