---
schema: pip-handoff-v2
project: pipsystem
task: m2-colombia-test-release
run: 20261203T224103Z-september-records
status: blocked
updated: 2026-12-03T22:41:03Z
owner: cg-work
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: 6e0db66c88d260c4b47829b8c9ec92e2334d1c3c
plan: .cg-docs/plans/2026-12-02-m2-colombia-test-release.md (working copy)
next: Locate the production input record for the Colombia 2010 PIP survey or an independent estimate explicitly tied to V02/V09.
---

## Summary
The September production archive identifies the same survey revision as March. It does not identify the original input revision under test.

## Changes
Evidence only. No data or code changed.

## Checks run
Verified the mounted server and share, then checked eight aggregate FST files in the supplied September estimations folder. In `20260922_2021_01_02_PROD/estimations/survey_means.fst`, row 431 uniquely matches COL, 2010, national, income. Its ID is `COL_2010_GEIH_V04_M_V01_A_PIP_PC-GPWG`. The stored mean matches March row 430. September `prod_svy_estimation.fst` row 499 and `dist_stats.fst` row 522 agree on ID and mean. No microdata read or pipeline run.

## Gaps
No V02/V09 source link or rounding rule in these tables. This check did not revisit April inputs or change any phase status.
