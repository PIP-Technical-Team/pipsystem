---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261209T151500Z-d5-newest-version
status: partial
updated: 2026-12-09T15:40:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 5217d72db716e8a87b168a410a23e75a7b7740b7 (before the commit that holds this handoff)
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (phases 1 to 4 done; phase 5 steps 7, 8 and D5 done; steps 9 and 10 NOT RUN)
next: Andres approves or declines the real run `process COL --bootstrap` (plan step 9). It is a real-data run and needs his approval for that run. After it, step 10 compares one Colombia number with published PIP.
---

# Release run 20261207_TEST: D5, newest version of each survey and module

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261208T233000Z-survey-flow-rule-phase1`.

## Summary

Andres, in chat on 2026-12-09: "D5: option A. Implement it on the pipdata
branch, show me the Colombia preview again, and ask me before the real run."
Option A: process only the newest version of each survey and module.

Done: the rule is in pipdata, tested, pushed and installed in the run
library. The read-only Colombia preview is clean. The real `process COL` run
was **not** started; it waits for Andres's approval.

In the same message Andres asked whether a new session makes sense after
this run, said the session seemed confused on some things, and asked whether
the work is in planning or in execution. Answered in chat: the approved plan
is being executed (phase 5); the next session can start from this handoff
and the plan.

## Changes

pipdata, worktree `/Users/acastanedaa/temp/pip-release-20261207/pipdata`,
branch `feat/process-what-we-have`, commit
`08ab04a16035fcbe2bce14b86ce08b1dc80ad419` (pushed; pull request 47, body
updated):

- `R/dependency_execution.R`: new `pd_newest_survey_versions()`. For each
  country, year, survey, module and tool it keeps the highest master
  version, then the highest alternative version. Versions are compared as
  numbers ("v07" is newer than "V06"). A version without a number aborts
  with class `pipdata_dlw_inventory_schema_error`.
  `.filter_completed_dlw_validation_inventory()` calls it before it keeps
  the valid rows, so every route (run, change report, planning) uses it.
- `R/pd_run_pipeline.R`: with `verbose`, a notice says how many valid files
  are left out as older versions. Help text of `inv` updated
  (`man/pd_run_pipeline.Rd`).
- `tests/testthat/test-dependency-execution.R`: two new tests ("only the
  newest version of each survey and module is kept"; "the completed
  validation filter keeps the newest version only").

pipsystem, branch `feat/release-run-20261207` (not pushed):

- `tools/release-run/install-main.R`: pipdata override at `08ab04a…`.
- `.cg-docs/plans/2026-12-08-m2-process-what-we-have.md`: D5 approved and
  done; new preview recorded; Out of scope, Later and Gaps updated.
- `notes/survey-data-flow.md`, section 6, Question 2: answered.
- `SYSTEM_DESIGN.md`, section 14 (Gaps): status of point (a) updated. No
  Decided item changed.

Run library (`tools/release-run/install-main.R` receipt): pipdata
`08ab04a16035fcbe2bce14b86ce08b1dc80ad419`. Others unchanged: stamp
`f25aa9db28d8e8cc2e247e6c178ea65872865624`, dlw
`5315636f9a09d823af03f8a9a81f24d684071598`, pipaux
`aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4`, pipfun
`a5b8ca60d180921a373080f6a1da0299ebc2629f` (taken from the file's pins, not
re-read from the library in this run).

## Checks run

- pipdata full suite, run library plus `devtools::test()`, macOS, on the
  working tree that was committed unchanged as `08ab04a…`: 710 tests, 0
  failed, 45 errors, 5 skipped. The 45 errors are the baseline's
  (`76518dc…`), compared by name with `diff`.
- Mutation check: with the call to `pd_newest_survey_versions()` removed
  from the filter, "the completed validation filter keeps the newest version
  only" fails (21 tests, 1 failed). File restored from a copy.
- Real data, read only, release `20261207_TEST`, pipdata `08ab04a…`
  installed (`pd_change_report()` for Colombia; nothing written): plan in 9
  seconds; 146 rows: 52 clean (rebuild), 47 metadata (refresh), 47 deflate
  (refresh); reason `unknown_provenance`; Colombia only; 52 expected output
  names, 47 already in the shared list, 0 expected from more than one file,
  0 files with no expected output. Without bootstrap it stops with "Unknown
  legacy provenance requires bootstrap = TRUE", as expected for a release
  with no manifest.
- Same data, pipdata working copy loaded from source: validated list 191
  rows, all Colombia, all valid; 52 kept (ALL 22, GPWG 22, GROUP 4, HIST 4);
  52 survey-module groups, 0 whose newest version is not valid, 0 ties; all
  47 Colombia rows of the shared list are among the 52; 5 kept files are new
  to the shared list (`COL_1980_ENH_v01_M_v01_A_GMD_GROUP`,
  `COL_1988_ENH_v01_M_v01_A_GMD_GROUP`,
  `COL_1989_ENH_v01_M_v01_A_GMD_GROUP`,
  `COL_2024_GEIH_V01_M_V01_A_GMD_ALL`,
  `COL_2024_GEIH_V01_M_V01_A_GMD_GPWG`); 0 Colombia rows processed before
  and not among the kept files.
- `pipsys check-doc SYSTEM_DESIGN.md`, full output read: 53 problems, the
  same count as before this run (one "no ## Gaps section", 52 package-file
  citations the tool looks for inside pipsystem). No new one.

## Gaps

- NOT RUN: the processing stage on real data (plan step 9) and the
  comparison with published PIP (step 10).
- The session's own reading, not confirmed by Andres: the newest version is
  chosen among all checked files, and when it is not valid the older valid
  version does not take its place (as `last_ver_inv()`,
  `R/utils.R:335-366`). Colombia has no such case. The run does not list
  such a survey.
- A file of the shared list that is valid and no longer the newest version
  is reported with the surveys "not validated now"; the wording names one
  case only. Colombia has none.
- UNKNOWN: what the reconciliation of the shared list does when a new
  version of a survey arrives while the list holds the row of the older
  version (both give the same output name). Not tried.
- A tie (two files with the same master and alternative version in one
  group) is kept, as on the older route. Colombia has none.
- The share that holds `kilo_temp` (for the run log) was not connected on
  this Mac at 2026-12-09 15:30 UTC; the pipeline share was. It must be
  connected before the real run, or Andres names another place for the log.
- Still open from the earlier handoff: questions 1, 3, 4 and 5 of
  `notes/survey-data-flow.md` section 6; confirmation of the reworded PFW
  sentence (`SYSTEM_DESIGN.md` section 3.3); report-and-skip for surveys
  that cannot match PCE or CPI (needed before an all-countries run); review
  of pipdata pull requests 46 and 47 and stamp 25.
