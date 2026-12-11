---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261209T161500Z-process-col-first-run
status: partial
updated: 2026-12-09T19:00:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: afb2d38ab9bd7183ef0af5358b4478f6d4860f46 (before the commit that holds this handoff)
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (phase 5: step 9 FAIL on the first run, step 10 NOT RUN)
next: Andres decides D6 (where the "no missing welfare value" check runs) and approves or declines a second real run `process COL --bootstrap`. Then step 10.
---

# Release run 20261207_TEST: first real run of the processing stage

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261209T151500Z-d5-newest-version`.

## Summary

Andres, in chat on 2026-12-09: "Approved: run process COL --bootstrap now,
then compare one Colombia number with published PIP."

The run was started once, at 16:15 UTC, and **failed**: "failed (terminal)
selected=52, attempted=4, succeeded=0, failed=4, skipped=48, blocked=48,
errors=4". The comparison with published PIP is **NOT RUN**: no
price-adjusted output exists.

Three causes were found. Two are fixed in pipdata and installed. The third
is a validation rule and waits for Andres (D6). No second run was started.

## What the failed run wrote (verified read only)

- `pip_inventory/20261207_TEST/recode_spec.qs2`: first version
  `95f78f309f351383`.
- `pip_inventory/20261207_TEST/pip_release_inventory.qs2`: first version
  `4a4504cf8e81147f`, 4,148 rows (a full copy of the shared list).
- Shared list `pip_master_inventory.qs2`: new version `24756edb0a45dc4e`.
  Against the earlier version `eaa0f894ad5dfbf0`: same 4,148 rows, same
  columns; only `latest_release_version_id` differs (all rows, now
  `4a4504cf8e81147f`, before `6dda87b174d0f42a`). The earlier version is
  kept.
- Surveys store: new version `62ce3e174090ca15` of
  `COL_1991_ENH_INC_GROUP.qs2`. The shared list still points to the August
  version `69b8b29660665f02`. `all.equal()` of the two is TRUE; `welfare`
  differs in the last digits only (content hash `401872b3e336c1b6` against
  `6a0f1a9247109426`).
- No manifest. No file in the metadata or price-adjusted stores.
- Log: `process-COL-20261209T161533Z.log` in
  `kilo_temp/release-run-20261207/` on the temp share. It has the summary
  and not the four error messages (they were kept only in the R session).

## Causes

1. **Address as text (fixed).** After a save, `pd_revalidate_snapshot()`
   looked for the receipt of the saved file by comparing addresses as text.
   The `pip` store catalog holds 4,148 addresses written from Windows, in
   lower case, starting with the server name; a save from the Mac reports
   the Mac address. No match, so the run stopped with "A frozen catalog row
   is no longer exact" (class `pipdata_dependency_snapshot_stale`). The
   message was reproduced by calling the function on real data with the
   run's state rebuilt in memory; it was not read from the run itself.
   Fix: pipdata `ee97c097f59f90dde962285a7a6ac72a504c8607`,
   `pd_catalog_path()` in `R/dependency_execution.R`, used in
   `pd_revalidate_snapshot()` and `pd_advance_execution_state()`.
2. **haven not loaded (fixed).** With only the installed packages and no
   earlier download in the session, cleaning
   `COL_2001_ECH_V01_M_V06_A_GMD_ALL` stops hard with "Can't convert `x`
   <haven_labelled> to <character>". With `loadNamespace("haven")` first it
   passes. Fix: pipdata `6a6bc5b0a33a2a1d76aae0c0b9216ae32826cdd0`,
   `R/inv_dlw_load.R`. This was not reached by the real run; it was found
   by the no-write check.
3. **Missing welfare values (open, D6).** `format_wlf()`
   (`R/pd_dlw_clean.R:190-213`) aborts when any welfare value is missing.
   The check was added on 2026-11-02 in pipdata
   `57006c2f39fc6f3e03413515ee941d122e44c6dd`. It runs at
   `R/pd_dlw_clean.R:76`, before `wbpip_clean()` at line 82, which calls
   `wbpip:::md_clean_data()` (`R/pd_wbpip_clean.R:42`). Raw files measured:
   2018 GEIH 3,000 of 762,753 rows without welfare (0.39%; 0.27% of
   weight); 2022 GEIH 2,135 of 863,677; 2008 GEIH 5,426 of 816,608; 1992
   ENH HIST 942 of 61,132; 2001 ECH 0. The versions stored on 2026-08-07
   have 759,753, 861,542, 811,055, 60,190 and 108,021 rows and no missing
   welfare. No test under `tests/testthat` names `format_wlf` or that
   message (grep); other tests may pin the behaviour by class.
4. Data condition, not a code fault: `COL_1980`, `COL_1988`, `COL_1989`
   `ENH` GROUP files have no `gd_type` variable (`gd_type_miss`); the run
   records them and goes on.

## Changes

pipdata, worktree `/Users/acastanedaa/temp/pip-release-20261207/pipdata`,
branch `feat/process-what-we-have` (pushed, pull request 47, body updated):
`ee97c097f59f90dde962285a7a6ac72a504c8607` (address match, three tests) and
`6a6bc5b0a33a2a1d76aae0c0b9216ae32826cdd0` (haven; no unit test).

pipsystem, branch `feat/release-run-20261207` (not pushed):

- `tools/release-run/run-release.R`: after the summary, the `process` stage
  prints every error and warning of the run and of each step.
- `tools/release-run/process-dry-run.R` (new): no-write check of the clean
  step for one country; every function that writes is replaced in memory.
- `tools/release-run/install-main.R`: pipdata override at `6a6bc5b…`.
- Plan (F11 to F17, D6), `SYSTEM_DESIGN.md` section 14 (Gaps bullet only).

Run library: pipdata `6a6bc5b0a33a2a1d76aae0c0b9216ae32826cdd0` (install
receipt). Others not reinstalled in this run.

## Checks run

- pipdata full suite on the working tree with the address fix, before one
  speed change to it: 713 tests, 0 failed, 45 errors, 5 skipped; the 45 are
  the baseline's by name (`diff`). After the speed change:
  `dependency-execution` 24 tests, 0 failed; `pd-run-pipeline`,
  `pd-change-report`, `pd-process-data` 30 tests, 0 failed. At `6a6bc5b…`:
  `inv-dlw-load`, `dependency-inputs`, `dependency-execution` 39 tests, 0
  failed. The full suite was not rerun after the speed change or the haven
  commit.
- Mutation check: with `pd_catalog_path()` returning its input, the three
  new tests fail. File restored.
- The speed change: the first version of the fix took 350 seconds for one
  file's record step on real data (4,148 catalog rows); after it, 13
  seconds.
- No-write check, `tools/release-run/process-dry-run.R COL`, pipdata
  `6a6bc5b…` installed, files saved 0: 11 pass (1991 GROUP, ten ECH files
  2001 to 2005), 41 refused with the run going on (38 missing welfare, 3
  `gd_type`), 0 that would stop the run.
- Same with `--welfare-check-after` (the check of cause 3 moved after the
  drop step, in memory only): 49 pass, 3 refused (`gd_type`), 0 that would
  stop the run. Row counts of the cleaned outputs equal the August versions
  for the five files compared.
- Published PIP numbers for Colombia were downloaded from the public PIP
  service (30 rows, version `20260922_2021_01_02_PROD`) for step 10; not
  used yet.

## Gaps

- NOT RUN: a complete run of the stage; plan step 10.
- The no-write check covers the clean step only. The metadata and
  price-adjustment steps have never run on this data from the Mac; more
  address or environment faults may wait there. It also checks each file
  against the starting state, not one after the other.
- UNKNOWN: whether other pipdata code compares addresses as text. A grep of
  the engine files found the two places fixed; the search was not complete.
- UNKNOWN: why haven was loaded in the sessions that built the August
  versions.
- The new version `62ce3e174090ca15` of `COL_1991_ENH_INC_GROUP` stays in
  the surveys store, not referenced by the shared list. A later run reuses
  it (same content). Removing it would need Andres's approval; the session
  recommends leaving it.
- The Mac gives a different content hash from Windows for equal numbers
  (rounding in the last digits). Seen on one file. Every file processed on
  the Mac is likely to get a new version; not measured beyond that file
  ("new content" was reported for 48 files in the no-write check, cause not
  separated from other differences).
- D6 is open. Earlier open items stand: questions 1, 3, 4, 5 of
  `notes/survey-data-flow.md` section 6; the PFW sentence in
  `SYSTEM_DESIGN.md` section 3.3; report-and-skip for surveys without PCE
  or CPI; reviews of pipdata 46 and 47 and stamp 25.
