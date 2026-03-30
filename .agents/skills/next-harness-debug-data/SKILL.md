---
name: next-harness-debug-data
description: Use when the dominant problem is database state, migrations, records, query results, or connection behavior and you need to identify and access the project's common database stack directly.
---

# next-harness-debug-data

## Overview

`next-harness-debug-data` inspects real database state instead of inferring it from application code. It should identify common SQL stacks and prefer read-only evidence collection first.

## When to Use

Use it when:

- records look wrong
- migrations or seed state are suspect
- query results do not match expectations
- connection or schema state must be inspected directly

## What This Skill Owns

- identifying common database stacks
- locating connection and schema entry points
- preferring read-only direct access
- comparing application assumptions with live data state

## What This Skill Does Not Own

- arbitrary destructive writes by default
- browser-led debugging as the primary path

## Detection Rules

Look for:

- Prisma
- Drizzle
- Kysely
- raw `pg`
- `mysql2`
- `better-sqlite3`
- common hosted clients and local SQL files

Target common engines first:

- Postgres
- MySQL
- SQLite

## Required Tool Order

- project-native access path first
- ORM CLI second
- raw database access or small read-only helper scripts last

## Workflow

1. Identify the database engine and access layer.
2. Locate connection information and schema entry points.
3. Prefer read-only inspection of schema, migrations, and relevant records.
4. Compare database evidence with the reported application behavior.
5. Only perform writes when the user goal is explicit and the risk is acceptable.

## Script Entry Points

- `scripts/next-harness/detect-db.sh`

## Verification

- confirm the live database state matches the diagnosis
- confirm any fix is validated against the same records, queries, or schema checks

## Common Mistakes

- reasoning from ORM code without checking live data
- performing writes before read-only inspection is complete
