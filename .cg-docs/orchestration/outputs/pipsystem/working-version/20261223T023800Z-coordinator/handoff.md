---
schema: pip-handoff-v2
project: pipsystem
task: working-version
run: 20261223T023800Z-coordinator
status: running
updated: 2026-12-23T04:25:00Z
owner: coordinator (Opus), thread 3ba72946-0cd9-40f8-aa38-8b669f715861
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: bd1655b
plan: NONE (Andres's goal of 2026-12-23T02:38Z, quoted in NEXT.md)
next: finish the four-country run, then estimates, record, comparison with public PIP, then all countries
---

# A pipeline that works from download to estimates

## Summary
In progress. Andres asked for "a workable version": download, format, deflate
and estimate, on the test release `20261207_TEST`.

## Changes
Local commits, nothing pushed:
- pipdata `feat/m3-working-version` `ceab214`: one survey's failure no longer
  stops the run (`6391b61`), one full check per record (`ea0594a`), grouped
  files by area get the weight of their population (`24d03fe`), stage for all
  estimates (`b336561`), several surveys at once (`4e99a24`, `ceab214`).
- pipster `feat/m3-survey-estimates` `dfd8387`: median, Gini, MLD,
  polarization, shares and poverty, with wbpip's formulas.
- stamp `perf/batch-saves` `769b934`: many saves with one catalog update.
- pipsystem `tools/release-run/`: stages `estimates` and `all`,
  `compare-published.R`.

## Checks run
- pipdata suite at `b336561` plus the parallel steps, with stamp `769b934`:
  786 blocks, 3,529 checks, 0 failed, 45 errors, the same 45 as on untouched code.
- stamp files `test-batch.R`, `test-lock-unsupported.R`, `test-m2-state.R`: 0 failed.
- One save on the share: 23 s before, about 4 s in a batch of 25.

## Gaps
- Four-country run, estimates, record and comparison: not finished.
- Storage of the estimates (one table per estimate) is this coordinator's
  choice on an Open item of `SYSTEM_DESIGN.md`.
