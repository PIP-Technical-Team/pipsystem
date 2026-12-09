---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261209T172821Z-d6-second-run
status: partial
updated: 2026-12-09T18:20:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: f1793f36a9f6fc4f6dfdb04db443a83a1b9e034e (this run's pipsystem changes are not committed)
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (phase 5: D6 DONE, step 9 PARTIAL on the second run, step 10 NOT RUN)
next: Andres decides D7, D8 and D9 and approves or declines a third real run. Then the fixes, the run, and step 10.
---

# Release run 20261207_TEST: D6 and the second real run of the processing stage

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261209T161500Z-process-col-first-run`.

## Summary

Andres, in chat on 2026-12-09: "D6: option A. Move the 'no missing welfare
value' check in pipdata (format_wlf, R/pd_dlw_clean.R) to after the step
that drops rows with missing values. Keep the final check on the cleaned
output." and "Second real run: approved once, after the steps below pass."

1. D6 is done, tested, pushed and installed (pipdata
   `13d264ac13c6790ef891f0ff40a83fd2e35cace2`).
2. The no-write check gave what was expected: 49 pass, 3 refused.
3. The second real run was started once and ended **PARTIAL**: 22 of 52
   Colombia files cleaned and saved, 4 errors, 26 files not reached. It was
   not run again.
4. The comparison with published PIP is **NOT RUN**: the price-adjusted
   store has no Colombia file.

## Step 1. D6

Change, pipdata worktree `/Users/acastanedaa/temp/pip-release-20261207/pipdata`,
branch `feat/process-what-we-have`, from `6a6bc5b0a33a2a1d76aae0c0b9216ae32826cdd0`
(clean before the change) to `13d264ac13c6790ef891f0ff40a83fd2e35cace2`
(pushed; pull request 47 head):

- `R/pd_dlw_clean.R`: `format_wlf()` only converts welfare to a daily
  number. The check is the new `check_wlf()` (line 236), called at line 87,
  right after `wbpip_clean()` (line 82). It refuses a survey with no row
  left or with a non-finite welfare value. `.validate_clean_survey()` is
  unchanged.
- `R/code_fingerprint.R`: `check_wlf` added to the clean list, so a later
  change to it triggers a rerun (the package's audit test requires it).
- `man/check_wlf.Rd` (new), `man/format_wlf.Rd`.
- `tests/testthat/test-pd_dlw_clean.R`: four tests added.

Tests changed: **none**. Tests added: four.

Checks (run library plus `devtools::test()`, macOS):

- Baseline at `6a6bc5b…`, in a separate copy: 713 tests, 0 failed, 45
  errors, 5 skipped.
- With the change (working tree later committed as `13d264a…`): 717 tests,
  0 failed, 45 errors, 5 skipped. The 45 errors are the baseline's, by file
  and test name (set difference empty both ways). The four extra tests are
  the new ones. The 45 are in `test-m2-engine-authority.R` (39),
  `test-m2-one-survey-acquire-format.R` (5) and
  `test-dependency-manifest.R` (1).
- Mutation check: with the old `R/pd_dlw_clean.R` and the new tests, three
  of the four new tests fail (the fourth holds in both versions: a survey
  with an infinite value or no welfare at all is refused). File restored.
- Install: `tools/release-run/install-main.R pipdata`; receipt
  `pipdata 1.0.0 13d264ac13c6790ef891f0ff40a83fd2e35cace2`.

`devtools::document()` also wrote four help files of functions this change
does not touch (`dot-validate_clean_survey.Rd`, `pd_validate_clean_output.Rd`,
`dot-resolve_m2_one_survey_selection.Rd`,
`dot-acquire_and_validate_m2_one_survey.Rd`). They were removed and are not
in the commit: the package's help files are out of date for those four.

## Step 2. No-write check

`Rscript --vanilla tools/release-run/process-dry-run.R COL`, pipdata
`13d264a…` installed. Log: `process-dry-run-COL-20261209T173401Z.log` in
`kilo_temp/release-run-20261207/` on the temp share. Result: 49 OK, 3
"clean fails (recorded, run goes on)" with `gd_type_miss`
(`COL_1980`, `COL_1988`, `COL_1989` `ENH` GROUP), 0 that would stop the
run. Files saved: 0.

## Step 3. Second real run

`Rscript --no-init-file tools/release-run/run-release.R process COL --bootstrap`,
started once at 17:48:50 UTC, ended about 18:02:35 UTC, exit status 0. The
drive was not lost and the script did not start the stage again. Log:
`process-COL-20261209T174850Z.log` in the same folder.

Result line: "run=58d0a8121494cab421c4e73a7a227cba: partial (terminal)
selected=52, attempted=26, succeeded=22, failed=4, skipped=26, cached=0,
blocked=26, warnings=0, errors=4".

Every error:

| File | Error |
|---|---|
| `COL_1980_ENH_v01_M_v01_A_GMD_GROUP` | `gd_type_miss`: There is no gd_type variable |
| `COL_1988_ENH_v01_M_v01_A_GMD_GROUP` | `gd_type_miss`: There is no gd_type variable |
| `COL_1989_ENH_v01_M_v01_A_GMD_GROUP` | `gd_type_miss`: There is no gd_type variable |
| `COL_2011_GEIH_V04_M_V01_A_GMD_GPWG` | `pipdata_clean_receipt_invalid`: Clean artifact receipt was not verified. |

The first three were expected (plan F16). The fourth stopped the run.

Before the stage: PFW lists 30 Colombia surveys; 30 validated; 0 missing; 0
extra. 139 valid files were left out as older versions.

### Diagnosis (read only)

1. **The share refused a folder rename (plan F18).** R warning in the log:
   "Save failed for '…/surveys/COL_2011_GEIH_INC_GPWG.qs2': [EACCES] Failed
   to move '…/versions/snapshot-152dcbf6ed7' to
   '…/versions/c34f3c07c9023be0': permission denied". The installed stamp
   (`f25aa9db28d8e8cc2e247e6c178ea65872865624`) tries the move 5 times, 0.5
   seconds apart (`R/version_store.R:942-961` at that commit). The 65 saves
   before it in this run passed the same step (21 survey files, 22 of the
   shared list, 22 of the release inventory; counted in the log).
   Left behind in `…/surveys/COL_2011_GEIH_INC_GPWG.qs2/`: the main file
   and its record `stmeta/…stmeta.json` hold the new content (content hash
   `55b958cb4cb72111`, created 18:02:31 UTC, 10,287,132 bytes); `versions/`
   has no folder for it and has an empty folder `snapshot-152dcbf6ed7`. The
   August version `58f28f17889df19f` is intact and is what the shared list
   points to.
   stamp's fix for a half-finished save (pull request 25, open, head
   `8a84f27d547bbc26bbf168842000247cfde4efb4`, fix commit `4d06f4f`) is not
   an ancestor of the installed commit.
2. **One failed save stops the whole run (plan F19).** pipdata raises
   `pipdata_clean_receipt_invalid` (`R/pd_process_data.R:264-268`). That
   class is not in `.PD_CLEAN_RECOVERABLE_CLASSES`
   (`R/pipeline_stage_cores.R:130-134`), so the run ends and the 26 files
   after it are blocked. The stamp reason does not reach the run result.
3. **The shared list grew to 456 columns (plan F20).** In
   `pd_reconcile_inventory()` the join `retained <- old[add, on = "pip_id"]`
   (`R/reconcile_pip_inventory.R:41`) keeps the columns of both tables when
   the survey already has a row; `rbindlist(…, fill = TRUE)` (line 52) then
   gives them to every row. 19 columns per checkpoint: 15 named `i.…` and
   `pipeline_version`, `latest_version_id`, `file_path`, `Checksum`.
   Versions of `pip_master_inventory.qs2` (alias `pip_master`), read back:

   | Version | Written (UTC) | Rows | Columns |
   |---|---|---|---|
   | `eaa0f894ad5dfbf0` | 2026-08-07 23:19 | 4,148 | 38 |
   | `24756edb0a45dc4e` (first run) | 2026-12-09 16:16 | 4,148 | 38 |
   | `6b68d3f1bfa41e3e` (this run, 1st) | 17:49:42 | 4,148 | 57 |
   | `84750b06f87ad27e` (this run, 2nd) | 17:50:11 | 4,148 | 76 |
   | `f1bbbe4e393e4044` (this run, 22nd, newest) | 18:02:13 | 4,148 | 456 |

   The release inventory of `20261207_TEST` also has 4,148 rows and 456
   columns (newest version `1ea29f505ad2bc8e`). The run wrote 22 versions
   of each list. The file was introduced in pipdata `ed8e08d`; this task
   did not change it.
4. **State of the shared list rows (plan F21).** Newest against
   `24756edb0a45dc4e`: same `pip_id` set, no duplicate. 22 Colombia rows
   have a new `version_id_data` and an empty `version_id_metadata`:
   `COL_1991_ENH_INC_GROUP` (now `62ce3e174090ca15`, the version of the
   first run, reused), the four `ENH` HIST files of 1992 to 2000, the ten
   `ECH` files of 2001 to 2005, the six `GEIH` files of 2008 to 2010, and
   `COL_2011_GEIH_INC_ALL`. The other 25 Colombia rows keep their metadata
   version. Rows of other countries are equal in all 38 original columns
   except `latest_release_version_id` (one value for all rows, now
   `1ea29f505ad2bc8e`). `created_at_data` of the 22 rows still shows the
   August time.
5. **Manifest and lock are on this Mac (plan F22).** Folder
   `~/Library/Caches/org.R-project.R/R/pipdata/dependency-manifest/a58586a5827e06bd/`
   holds generations 20, 21 and 22; no `writer.lease` folder is left.
   Source: `R/zzz.R:4`, `R/dependency_manifest.R:1-4,53-66`.
6. Not written: no file in the price-adjusted store
   (`pip_repository/pip_deflated` lists no Colombia file); the metadata step
   did not start.

## Step 4. Comparison with published PIP

**NOT RUN.** No price-adjusted Colombia output exists. Prepared, not used:
the published Colombia rows from the public PIP service (26 national rows,
saved as `published-pip-COL-20261209.csv` in the same temp folder; the
service lists `20260922_2021_01_02_PROD` as its newest version). The
session's rule, set before any result: `COL_2023_GEIH_INC_GPWG`, weighted
mean of the 2021 PPP welfare column against the published `mean`; PASS when
the relative difference is 0.01% or less. Andres has not confirmed that
threshold.

## Changes in pipsystem (not committed)

- `tools/release-run/install-main.R`: pipdata override at `13d264a…`.
- `.cg-docs/plans/2026-12-08-m2-process-what-we-have.md`: D6 done, second
  run, F18 to F22, D7 to D9, Later, Gaps.
- This handoff.

Not touched and not from this session:
`.cg-docs/plans/2026-12-02-m2-colombia-test-release.md` had uncommitted
changes when the session started.

Other package checkouts read: stamp worktree
`/Users/acastanedaa/temp/pip-release-20261207/stamp` at
`8a84f27d547bbc26bbf168842000247cfde4efb4` (clean; the installed commit was
read with `git show`); wbpip `/Users/acastanedaa/Developer/pip/wbpip` at
`ae0d3937bc61b27fa4566e72a75c56e562ac7f88` (`R/md_clean_data.R`, the drop
step; uncommitted state not checked; the installed wbpip commit was not
compared).

## Evidence for Open items (proposals, not applied)

- F22: where pipdata's manifest and lock live. Today a per-machine cache
  folder. Proposal: Andres decides whether they belong in the release
  folder on the shared drive; relevant to the Mac, Windows and server
  order of work.
- F19 against `SYSTEM_DESIGN.md` section 9 ("Survey-level results do not
  depend on other surveys"): a failed save of one survey ends the run for
  the others. Proposal D9 in the plan.

## Decisions waiting for Andres

D7 (repair the shared list and fix the join), D8 (stamp: half-finished
save fix and a longer wait for the rename), D9 (a failed save does not
stop the run): see the plan. Then approval of a third real run.

## Gaps

- NOT RUN: the metadata and price-adjustment steps on any file; the clean
  step of the 26 files after `COL_2011_GEIH_INC_GPWG`; plan step 10.
- UNKNOWN: why the share refused the rename for one save out of 66.
- UNKNOWN: what a rerun does with the half-finished save on the installed
  stamp. On 2026-12-08 the same state made every later save of the file
  fail (handoff `20261208T190000Z-save-through-stamp-countries`); not tried
  today.
- UNKNOWN: whether any reader breaks on the 456-column lists. Not tested.
- The existing test that sends a missing welfare value through the clean
  step (`test-m2-one-survey-acquire-format.R:598`, Case A) needs an E:
  drive and is one of the 45 errors on the Mac. Its input also has an
  infinite value, so by reading it still expects a refusal; not executed.
- The full suite ran on the working tree that was then committed without
  further edits. It was not run again at the commit.
- `format_wgt()` still refuses any missing weight before the drop step.
- The body of pipdata pull request 47 does not mention D6 yet; the commit
  message does.
- ClickUp: comment `1700670000037334` (progress 14) posted on
  `1gar0bkpawp`; status left "in progress".
- The earlier handoff's `updated: 2026-12-09T19:00:00Z` is later than this
  session's clock; times here come from `date -u` and from stamp's
  records.
- 21 of the 22 files saved today got a new version on the Mac although the
  inputs are the August ones (plan F17); only `COL_1991_ENH_INC_GROUP` was
  skipped as unchanged. Numbers were not compared file by file.
- Earlier open items stand: questions 1, 3, 4, 5 of
  `notes/survey-data-flow.md` section 6; the PFW sentence in
  `SYSTEM_DESIGN.md` section 3.3; report-and-skip for surveys without PCE
  or CPI; reviews of pipdata 46 and 47 and stamp 25.
