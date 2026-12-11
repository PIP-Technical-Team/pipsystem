---
schema: pip-handoff-v2
project: pipsystem
task: m2-offline-test-release
run: 20261206T222313Z-work
status: blocked
updated: 2026-12-07T15:03:35Z
owner: goal-root
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: db9f04a9d80d1064ebda227ddba64b174bcc75a6
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md
next: Review whether the used-CPI check should count the required metadata refresh or retain the two-call rule and change the input design. Preserve the failed case and resume the whole plan only after a reviewed decision.
---

## Summary

The user approved saving one exact member list for a completed TEST release and reading it by name. See [run evidence](../../../../../work-reports/2026-12-06-m2-build-and-reopen-an-offline-test-release-2.md).

## Changes

Pipdata records successful package saves, pipload reads the named release, and Stamp checks the exact saved bytes in a scoped copy. Changes are local and uncommitted.

## Checks

The final installed macOS run passed 162 public capture/reopen, 29 reader and 119 API/fingerprint assertions. A reopened at 6 with a newer version present; B reopened at 12. Five fresh readers observed zero Stamp recipe callbacks and no store changes. The damage copy rejected the missing version without fallback. The current full Stamp suite passed 4,292 assertions, and the selected offline pipload tests passed 1,024. An independent unchanged replay observed zero adjustment and mean calls. The unused CPI edit ran no survey work. The used CPI edit produced the expected mean of 3 but ran one additional metadata refresh, so V5 failed. Both CPI tests used separate copies and preserved the original release and its 12 saved versions.

## Gaps

The selected offline pipdata regressions passed 832 assertions across nine files, with 34 existing survey warnings and no failures, errors or skips. No test job remains active. The used-CPI failure remains: exact adjustment reads the changed CPI through new saved metadata. The dependent two-survey check was not run. Full pipdata and pipload suites and Windows are not verified. No phase was closed. No commits, production or external tracking changes.
