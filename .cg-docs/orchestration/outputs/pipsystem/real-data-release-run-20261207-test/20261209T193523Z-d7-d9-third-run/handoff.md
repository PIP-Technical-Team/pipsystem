---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261209T193523Z-d7-d9-third-run
status: partial
updated: 2026-12-09T21:20:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 6133e7998ce5aac49ac395588b08ccf5e0f3507f (the commit that holds this run's plan and install script)
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (phase 5: D7 to D9 DONE, step 9 PARTIAL on the third run, step 10 NOT RUN)
next: Andres decides D10 (one-off save of the welfare type of two rows) and approves or declines a fourth real run. Then the run and step 10.
---

# Release run 20261207_TEST: D7, D8, D9 and the third real run

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261209T172821Z-d6-second-run`.

## Summary

Andres, in chat on 2026-12-09: "D7 yes, D8 yes, D9 yes. Third real run:
approved once, after the fixes pass. Also, commit pipsystem".

1. D7, D8 and D9 are done, tested, pushed and installed.
2. The two lists were saved once without the 418 junk columns (D7).
3. The no-write check first failed on an older fault (F23). Fixed; then 49
   pass, 3 refused, as expected.
4. The third real run was started once and ended **PARTIAL**: the clean step
   finished for all 49 files; the metadata and price-adjustment steps did
   not start (F24). It was not run again.
5. The comparison with published PIP is **NOT RUN**: the price-adjusted
   store is empty.
6. F24 is fixed in code. Two rows already saved need a one-off save (D10).

## Package changes

stamp, worktree `/Users/acastanedaa/temp/pip-release-20261207/stamp`,
clean before and after:

- New branch `fix/snapshot-move-longer-wait` from `origin/master`
  (`61fe119`): `f52636fdb534d4141917861e9505464781e52cdd`.
  `.st_move_with_retry()` tries 10 times, pause doubling from 0.5 to 8
  seconds (about 47 seconds); one test added. Pushed. No pull request, no
  NEWS line.
- `run/release-20261207-test`: from `f25aa9db28d8e8cc2e247e6c178ea65872865624`
  to `df67ba4b5a8ce37990a14acd008fbdbad62e1c97` = merge of
  `origin/fix/save-failure-recovery` (pull request 25, `8a84f27…`, which
  brings master) and of the branch above. Pushed. Full suite on it: 414
  tests, 0 failed, 0 errors.

pipdata, worktree `/Users/acastanedaa/temp/pip-release-20261207/pipdata`,
branch `feat/process-what-we-have` (pull request 47), clean before and
after, from `13d264ac13c6790ef891f0ff40a83fd2e35cace2`:

| Commit | What |
|---|---|
| `efe644d2` | D7: `pd_reconcile_inventory()` joins on the key only and keeps the list's columns. Two tests added. |
| `eb60d7637ec47c0bb764be23acef367e222faf6f` | D9: `pipdata_clean_receipt_invalid` is recoverable; a failed metadata save becomes a failure of that survey; `pd_save_receipt()` keeps stamp's reason. Four tests added. One existing test changed (below). |
| `278e0b323527577a7a153ae1272aa396dc2bf618` | F23: `pd_snapshot_facts()` picks rows by position and leaves no index on the snapshot's fingerprint table. One test added. |
| `bea6cb8a5aded4f9144f0fc9a9302b3f92c10d4e` | F24: a survey new to the list gets `welfare_type` from the fourth part of its output name. Two tests added. |

All pushed. The existing test changed: `V10 crash restart matrix preserves
authority and converges` (`tests/testthat/test-pd-run-pipeline.R`). For the
fault point `after_artifact_write` it expects the reason `entity_failed`,
before `fatal_uncommitted`. The run in that test still ends terminal
(`pipdata_dependency_snapshot_stale`, the store holds a file the run did not
record); every other expectation of the test is unchanged.

F23 and F24 were not among Andres's three decisions. They are plain faults
on the same branch, each with a test; they were fixed under "when a step
fails, fix it within the task".

## Checks run

- pipdata full suite, run library, by test name against the suite at
  `13d264a…` (717 tests, 0 failed, 45 errors, 5 skipped):
  - working tree of D7 and D9 before the label change: 723 tests, 1 failed
    (the V10 test above), the same 45 errors.
  - after the label change: `test-pd-run-pipeline.R` alone, 23 tests, 0
    failed. The full suite was not rerun at `eb60d76…`.
  - `278e0b3…` (working tree before commit): 724 tests, 0 failed, same 45.
  - `bea6cb8…` (working tree before commit): 726 tests, 0 failed, same 45.
- Mutation checks (R changes reverted, tests kept, then restored): the six
  tests of D7 and D9 fail on the old code; the F23 test fails; of the two
  F24 tests both fail.
- Install receipt: stamp `0.1.1.9000 df67ba4…`; pipdata `1.0.0 bea6cb8…`
  (the third run used `278e0b3…`).

## D7, second half: the two lists

Script `repair-lists-20261209.R`, log `repair-lists-20261209T193418Z.log`
(temp share, folder `kilo_temp/release-run-20261207/`). Read-only pass
first: 418 columns to drop (414 named `i.*`; `pipeline_version`,
`latest_version_id`, `file_path`, `Checksum`), no column changes type, the
release list equals the shared list in the 38 columns.

Saved with pipdata's own `pd_save_receipt()`: release inventory
`3efd9a4728bf2fb7`, shared list `21a6c62919b112bb`, both 4,148 rows and 38
columns. Read back: equal to what was saved; the 37 columns other than
`latest_release_version_id` equal the 456-column version
`f1bbbe4e393e4044`. Earlier versions are kept.

## No-write check

`Rscript --vanilla tools/release-run/process-dry-run.R COL`

- pipdata `eb60d76…` (log `process-dry-run-COL-20261209T193440Z.log`): 3
  refused (`gd_type_miss`), 49 "clean fails hard (would stop the run):
  pipdata_dependency_snapshot_stale The execution context or code
  fingerprint changed." Files saved: 0. Cause: F23 (plan). The run was not
  started.
- pipdata `278e0b3…` (log `process-dry-run-COL-20261209T194402Z.log`): 49
  OK, 3 refused, 0 that would stop the run. Files saved: 0.

## Third real run

`Rscript --no-init-file tools/release-run/run-release.R process COL --bootstrap`
Log: `process-COL-20261209T200009Z.log` (same folder). 20:00:09 to 20:31:37
UTC, exit 0, drive not lost, no restart.

Result: "run=0d5d54bf6e316ced61874fab15a793ef: partial (terminal)
selected=52, attempted=52, succeeded=49, failed=3, skipped=0, cached=0,
blocked=0, warnings=0, errors=4".

Errors, all four:

- `metadata (run): pipdata_dependency_input_missing: Dependency keys must be
  nonmissing scalar values.`
- `clean COL_1980_ENH_v01_M_v01_A_GMD_GROUP: gd_type_miss: There is no
  gd_type variable`
- `clean COL_1988_ENH_v01_M_v01_A_GMD_GROUP: gd_type_miss: …`
- `clean COL_1989_ENH_v01_M_v01_A_GMD_GROUP: gd_type_miss: …`

What it wrote (log and read-only checks):

- Surveys store: 27 new versions (log, "Saved"); 22 saves skipped as
  unchanged. `COL_2011_GEIH_INC_GPWG`: version `2dd4c4a1d92773e3`, content
  hash `55b958cb4cb72111` (the content the second run left half-saved); the
  shared list points to it.
- Shared list and release inventory: 27 new versions each. Now 4,150 rows
  and 38 columns, no `i.*` column; shared list `d1326695fed16ebe`, release
  inventory `5fc1c62dc39ad850`. Two new rows: `COL_2024_GEIH_INC_ALL`,
  `COL_2024_GEIH_INC_GPWG`.
- Colombia: 49 rows, 49 with a data version, 0 with a metadata version, 0
  price-adjusted. Other countries: 4,101 rows.
- Metadata store: nothing from this run. Price-adjusted store: 0 entries.
- Manifest (this Mac's cache): generations 69 to 71 present; no lock left.
- The log has no "EACCES" and no "permission denied".

## Diagnosis (read only)

F24 in the plan. The two new rows have no `welfare_type`. The read-only
planning (`pd_prepare_execution_locked()`, no lock, nothing saved) fails
with the run's message on the list as it is, and passes with the welfare
type of the two rows filled in memory: clean 49 rebuild and 3 create,
metadata 49 refresh, price adjustment 49 refresh. The 49 clean steps have
the reason `output_drift` (F25, cause UNKNOWN).

## Step 10. Comparison with published PIP

**NOT RUN.** Rule set before any result: `COL_2023_GEIH_INC_GPWG`, weighted
mean of the 2021 PPP welfare column against the published `mean`
(18.981452868896, `20260922_2021_01_02_PROD`, file
`published-pip-COL-20261209.csv`); PASS at a relative difference of 0.01%
or less. Script ready, not run: `compare-published-COL.R` (temp share).

## Changes in pipsystem

- `tools/release-run/install-main.R`: stamp at `df67ba4…`, pipdata at
  `bea6cb8…`, comments.
- Plan: D7 to D9 done, third run, F23 to F25, D10, Later, Gaps.
- `GLOSSARY.md` (not in Git): "Run branch".
- Commit `bcd18efb6baef77f9f4d7c38b6d803fdcdf5835c` (asked by Andres): the
  second run's plan, handoff and install script.
  `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md` has older
  uncommitted changes that are not from these runs; left out.

## Evidence for Open items (proposals, not applied)

- F24 and F10: what the shared list and the release inventory should hold
  for a survey, and who writes each field (Question 5 of
  `notes/survey-data-flow.md`). The clean checkpoint writes the data
  version and hash and the validation row's fields; it does not write
  `path_data`, `size_bytes_data`, `created_at_data`, the recode version,
  the auxiliary hashes or the `*_dlw` fields.
- F22 stands (manifest and lock on one machine).

## Decisions waiting for Andres

- D10 (plan): one-off save of `welfare_type` "INC" for the two 2024 rows.
- A fourth real run.

## Gaps

- NOT RUN: the metadata and price-adjustment steps on any file; step 10.
- UNKNOWN: what those two steps do when they write from the Mac.
- UNKNOWN: cause of F25 (every file cleaned again in every run).
- UNKNOWN: why the share refused one rename in the second run; whether the
  longer wait was needed in the third run.
- D9 was not exercised by a real failed save.
- The full pipdata suite was not rerun at `eb60d76…` after the label change.
- Pull request 47's body does not mention D6, D7, D9, F23 or F24.
- stamp `fix/snapshot-move-longer-wait` has no pull request.
- The empty folder `versions/snapshot-152dcbf6ed7` of
  `COL_2011_GEIH_INC_GPWG` is still in the surveys store.
- Temp share folder `kilo_temp/release-run-20261207/` holds this run's
  logs and scripts; keep until the release run is closed.
- ClickUp: comment "Progress 15" posted on `1gar0bkpawp` (id
  `1700670000038214`, marker `progress-15`); status left "in progress".
