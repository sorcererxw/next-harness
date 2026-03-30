## Next Harness

This repository uses the `next-harness` skill family for Next.js and full-stack debugging, initialization, and agent-oriented repository preparation.

### Default Entry Point

When working in this repository, prefer invoking `next-harness` before inventing a custom workflow.

`next-harness` is the routing skill. It detects project state, selects the correct specialized skill, and enforces the expected verification loop.

### Debugging Priorities

Use the following order unless repository-specific facts clearly require otherwise:

- runtime and framework errors: Next.js MCP first
- UI behavior and interaction: Playwright first
- routes and API handlers: `curl` first
- database state and query validation: direct database access first

### Temporary Agent Workspaces

This repository may use:

- `/dev/pages/*` for temporary human-reviewed UI validation pages
- `/dev/jobs/*` for temporary controlled debug endpoints

Keep these workspaces easy to discover and easy to remove when they are no longer needed.
