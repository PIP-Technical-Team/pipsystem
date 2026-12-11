---
schema: pip-handoff-v2
project: pipsystem
task: m2-offline-test-release
run: 20261204T171320Z-work
status: blocked
updated: 2026-12-04T17:39:00Z
owner: goal-root
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: db9f04a9d80d1064ebda227ddba64b174bcc75a6
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md
next: Stamp and PIP owners resolve exact recipe parent storage and proof; then the Code agent resumes the full plan at Phase 1.
---

## Summary

The macOS writer-lock repair passed. Stamp does not plan with an exact saved input from a separate registered storage root. See the [execution report](../../../../../work-reports/2026-12-04-m2-build-and-reopen-an-offline-test-release-4.md).

## Changes

Only `pipdata` changed: safer macOS process check, with tests for invalid IDs, uncertain results and retained live-owner protection. Previous patch preserved. No change to Stamp or the legacy calculation output.

## Checks

Manifest and recovery: 11 cases, 41 assertions passed on macOS. Review P2/P3 items fixed and verified. The exact input read passed independently, but the planner rejected that parent across aliases. Windows not run. Plan and source checks passed.

## Gaps

V1 remains failed. V2 last passed on the prior synthetic survey run before the isolated lease repair. Phases 2-4 and the full review gate did not run. No Windows executor. No external tracking writes under this plan. No job is pending. Preserve the synthetic diagnostic in the approved scratch folder until the Stamp/PIP parent and proof work is verified.
