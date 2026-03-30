# Lighthouse Performance Audit Design

**Date:** 2026-03-30

## Goal

Add Lighthouse to `next-harness` as the default page-performance evaluation mechanism for Next.js and full-stack projects.

The repository should guide agents to use Lighthouse intentionally, route performance-audit requests to a dedicated skill, and define default pass/fail thresholds that work without extra user input.

## Product Shape

The Lighthouse integration is a skill-level capability, not an application runtime feature inside this repository.

It will be introduced through:

- a new dedicated skill: `next-harness-audit-performance`
- routing support from `next-harness`
- escalation guidance from `next-harness-debug-ui`
- repository documentation updates so the capability is discoverable

## Why A Dedicated Skill

Performance auditing is not the same job as visual UI debugging.

`next-harness-debug-ui` should remain responsible for visible rendering, interaction, and browser-behavior problems. Lighthouse auditing should own score-based evaluation, Core Web Vitals interpretation, and structured performance remediation guidance.

This separation keeps the verification path clear:

- UI debugging: reproduce a visible issue with browser automation
- performance auditing: run Lighthouse, compare against thresholds, explain the largest opportunities

## Routing Model

### `next-harness`

`next-harness` should route tasks to `next-harness-audit-performance` when the request is primarily about:

- Lighthouse
- page performance
- Core Web Vitals
- Web Vitals
- page speed
- page-performance audit requests expressed in Chinese or English

The router should return:

- `selected_skill=next-harness-audit-performance`
- a reason indicating that the task is dominated by performance evaluation
- `primary_tool=lighthouse`
- a verification path based on re-running the same audited page after changes

### `next-harness-debug-ui`

The UI skill should explicitly say that it escalates to `next-harness-audit-performance` when the dominant question is quantitative page quality rather than visible interaction behavior.

Examples:

- "the page feels slow"
- "why is the Lighthouse score low"
- "audit this route before launch"
- "check LCP and CLS"

## Default Audit Policy

The new skill should define default thresholds that agents can use without asking for custom budgets first.

Default thresholds:

- `performance >= 90`
- `accessibility >= 95`
- `best-practices >= 95`
- `seo >= 90`

The skill should require agents to call out the most important underlying metrics and not just the category scores.

Minimum metric attention:

- `LCP`
- `CLS`
- `INP` when available from the chosen audit path
- major Lighthouse opportunity items that explain the score loss

## Output Contract

The skill should guide agents to produce a performance result in this shape:

1. target page and environment used for the audit
2. score summary against thresholds
3. pass/fail outcome
4. top issues affecting the result
5. smallest next remediation steps
6. re-run expectation after the fix

This keeps the skill useful as a reusable evaluation mechanism instead of a one-off command recipe.

## Repository Changes

### New Files

- `.agents/skills/next-harness-audit-performance/SKILL.md`
- `docs/specs/2026-03-30-lighthouse-performance-design.md`
- `docs/plans/2026-03-30-lighthouse-performance-plan.md`

### Updated Files

- `README.md`
- `.agents/skills/next-harness/SKILL.md`
- `.agents/skills/next-harness-debug-ui/SKILL.md`
- `scripts/next-harness/route-task.sh`

Optional:

- `scripts/next-harness/suggest-lighthouse.sh`

The optional script should only suggest or normalize command usage. This repository should not become a full Lighthouse runtime wrapper unless a later change explicitly expands scope.

## Skill Behavior

`next-harness-audit-performance` should:

- prefer Lighthouse as the primary evaluation tool
- state when to run against local dev, preview, or production targets
- require explicit target URLs or route selection
- report thresholds and failures clearly
- distinguish score collection from remediation work
- require the same page to be re-audited after changes

It should not:

- replace runtime-debugging workflows
- absorb generic UI debugging SOPs
- promise stable real-user metrics from synthetic audits alone

## Verification Strategy

This repository should verify the integration at the repository level, not by running real Lighthouse audits during repository tests.

Required verification:

- the routing script selects `next-harness-audit-performance` for performance-audit tasks
- the new skill is discoverable in the repository tree and README
- the UI skill references the performance skill for quantitative audit cases
- the new skill includes thresholds, primary tool choice, verification loop, and common mistakes

## Scope Boundaries

Included now:

- skill design
- routing support
- documentation updates
- default thresholds

Deferred:

- automated Lighthouse execution helpers
- CI budget enforcement
- persisted performance history
- repository-local score dashboards

## Success Criteria

The Lighthouse integration is ready when:

- agents can discover a dedicated performance-audit skill
- `next-harness` routes performance requests to it
- `next-harness-debug-ui` clearly hands off score-based work
- default thresholds are documented and reusable
- the repository documentation presents Lighthouse as the default page-performance evaluation mechanism
