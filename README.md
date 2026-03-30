# next-harness

A skill bundle for Next.js and full-stack projects.

`next-harness` gives agents a stable entry point for:

- project initialization through official CLIs
- repository optimization for agent workflows
- runtime debugging
- UI verification
- page-performance auditing through Lighthouse
- route and API inspection
- database inspection
- temporary dev pages and debug jobs

## First Release Skills

- `next-harness`
- `next-harness-init`
- `next-harness-optimize`
- `next-harness-debug-runtime`
- `next-harness-debug-ui`
- `next-harness-audit-performance`
- `next-harness-debug-route`
- `next-harness-debug-data`
- `next-harness-dev-pages`
- `next-harness-dev-jobs`

## Mental Model

This repository is organized around one runtime entry point and a set of specialized worker skills.

- `next-harness` is the routing skill.
- `next-harness-init` creates a new project or app and must finish by invoking `next-harness-optimize`.
- `next-harness-optimize` prepares an existing target repository for future agent work by writing a `Next Harness` bootstrap section into that repository's `AGENTS.md`.
- the specialized debug and dev skills hold the domain-specific SOPs.

## Default Workflow

### New Project

1. Invoke `next-harness-init`.
2. Scaffold with official CLIs.
3. Verify the app boots.
4. Invoke `next-harness-optimize`.
5. Verify the harness artifacts.

### Existing Project

1. Invoke `next-harness-optimize`.
2. Add the `AGENTS.md` bootstrap section, helper conventions, and dev workspaces.
3. Future agent work enters through `next-harness`.

### Later Debugging Work

1. Invoke `next-harness`.
2. Let it detect project shape and classify the task.
3. Follow the specialized skill that it selects.

## Conventions Introduced Into Target Repositories

- `/dev/pages/*` for temporary human-reviewed UI validation pages
- `/dev/jobs/*` for temporary controlled debug endpoints
- a narrow `## Next Harness` section inside the target repository's `AGENTS.md`
- discoverable `index.md` files inside both temporary workspaces

## Debugging Priorities

- runtime and framework errors: Next.js MCP first
- UI behavior and interaction: Playwright first
- page performance and Core Web Vitals: Lighthouse first
- routes and API handlers: `curl` first
- database state and query validation: direct database access first

## Installation

This repository is intended to be installable with the skills toolchain, following the same general distribution style used by projects such as `impeccable`.

Example flow:

```bash
npx skills install <repo>
```

or

```bash
npx skills add <repo>
```

The exact command depends on the installer version in use.

## Repository Layout

```text
.agents/
  skills/
    next-harness/
    next-harness-init/
    next-harness-optimize/
    next-harness-debug-runtime/
    next-harness-debug-ui/
    next-harness-audit-performance/
    next-harness-debug-route/
    next-harness-debug-data/
    next-harness-dev-pages/
    next-harness-dev-jobs/
scripts/
  next-harness/
    init-project.sh
    route-task.sh
docs/
  specs/
  plans/
```

## Current Working Helpers

The repository now includes minimal working shell helpers for:

- project detection
- scaffold command generation
- skill routing
- primary tool and verification-path suggestions for routed tasks
- text and JSON output modes for routed task suggestions
- AGENTS bootstrap injection
- dev workspace creation
- router-aware dev page and dev job templates
- common database stack detection

## Status

The current repository state is the first-release bootstrap plus the first minimal working shell helpers for project detection, database detection, repository optimization, and scaffold command generation.
