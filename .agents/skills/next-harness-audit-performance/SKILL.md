---
name: next-harness-audit-performance
description: Use when a Next.js or full-stack project needs page-performance evaluation, Lighthouse scoring, or Core Web Vitals analysis with explicit pass/fail thresholds.
---

# next-harness-audit-performance

## Overview

`next-harness-audit-performance` handles score-based page-quality evaluation.

It treats Lighthouse as the default performance-audit mechanism, uses explicit thresholds, and requires the same page to be re-audited after changes.

## When to Use

Use it when:

- a page needs a Lighthouse audit
- launch readiness depends on page-quality scores
- Core Web Vitals need interpretation
- the user asks why a page is slow
- a route needs a quantitative performance baseline

Do not use it when:

- the dominant problem is a visible interaction bug without performance concerns
- the dominant problem is a runtime failure or broken route contract

## What This Skill Owns

- Lighthouse-first page auditing
- default score thresholds
- pass/fail interpretation for page-quality audits
- explanation of the largest score-loss drivers
- re-audit verification after remediation

## What This Skill Does Not Own

- generic browser interaction debugging as the primary workflow
- runtime diagnosis as the primary workflow
- route and API inspection as the primary workflow
- real-user monitoring claims from synthetic audits alone

## Default Thresholds

Unless the user provides stricter budgets, use these thresholds:

- `performance >= 90`
- `accessibility >= 95`
- `best-practices >= 95`
- `seo >= 90`

Always inspect the underlying metrics and not just the category scores.

Minimum metrics to call out:

- `LCP`
- `CLS`
- `INP` when available from the audit output
- the highest-impact Lighthouse opportunities

## Required Tool Order

- Lighthouse first
- browser verification second when the audited issue also needs human-visible confirmation
- framework or route tools only when the audit result points to those layers

## Workflow

1. Identify the exact target page and environment to audit.
2. Run Lighthouse against that page using the project-appropriate target.
3. Compare the results against the default thresholds unless the user supplied different budgets.
4. Call out pass/fail status and the most important underlying metrics.
5. Tie remediation advice to the biggest score-loss drivers.
6. Re-run Lighthouse against the same page after the fix.

## Output Contract

The audit result should include:

1. target page and environment
2. score summary against thresholds
3. pass/fail outcome
4. top causes of score loss
5. smallest useful remediation steps
6. re-audit expectation

## Verification

- confirm the audited page and environment are stated explicitly
- confirm the score summary is compared against thresholds
- confirm the same page is re-audited after changes

## Common Mistakes

- treating Lighthouse as optional for score-based page audits
- reporting only category scores without `LCP`, `CLS`, `INP`, or opportunity details
- changing pages and claiming improvement without a fresh re-audit
- treating synthetic audit scores as identical to real-user telemetry
