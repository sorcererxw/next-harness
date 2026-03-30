# Lighthouse Performance Audit Implementation Plan

**Goal:** Add Lighthouse to `next-harness` as the default page-performance evaluation mechanism through skill, routing, and documentation updates.

**Architecture:** Introduce a dedicated `next-harness-audit-performance` skill, teach the router to select it for Lighthouse and Web Vitals requests, and update the existing UI skill and README so performance auditing is a first-class, discoverable verification path.

**Tech Stack:** Markdown, shell scripts

---

### Task 1: Add the dedicated performance-audit skill

**Files:**
- Create: `.agents/skills/next-harness-audit-performance/SKILL.md`

- [ ] **Step 1: Draft the skill**

Describe the scope, default thresholds, primary tool choice, workflow, verification loop, and common mistakes for Lighthouse-based page-performance auditing.

- [ ] **Step 2: Verify skill shape**

Run: `sed -n '1,240p' .agents/skills/next-harness-audit-performance/SKILL.md`
Expected: the skill documents Lighthouse as the primary tool and includes thresholds plus a re-audit verification rule

### Task 2: Update routing and UI handoff

**Files:**
- Modify: `.agents/skills/next-harness/SKILL.md`
- Modify: `.agents/skills/next-harness-debug-ui/SKILL.md`
- Modify: `scripts/next-harness/route-task.sh`

- [ ] **Step 1: Extend router classification**

Route Lighthouse and page-performance audit requests to `next-harness-audit-performance`.

- [ ] **Step 2: Update skill guidance**

Teach `next-harness` and `next-harness-debug-ui` when to route or escalate to the performance skill.

- [ ] **Step 3: Verify router behavior**

Run: `scripts/next-harness/route-task.sh . "run lighthouse on the homepage"`
Expected: `selected_skill=next-harness-audit-performance`

### Task 3: Update repository documentation

**Files:**
- Modify: `README.md`
- Create: `docs/specs/2026-03-30-lighthouse-performance-design.md`
- Create: `docs/plans/2026-03-30-lighthouse-performance-plan.md`

- [ ] **Step 1: Update the README**

Add the new skill and explain that Lighthouse is the default page-performance evaluation mechanism.

- [ ] **Step 2: Verify docs**

Run: `rg -n "Lighthouse|next-harness-audit-performance" README.md docs/specs docs/plans`
Expected: the capability is discoverable in the repository docs

### Task 4: Final repository verification

**Files:**
- Modify: `README.md`
- Modify: `.agents/skills/next-harness/SKILL.md`
- Modify: `.agents/skills/next-harness-debug-ui/SKILL.md`
- Modify: `scripts/next-harness/route-task.sh`
- Create: `.agents/skills/next-harness-audit-performance/SKILL.md`

- [ ] **Step 1: Verify repository tree**

Run: `find .agents/skills -maxdepth 2 -name SKILL.md | sort`
Expected: the new performance skill is present with the existing skill set

- [ ] **Step 2: Verify working tree**

Run: `git status --short`
Expected: only the intended Lighthouse-related repository updates appear
