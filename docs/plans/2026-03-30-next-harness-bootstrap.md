# Next Harness Bootstrap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create the first release of the `next-harness` skills repository, including documentation, skill skeletons, and helper script placeholders.

**Architecture:** The repository will use `.agents/skills/*` as the primary skill layout, with one routing skill, two bootstrap skills, six specialized debug/dev skills, and a small set of reusable shell helpers under `scripts/next-harness/*`. The documentation layer explains the architecture while the skill files encode the agent-facing SOPs.

**Tech Stack:** Markdown, shell scripts, repository documentation

---

### Task 1: Write the repository documentation baseline

**Files:**
- Create: `docs/specs/2026-03-30-next-harness-design.md`
- Create: `docs/plans/2026-03-30-next-harness-bootstrap.md`
- Create: `README.md`

- [ ] **Step 1: Write the design and implementation documents**

Add the agreed repository scope, skill list, routing model, and shell helper strategy to the spec and plan files.

- [ ] **Step 2: Verify the documents exist**

Run: `find docs -maxdepth 3 -type f | sort`
Expected: the spec and plan files appear in the listing

- [ ] **Step 3: Write the README**

Document what the repository is, which skills it publishes, how the optimize/bootstrap model works, and how to install it.

- [ ] **Step 4: Verify the README is readable**

Run: `sed -n '1,220p' README.md`
Expected: concise installable project overview with the first-release skill list

### Task 2: Create the skill directory skeleton

**Files:**
- Create: `.agents/skills/next-harness/SKILL.md`
- Create: `.agents/skills/next-harness-init/SKILL.md`
- Create: `.agents/skills/next-harness-optimize/SKILL.md`
- Create: `.agents/skills/next-harness-debug-runtime/SKILL.md`
- Create: `.agents/skills/next-harness-debug-ui/SKILL.md`
- Create: `.agents/skills/next-harness-debug-route/SKILL.md`
- Create: `.agents/skills/next-harness-debug-data/SKILL.md`
- Create: `.agents/skills/next-harness-dev-pages/SKILL.md`
- Create: `.agents/skills/next-harness-dev-jobs/SKILL.md`

- [ ] **Step 1: Create the skill directories**

Create each `.agents/skills/<skill-name>/` directory for the first-release set.

- [ ] **Step 2: Draft the first-pass `SKILL.md` files**

Each file should include frontmatter, scope boundaries, workflow, script entry points, verification, and common mistakes.

- [ ] **Step 3: Verify the skill tree**

Run: `find .agents/skills -maxdepth 2 -name SKILL.md | sort`
Expected: nine skill files appear

### Task 3: Add helper shell script placeholders

**Files:**
- Create: `scripts/next-harness/detect-project.sh`
- Create: `scripts/next-harness/init-project.sh`
- Create: `scripts/next-harness/route-task.sh`
- Create: `scripts/next-harness/optimize-project.sh`
- Create: `scripts/next-harness/ensure-dev-pages.sh`
- Create: `scripts/next-harness/ensure-dev-jobs.sh`
- Create: `scripts/next-harness/detect-db.sh`

- [ ] **Step 1: Create minimal executable-safe shell placeholders**

Each script should include a shebang, `set -euo pipefail`, a short purpose comment, and a `not implemented yet` message.

- [ ] **Step 2: Verify script layout**

Run: `find scripts/next-harness -maxdepth 1 -type f | sort`
Expected: the five helper scripts appear

- [ ] **Step 3: Verify shell readability**

Run: `sed -n '1,120p' scripts/next-harness/detect-project.sh`
Expected: readable placeholder shell script with strict mode enabled

### Task 4: Final repository verification

**Files:**
- Modify: `README.md`
- Modify: `.agents/skills/*/SKILL.md`
- Modify: `scripts/next-harness/*.sh`

- [ ] **Step 1: Review the repository tree**

Run: `find . -maxdepth 4 -type f | sort`
Expected: README, docs, nine skills, and five helper scripts are present

- [ ] **Step 2: Review skill discoverability**

Run: `rg -n "^description: Use when" .agents/skills/*/SKILL.md`
Expected: every skill description begins with `Use when`

- [ ] **Step 3: Review repository summary**

Run: `git status --short`
Expected: only the newly added first-release repository files appear
