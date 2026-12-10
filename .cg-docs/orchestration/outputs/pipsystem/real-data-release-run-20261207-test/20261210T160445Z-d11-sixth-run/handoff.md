---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261210T160445Z-d11-sixth-run
status: partial
updated: 2026-12-10T16:40:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 61cb4ff08053cbf63e245b49381eb25675c011fa (before the commit that holds this handoff)
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (phase 5: D11 DONE, step 9 PARTIAL on the sixth run, step 10 PASS on the sixth run's file)
next: Andres approves or declines a seventh real run for the same one survey (F28 is fixed and installed). Then all of Colombia.
---

# Release run 20261207_TEST: D11, the sixth real run, the comparison

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261210T145352Z-one-survey-fifth-run`. Only what is new is here.

## Summary

Andres, in chat on 2026-12-10, on D11: 2005 is one of the PPP years and its
PPP values are not well organized, "So we will use only 2011, 2017, 2021,
and any other PPP round we have in the future. We could create a hard-coded
rule that excludes 2005 altogether." He asked to keep on the record the
case of a year with CPI for some countries and not for others, and: "start
the sixth real run: approved, same survey."

1. D11 done in pipdata: the 2005 round is left out of every survey's CPI
   and PPP values. The metadata check is unchanged.
2. Sixth real run, started once: **PARTIAL**. Clean passed. The metadata
   step passed and saved (first time). The price step computed and saved
   its file (first time), then its checkpoint failed (F28). Not run again.
3. Step 10, comparison with published PIP, on the file the run saved:
   **PASS**, -0.008567% (rule: 0.01% or less).
4. F28 fixed in pipdata, tested, pushed, installed. Not yet shown by a run.

## Repositories

| Repo | Path | Branch | Full SHA | Uncommitted |
|---|---|---|---|---|
| pipsystem | `/Users/acastanedaa/Developer/pip/pipsystem` | `feat/release-run-20261207` | start `0c4b6a6d922bd5eca0f98c02e59141c2de7322b1`; run at `61cb4ff08053cbf63e245b49381eb25675c011fa` | `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not mine, not used, not committed) |
| pipdata (run checkout) | `/Users/acastanedaa/temp/pip-release-20261207/pipdata` | `feat/process-what-we-have` | start `a2328c84b35d29f8cddbad97684c430873535c4c`; run at `22bccf9b5add1c26e223b7161aeb2b73e8a17e7a`; now `a01cb960474afce53a9de877b9b3cb560b7f53c0` (equal to its remote branch) | none |
| stamp (run checkout) | `/Users/acastanedaa/temp/pip-release-20261207/stamp` | not re-read | `df67ba4b5a8ce37990a14acd008fbdbad62e1c97` (from the earlier handoff) | not re-read |

Installed pipdata, install receipts: `22bccf9…` for the run, `a01cb96…` now.

## D11

pipdata `22bccf9…`: `filter_aux_data()` (`R/pd_aux_attr.R:135-172`) drops
`cpi_year` and `ppp_year` 2005. Both builders of a survey's values go
through that function (`add_attr()`, `R/pd_aux_attr.R:92`;
`pd_aux_component_projection()`, `R/dependency_inputs.R:354`).

- New test `tests/testthat/test-pd-aux-attr.R`: 1 test, 2 expectations, pass.
- Changed expectation: `test-one-survey-upstream-acceptance.R`, the stored
  metadata loses `2005_national` and `ppp_2005_01_01_national`. That file
  needs the Windows E: drive: 4 of 4 tests skipped on the Mac. NOT RUN.
- Touched and neighbouring files run: `test-dependency-inputs.R` 14 tests,
  `test-pd-metadata-refresh.R` 13 tests, 0 failed, 0 errors.
- Read only on real data (`diagnose-metadata-one-survey-20261210T160423Z.log`):
  CPI 3 values (2011, 2017, 2021), PPP 8 values, none missing.

I read "exclude 2005 altogether" as: in pipdata, for CPI and PPP. The
auxiliary files still hold 2005 rows.

## Sixth real run

`Rscript --no-init-file tools/release-run/run-release.R process COL --bootstrap --survey=COL_2023_GEIH_V01_M_V02_A_GMD_GPWG`
Log `process-COL-one-survey-20261210T160445Z.log` (temp share folder
`kilo_temp/release-run-20261207/`). 16:04:45 to 16:06:16 UTC, exit 0.

Result: "run=61dae48537fb8408225815db1cf9dcc2: partial (terminal)
selected=3, attempted=3, succeeded=2, failed=1, skipped=0, cached=0,
blocked=0, warnings=1, errors=1".

Errors, all of them (one):

- `deflate (run): pipdata_checkpoint_provenance_error: Checkpoint
  clean_data does not match its committed receipt.`

Warnings (one): `clean (run): pipdata_surveys_not_validated: 48 survey(s)
processed before are not validated now. …` Expected with one survey.

What it wrote (4 "Saved" lines, 3 "Skip save" lines; no "EACCES", no
"permission denied"):

| What | Version |
|---|---|
| Metadata of `COL_2023_GEIH_INC_GPWG` (`pip_meta`) | `c17b8c00e86f14fa` |
| Release inventory | `720a620a50164566` |
| Shared survey list | `847eeaccd543bedb` |
| Price-adjusted file (`pip_deflated`) | `2e1eef30d308b4e2` |

Before and after (`probe-row-before-20261210T160440Z.log`,
`probe-row-after-20261210T160638Z.log`): the shared list has 4,150 rows; 38
columns before, 41 after (`version_id_deflated`, `content_hash_deflated`,
`deflated` added, empty). The survey's row now has metadata version
`c17b8c00e86f14fa`; its price-adjusted version is empty. Colombia rows with
a metadata version: 1 of 49. Earlier versions of both lists are kept.
pipdata's build record on this Mac is at generation 123.

## Comparison with published PIP (step 10)

`compare-published-COL.R`, log `compare-published-COL-20261210T160705Z.log`.
File `COL_2023_GEIH_INC_GPWG`, version `2e1eef30d308b4e2`, 812,752 rows,
column `welfare_ppp_2021_01_02`: mean 18.9798266653, published
18.9814528689, relative difference -0.008567%. **PASS** (rule: 0.01% or
less). `COL_2023_GEIH_INC_ALL`: NOT RUN, no price-adjusted version.

Two notes. The version was taken as the newest in the price-adjusted store,
because the shared list does not record it (F28). A first try stopped
(log `…160652Z`): the script expected one 2021 column and the file has two
(`2021_01_01`, `2021_01_02`); it now names the column of the published
version, `2021_01_02`. The rule is unchanged.

The file has welfare columns for 2011 (4), 2017 (2) and 2021 (2), none
for 2005.

## Diagnosis and fix (F28)

`pd_execute_deflate()` returned `data_version_id` and `metadata_version_id`
without `data_hash` and `metadata_hash` (`R/pd_deflate_pipeline.R:555-559`
at `22bccf9…`). `pd_assert_checkpoint_provenance()` takes the hash from the
result and refuses when it is missing (`R/dependency_manifest.R:395-404`;
in the code since `d302b42`, 2026-08-31). Read after the run
(`diagnose-checkpoint-one-survey-20261210T160735Z.log`): the build record
and the shared list agree on the cleaned file (`8682cf8f1f999284`,
`8557c92f3dc5cb2a`) and on the metadata, so only the worker's answer was
short. The test stand-in returns the hashes
(`tests/testthat/helper-dependency-fixtures.R:601-611`), so tests passed.

Fix: pipdata `a01cb96…`, pushed. The worker returns both hashes
(`R/pd_deflate_pipeline.R:555-565`). Check: `test-pd-deflate-pipeline.R`,
12 tests, 0 failed, with four new expectations on the real worker's answer.
`test-dependency-manifest.R`: 10 tests, 0 failed, 1 error ("offline
recovery requires demonstrated same-host owner death"), a known Mac error
(handoff `20261208T233000Z-survey-flow-rule-phase1`, line 161).

F28 was not among Andres's decisions. It is a plain fault on the same
branch, fixed under "when a step fails, fix it within the task". No run
was started after it.

## Changes

pipdata, `feat/process-what-we-have` (pull request 47), pushed:
- `22bccf9…` D11: `R/pd_aux_attr.R`, `man/filter_aux_data.Rd`, new
  `tests/testthat/test-pd-aux-attr.R`, `test-one-survey-upstream-acceptance.R`.
- `a01cb96…` F28: `R/pd_deflate_pipeline.R`, `test-pd-deflate-pipeline.R`.

pipsystem, local commits, not pushed:
- `tools/release-run/install-main.R`: pipdata at `22bccf9…` (`61cb4ff…`),
  then `a01cb96…`.
- Plan: sixth run, D11 decided, F28, Later, Gaps.

Temp share, `kilo_temp/release-run-20261207/` (not in Git): new read-only
`diagnose-checkpoint-one-survey.R`; `compare-published-COL.R` column fix;
logs named above.

## On the record (asked by Andres)

A PPP round that is kept may have CPI values for some countries and not
for others. Not seen in this release: base years 2011, 2017 and 2021 have
no missing value in the CPI file (`diagnose-cpi-missing-20261210T145556Z.log`).
Today the metadata check refuses a survey with a missing value and lists
it as that survey's error (as in the fifth run). What should happen then
is not decided. Written in the plan under "Later".

## Evidence for Open items (proposals, not applied)

- F28 is the second fault hidden by a test stand-in that answers
  differently from the real function (after F26). Proposal for the design's
  testing rule (Open): a stand-in for a worker is built from the real
  worker's answer, or one test sends the real worker's answer through its
  checkpoint.
- The price step adds its three columns to the shared list. Belongs to
  Question 5 of `notes/survey-data-flow.md` (what the list holds).

## Gaps

- NOT RUN: the price step's checkpoint past its check. F28's fix is shown
  by a unit test only.
- Version `2e1eef30d308b4e2` of the price-adjusted file is in its store and
  in no list. UNKNOWN what a seventh run does with it (reuse or new).
- The changed expectation of the upstream acceptance test was not executed
  (Windows only).
- UNKNOWN: why the mean is 0.0086% below the published one. Close to the
  0.01% limit; other surveys may fall outside it.
- Only one survey went through metadata and price adjustment. The other 48
  Colombia files have not.
- Pull request 47's body does not mention D11 or F28.
- stamp's installed version was not re-read today.
- The full pipdata suite was not run (rule of the task: touched files only).
- The plan is longer than two pages.
- Temp share folder `kilo_temp/release-run-20261207/`: keep until the
  release run is closed.
- ClickUp: comment "Progress 18" posted on `1gar0bkpawp` (id
  `1700670000039930`, marker `progress-18`); status left "in progress".
