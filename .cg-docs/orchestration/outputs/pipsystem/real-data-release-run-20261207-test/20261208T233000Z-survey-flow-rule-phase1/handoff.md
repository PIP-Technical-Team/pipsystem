---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261208T233000Z-survey-flow-rule-phase1
status: partial
updated: 2026-12-09T01:10:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 61fecdb696d899651a97a7cb8af46f84cda2cff8
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (approved 2026-12-08; phases 1 to 4 done, phase 5 steps 7 and 8 done, steps 9 and 10 NOT RUN)
next: Andres decides D5 (process only the newest version of each survey and module). The real `process COL` run waits for D5 and then for his approval of that run. He also answers the questions in notes/survey-data-flow.md, section 6, confirms the reworded PFW sentence, and reviews pipdata pull requests 46 and 47 and stamp 25.
---

# Release run 20261207_TEST: survey-flow rule, plan "Process what we have"

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261208T212000Z-validate-col-stamp-save-recovery`.

## Summary

Andres, in chat on 2026-12-08: "Plan approved. D1 yes, D2 yes, D3 yes, D4
yes." In the same message he explained how survey data arrive and how PFW
relates to releases, and asked that it be written in the reference files as
the session understands it, with questions.

His statements, in short (the session's written understanding is
`notes/survey-data-flow.md`):

1. DLW is a collection of folders, one per country; each survey has a raw
   file and a GMD file; GMD has modules (GPWG, ALL, BIN from the Luxembourg
   Income Study, HIST, GROUP) and each module has versions.
2. A new survey, or a new version of one, is noticed by the first part of
   the system and is then processed and at least saved, whether or not PFW
   lists it. If PFW does not list it, the user is told before processing
   begins.
3. PFW is the source of truth for what one release makes available. A
   survey can be in one release and out of the next and stays saved; a
   survey can have different versions in two releases; an unchanged survey
   is used with the same version in both. The system must know which version
   belongs to which release.
4. All of this is recorded in the inventory and log files.

Result of this run: the rule is recorded; pipdata can plan the processing
stage for Colombia alone on real data (it could not before); a completeness
report against PFW exists. The real `process COL` run was **not** started:
the read-only preview shows it would clean every validated version of each
survey, and several versions would write the same output (Gaps, D5).

## Changes

pipsystem, branch `feat/release-run-20261207` (not pushed), commits
`e3a6c49180b21e81be1446a923e7f675aaff3a8b`,
`874d04469dc78a3676478ee5e890576ac212e5c5` and
`61fecdb696d899651a97a7cb8af46f84cda2cff8` (this handoff is committed after
them):

- `SYSTEM_DESIGN.md`:
  - section 2: DLW row extended; rows "Inventory" and "Release inventory";
  - section 3.1: new Decided "How survey data arrive" and "Arrival starts
    processing"; new Open "What 'processed' covers for a survey PFW does not
    list";
  - section 3.3: **an existing Decided sentence reworded**, PFW role 1. Old:
    "It decides which surveys exist in the system. A new row adds a survey.
    An exclusion removes one." New: it decides which surveys are part of a
    release, and does not decide what is downloaded, processed or stored.
    The old text is kept in a note under the item. Basis: statement 3 above
    and his request to write the explanation into the reference files;
    reported to him in chat; **his confirmation is still pending**;
  - section 8: new Decided "Surveys across releases" and "Inventories and
    logs hold the record";
  - section 9: new Decided "Work with what is available" and "Completeness
    is reported, not enforced";
  - section 14, Gaps: the pipdata contradictions, their status on the
    branch, and the three points still open.
- New `notes/survey-data-flow.md`: the explanation in detail, the inventory
  and log files found, where the code differs (five rows), five questions.
- `.cg-docs/plans/2026-12-08-m2-process-what-we-have.md`: phases marked,
  findings F8 to F10, new decision D5, Later and Gaps updated.
- `tools/release-run/run-release.R`: `process` passes the country codes and
  `--bootstrap` to `pd_run_pipeline()` and prints the completeness report
  before and after the stage.
- `tools/release-run/install-main.R`: pipdata override
  `be00250fd8009379408756d0db8e20911a98f165` (third pipsystem commit of this
  run; see `head`).

pipdata, worktree `/Users/acastanedaa/temp/pip-release-20261207/pipdata`,
branch `feat/process-what-we-have` (pushed), stacked on pull request 46
(`202e17c5cbdb9aeb1fe1fdb45b5fe6dd45c1d5e8`); pull request
https://github.com/PIP-Technical-Team/pipdata/pull/47 (base
`fix/validation-report-real-data`):

- `76518dc0aea74ccb0436321b58505c7966349b4b`: `pd_dependency_context()`
  takes release and identity from `pipfun::get_wrk_release()` when the two
  options are not set; `pd_run_pipeline()` registers the `pip_deflated` and
  `piplog` stores when missing (`.pd_register_pipeline_stores()`).
- `f64e858ef607f613defe3f612c4d40c5c0c16752`: no stop on a survey that is in
  the master inventory and not validated now. `pd_surveys_not_validated()`
  replaces `pd_assert_no_removed_surveys()`; `pd_scope_plan()` and
  `scope_surveys` limit the work list to the surveys validated now; the run
  result carries a warning record (code `pipdata_surveys_not_validated`);
  `pd_run_pipeline(countries = NULL)`; `pd_change_report()` scoped the same
  way.
- `5e01ba366e1fafe360419a7ee5cf21cc2461c6d8`: the planning computes facts
  for the surveys in scope only (the snapshot carries `scope_surveys`).
- `fbc4e66c74522df5c5bdb897febae3530d401d28`: new exported
  `pd_completeness_report()`.
- `be00250fd8009379408756d0db8e20911a98f165`: the frozen export list in
  `test-dependency-api-contract.R` gains the new function.

Tests changed on purpose in pipdata:

- The three tests that required the stop
  (`tests/testthat/test-pd-run-pipeline.R`,
  `tests/testthat/test-dependency-execution.R`,
  `tests/testthat/test-pd-change-report.R`) now require no stop, a report,
  and no work planned for that survey (D2, approved in chat).
- Three frozen-signature tests of `pd_run_pipeline()` gain `countries`
  (`test-pd-run-pipeline.R`, two in `test-dependency-api-contract.R`). The
  new argument is step 5 of the approved plan; the test change was not
  named in D2 and is reported here.
- The frozen export list (`test-dependency-api-contract.R`, "V14 export and
  S3 registration delta is exact") gains `pd_completeness_report`. The new
  function is step 7 of the approved plan; the test change was not named
  in a decision and is reported here. The list stays exact.

Run library: pipdata `be00250fd8009379408756d0db8e20911a98f165`; the others
unchanged (stamp `f25aa9db…`, dlw `5315636…`, pipaux `aa712fbc…`, pipfun
`a5b8ca6…`, pipload `4ef0d90…`).

Nothing was written to the shared pipeline folder in this run. The preview
scripts called `stamp::st_init()` for the aliases `pip_deflated` and
`piplog` on their existing roots, as the validation stage already does.

## Checks run

- pipdata tests, run library plus `devtools::test()`, macOS:
  - full suite on the working copy that became `f64e858…`: 701 tests, 0
    failed, 45 errors, 5 skipped. Baseline, a clean worktree at `76518dc…`:
    698 tests, 0 failed, 45 errors, 5 skipped. The 45 are the same tests by
    name (compared with `diff`).
  - full suite at `fbc4e66…`: 708 tests, 1 failed, 45 errors, 5 skipped. The
    45 errors are the baseline's, by name. The failure was new: "V14 export
    and S3 registration delta is exact" (`test-dependency-api-contract.R`),
    which lists every exported function; `pd_completeness_report()` is a
    new export. Fixed in `be00250…` by adding it to that list. At
    `be00250…` the files `dependency-api-contract|completeness` were run
    again: 12 tests, 0 failed, 0 errors. The full suite was not run again
    (only that test file changed).
  - related files at the working copy that became `fbc4e66…`
    (`pd-run-pipeline|dependency-execution|pd-change-report|completeness|dependency-plan|dependency-api`):
    72 tests, 0 failed, 0 errors.
  - mutation checks by hand: with the scope switched off in
    `pd_assert_bootstrap()`, four new tests fail; with it switched off in
    `pd_snapshot_current()`, the test "a survey outside the scope that
    cannot match its inputs does not stop the run" errors. Both files were
    restored from a copy.
  - one pre-existing error seen in a subset run on both versions:
    `test-dependency-manifest.R`, "offline recovery requires demonstrated
    same-host owner death".
- Real data, read only, release `20261207_TEST`, pipdata `fbc4e66…`
  installed (scratch scripts `process-preview-3.R`, `versions-look.R`,
  `input-state-diagnose.R`):
  - `pipdata:::pd_dependency_context()`: "20261207 TEST" with no option set
    by hand. The dependency manifest of the release is absent.
  - `pd_completeness_report()`, Colombia: PFW lists 30 surveys, 30
    validated, 0 missing, 0 extra. All countries: 2,527 listed, 30
    validated. PFW has 2,542 rows, all with `inpovcal == 1`.
  - `pd_change_report()` with the Colombia rows of the validated list and
    the full master inventory: built in 10 seconds; 191 clean (rebuild), 47
    metadata and 47 deflate (refresh), reason `unknown_provenance`, Colombia
    only. `pd_assert_bootstrap()` on it: "Unknown legacy provenance requires
    bootstrap = TRUE."
  - Before commit `5e01ba3…` the same call stopped with "Missing exact pce
    projection." (class `pipdata_dependency_input_missing`).
  - Versions: 191 validated Colombia files, 52 groups of country, year,
    survey and module, with 1 to 7 versions each (10, 6, 7, 8, 14, 3 and 4
    groups). 52 distinct expected output names; 42 of them expected from
    more than one file (example `COL_2001_ECH_INC_ALL` from
    `COL_2001_ECH_V01_M_V06_A_GMD_ALL` and
    `COL_2001_ECH_v01_M_v05_A_GMD_ALL`). The master inventory has 47
    Colombia rows; all 47 are the newest validated version; 47 of the 52
    output names are already in it.
  - April validated list (`dlw_metadata/20260401_TEST/gmd_valid_inv`):
    10,533 rows, 4,511 groups, 189 Colombia rows in 50 groups.
  - Input match per master row: 4,148 rows have a clean version recorded;
    metadata step with five measures: 349 "Missing exact pce projection", 5
    "Missing exact cpi projection", 3,794 ok; with CPI, PPP and population
    only: 5 and 4,143; 60 countries have a failing row; Colombia 47 of 47
    ok; the 191 validated files all ok at the clean step.
- `Rscript --no-init-file tools/pipsys/pipsys.R check-doc SYSTEM_DESIGN.md`:
  53 problems listed. 49 are listed for the version before this plan
  (`b354d4f…`): one "no ## Gaps section" and citations of package files,
  which the tool looks for inside pipsystem. 4 are new citations of the same
  kind. **Correction:** this handoff and the plan said earlier "no problems
  reported"; that was wrong (only the end of the output had been read).
- NOT RUN: stage `process` on real data; the comparison of one Colombia
  number with published PIP (depends on it); anything on Windows or the
  server.

## Gaps

Decision that blocks the real run:

- **D5.** The processing route cleans every validated version of a survey.
  The output name (`pip_id`) does not carry the version, so several versions
  write the same output; which one ends up stored depends on processing
  order. The older route kept the newest (`last_ver_inv()`,
  `R/utils.R:335-366`, called in `R/valid_dlw_load.R:123,593`). Proposed:
  the processing stage keeps the newest version of each survey and module.
  Not applied: the plan lists the version rule as out of scope, and it is
  Question 2 for Andres.

Evidence for Open items, proposed and not applied:

- Section 3.1, Open "What 'processed' covers…": download and validation do
  not consult PFW; cleaning requires a PFW row (`R/get_country_pfw.R:88-105`).
  Proposal in Question 1.
- Section 8, "Inventories and logs hold the record": the release inventory
  is written as a full copy of the master inventory at every checkpoint
  (`R/dependency_manifest.R`, `pd_finalize_checkpoint()` and
  `pd_release_inventory_candidate()`), and the column
  `latest_release_version_id` of the master inventory gets one value on
  every row. It does not record which surveys belong to the release.
  Question 5.

Later (not done, by the Minimal first rule):

- A survey in scope that cannot match PCE or CPI stops the plan. Needed
  before a run for all countries: report and skip.
- `pd_snapshot_current()` asks for GDP and PCE at the metadata step although
  `pd_run_pipeline()` passes `metadata_measures = c("cpi", "ppp", "pop")`.
- Calling the completeness report from inside `pd_run_pipeline()`; saving
  its table in the release folder; comparing also by welfare type.
- `devtools::document()` in pipdata writes four help files that are not in
  Git (`man/dot-acquire_and_validate_m2_one_survey.Rd` and three more);
  they were removed again each time and are not part of the commits.

Questions for Andres: `notes/survey-data-flow.md`, section 6 (five), and the
confirmation of the reworded PFW sentence.

Open from earlier handoffs: stamp pull request 25; pipdata pull request 46;
dlw 28; the Codecov token (ClickUp `1gar0bkpd4t`); the 32 files without a
datalibweb subscription; pipaux 121, 122, 123; pushing pipsystem
`feat/release-run-20261207`; the uncommitted Kilo plan
`.cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not touched).

UNKNOWN: whether anything stops the stage once it writes; what the
inventory reconciliation does when two versions give the same output name;
whether PCE is expected to be missing for the 349 rows; whether the April
release inventory was filtered by PFW; what the logs under
`pip_repository/pip_logs` record.
