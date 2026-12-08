---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261208T212000Z-validate-col-stamp-save-recovery
status: partial
updated: 2026-12-08T23:10:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 1336402f6d6604e3dc164ff8a9fa66c33e4870e9
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (proposed, not approved)
next: Andres approves or corrects the plan and its four decisions (D1 to D4); the session then starts Phase 1. He also reviews stamp pull request 25 and pipdata pull request 46.
---

# Release run 20261207_TEST: Colombia validation, stamp save recovery

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261208T190000Z-save-through-stamp-countries`.

## Summary

Andres, in chat on 2026-12-08: "I review and merge pipdata 45, and stamp 22,
23, 19 and 20, in that order. However, I merged with many test-coverage
failed tests. Is that ok? Run the Colombia validation. Yes, fix the two stamp
save problems on a new branch from master."

1. **Merges verified on GitHub.** pipdata 45 and stamp 22, 23, 19, 20 are
   merged (Changes).
2. **The red coverage checks are not test failures** (Checks run). On pull
   requests 19, 20 and 23 the check ran before 22 was merged and failed on the
   one test 22 fixes. On `master` after the merges all tests pass and the
   check fails only at the Codecov upload, which is refused without a token.
3. **stamp pull request 25** fixes the two save defects of the previous
   handoff and makes the coverage check fail on an upload error only when a
   token is set.
4. **Colombia validation, run 1: FAIL.** 190 of 191 files valid, 0 invalid,
   1 failed, and then pipdata refused to save the report, so nothing was
   recorded. Both causes are defects in pipdata's validation engine, fixed in
   pipdata pull request 46. **Run 2**, with that fix: **PASS.** 191 of 191
   files valid; the report and the validated list are saved and read back
   (Checks run).
5. **The processing stage cannot run yet**, for two verified reasons and
   one possible one (Gaps, decision 1). It was not run.
   - `pd_run_pipeline()` stops when the validated list lacks a survey that
     the shared master inventory holds. That inventory holds 4,122 surveys of
     171 countries; pipdata's own change report names 4,075 as removed.
   - pipdata reads the release from the options `pipfun.working_release` and
     `pipfun.identity`; pipfun does not set them.

6. **Plan written, not started.** Andres chose option A and added a rule in
   chat: process what is available; report missing and extra surveys against
   PFW at the end; never stop because of them. The plan
   `.cg-docs/plans/2026-12-08-m2-process-what-we-have.md` follows it. It
   proposes a new Decided text for `SYSTEM_DESIGN.md`, section 9 (D1), and a
   change to three pipdata tests that today require the stop (D2). Neither is
   applied.

## Changes

- GitHub, merged by Andres on 2026-12-08 (read with `gh pr view`):
  - pipdata 45 at 21:15:56Z; `PROD` =
    `c00002713a065cc8085388f004aa6b169fc9b872`. Its tree
    (`dcfe4c56c1558875865fd44e764ace44766a42bb`) equals the tree of
    `cd7ca3153485d8eeae7f2a47ec655287c93a5030`.
  - stamp 22 (21:16:56Z, `5905eca817c3b5b40f72394085934d83b997a588`), 23
    (21:18:40Z, `03a592f92a712d1910752030d3a12d0f2319010b`), 19 (21:19:09Z,
    `eb791d4926374b0d8d9e84742da355741ce1df63`), 20 (21:19:29Z); `master` =
    `defbc8ef13fb86659efb89cf74c78c6618ff1ecf`, version 0.1.1.9000. `master`
    also holds `d40dc3c9a02b2727ebedd07a1012e21e113b16cd` ("Redesign stamp
    documentation and deploy with GitHub Actions (#24)", not from this
    session).
- stamp, worktree `/Users/acastanedaa/temp/pip-release-20261207/stamp`,
  branch `fix/save-failure-recovery` from `master` `defbc8e…`, pull request
  https://github.com/randrescastaneda/stamp/pull/25:
  - `4d06f4f160e00ada834cd07f7af774c4d6e35f77`: in `st_save()` without a
    request or semantic schema, an unchanged object is skipped only when
    `.st_save_retained_pin()` can name the retained version; otherwise it is
    saved again (reason `unrecorded_version`). The result of a failed save
    gains `error`, the failure message; it keeps `metadata = NULL` and
    `version_id = NULL`, and the warning still depends on `verbose`
    (`R/IO_core.R`, `man/st_save.Rd`). Two new tests in
    `tests/testthat/test-audit-io.R`; no existing test changed. `NEWS.md`:
    entries for these fixes and for pull requests 19 and 20.
  - `011365910d6544eb9f4746a3b64be34c0a3a24c4`:
    `.github/workflows/test-coverage.yaml`, `fail_ci_if_error` is
    `${{ secrets.CODECOV_TOKEN != '' }}`.
  - `8a84f27d547bbc26bbf168842000247cfde4efb4`: `NEWS.md`, the recovery
    entry names saves without a request or semantic schema (a point of the
    automatic reviewer on the pull request, checked against the code).
- pipdata, worktree `/Users/acastanedaa/temp/pip-release-20261207/pipdata`,
  branch `fix/validation-report-real-data` from `PROD` `c000027…`, pull
  request https://github.com/PIP-Technical-Team/pipdata/pull/46, commit
  `202e17c5cbdb9aeb1fe1fdb45b5fe6dd45c1d5e8`: in `dlw_validation_engine()`
  (`R/pipdata_dlw_validation.R`) `num.violations` is always integer, and the
  returned summary counts each distinct report row once; the accumulated
  record keeps every row. Three new tests in
  `tests/testthat/test-dlw_validation_engine.R`; no existing test changed.
- pipsystem: `tools/release-run/install-main.R`, the pipdata override now names
  `202e17c…` (pull request 46).
- Run library: pipdata `c00002713a065cc8085388f004aa6b169fc9b872` for
  validation run 1 (was `cd7ca31…`, same tree), then
  `202e17c5cbdb9aeb1fe1fdb45b5fe6dd45c1d5e8` for run 2. Others unchanged:
  stamp `f25aa9d…`, dlw `5315636…`, pipaux `aa712fb…`, pipfun `a5b8ca6…`,
  pipload `4ef0d90…`.

## Checks run

- Coverage checks, read with `gh pr checks` and `gh run view --log`:
  - Pull requests 19 (run `48088635150`, 15:11Z), 20 (`48117397376`, 17:25Z),
    23 (`48123476901`, 17:59Z): `[ FAIL 2 | … ]`, both failures in
    `test-audit-state-schema.R:240-241`, "loading and unloading preserve user
    options and working directory", the test pull request 22 skips under the
    coverage tool. Every other check on the four pull requests passed.
  - `master` at `5905eca…` (run `48163395321`): "stamp Coverage: 93.62%",
    `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 4217 ]`; the Codecov step fails with
    "Token required because branch is protected" and `fail_ci_if_error: true`.
  - `master` at `defbc8e…` (run `48163877218`): "stamp Coverage: 93.73%",
    `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 4248 ]`; same Codecov failure.
  - `R-CMD-check` on `master` at `03a592f…`, `eb791d4…` and `defbc8e…`:
    success. `pkgdown` at `defbc8e…`: success.
- stamp `fix/save-failure-recovery`, local, macOS, run library plus
  `devtools`:
  - `tests/testthat/test-audit-io.R` with the fix: 15 tests, 0 failed, 183
    expectations passed.
  - Same file with `R/IO_core.R` reverted: 3 failures and 2 errors, all in
    the two new tests. Fix restored.
  - Full suite at the working tree of `4d06f4f…`: 413 tests, 0 failed, 0
    errors, 0 skipped, 4335 expectations passed.
  - Pull request 25 on GitHub at `0113659…`: `test-coverage`, `build` and
    all nine `R-CMD-check` jobs pass (macOS, Ubuntu, Windows). Checks at
    `8a84f27…` (NEWS wording only): not read.
- `Rscript --no-init-file tools/release-run/run-release.R check`: pipeline
  folder found, release `20261207_TEST` registered, versions as under
  Changes.
- `Rscript --no-init-file tools/release-run/run-release.R validate COL`,
  run 1 (pipdata `c000027…`), about 21:21Z to 21:53Z, log
  `release-run-20261207/validate-1.log` on the `kilo_temp` share: **FAIL**.
  Outcome `failed`; `n_total` 191, `n_valid` 190, `n_invalid` 0, `n_failed`
  1. Failures as recorded:
  - `COL_1991_ENH_v01_M_v01_A_GMD_GROUP`, phase `validation_engine`:
    "Validation engine and report type values do not agree."
  - phase `report_schema`: "Validation report optional column
    `num.violations` has incompatible coercion attributes."
  `validation_report` and `gmd_valid_inv`: write not attempted, no version.
  Checkpoint saved (`06a1cae8ca733c37`). "There were 50 or more warnings";
  their text is not in the log.
- Diagnosis, read only and in memory, with pipdata's own functions (scripts
  in the session scratchpad, not kept):
  - `num.violations` is logical for a survey whose checks all pass
    (`COL_1989_ENH_v01_M_v01_A_GMD_GROUP`) and integer otherwise.
  - `COL_1991_ENH_v01_M_v01_A_GMD_GROUP` (20 rows, 6 columns): 29 engine
    rows, 27 report rows. `welfare_type` matches `^welfare`
    (`weight_welfare_loop`) and `type$` (`character_loop`) of the group module
    in `inst/extdata/validation_spec.yml`, so "should not be missing" and
    "NAs within %10" run twice; the report removes the exact duplicates. The
    one warning of that file is "welfare_type is numeric" failed.
- pipdata `fix/validation-report-real-data`, local, macOS, files matching
  `dlw_validation|pipdata_validate|dlw-unified|pipdata_dlw`: with the fix 127
  tests, 0 failed, 0 errors; with `R/pipdata_dlw_validation.R` reverted, the
  three new tests fail (2 failures, 1 error). Fix restored.
- Replay of the first five Colombia files in run order with
  `.validate_one_gmd()`, in memory: before the fix the 1991 file fails as in
  run 1; with `202e17c…` installed all five are valid and `num.violations` is
  integer throughout.
- Run 2, same command (pipdata `202e17c…`), about 21:58Z to 22:29Z, log
  `validate-2.log`: **PASS**. Outcome `success`; `n_total` 191, `n_valid`
  191, `n_invalid` 0, `n_failed` 0; no failures. Saved in alias `dlw_meta`
  (`dlw_metadata/20261207_TEST`): `validation_report` version
  `f308890540c54474`, `gmd_valid_inv` version `2b4fb19522e10429`, checkpoint
  `ddf88a0c47e7086e`. "There were 50 or more warnings"; their text is not in
  the log.
- Independent read-back (read only): `pipload::load_gmd_valid_inv()` gives
  191 rows, 191 distinct `survey_id`, all `COL`, `valid`, `Yes` (ALL 78, GPWG
  105, GROUP 4, HIST 4); stamp's latest version is `2b4fb19522e10429`. The
  report has 7,907 rows for 191 surveys (6,560 `success`, 1,347 `warning`, no
  `error`), `num.violations` integer; latest version `f308890540c54474`.
- PFW against what is available, read only: PFW of the release has 2,542
  rows, 2,527 country-year-survey combinations, 30 for Colombia; all 30 are
  in the validated list; the master inventory has 26 of them. World: 244 PFW
  combinations are not in the master inventory, 0 the other way.
- pipdata `R/dependency_plan.R:231-282` (`pd_assert_bootstrap()`): with
  `bootstrap = TRUE` and `bootstrap_entities`, the plan's actions are cut to
  the chosen surveys. `pip_deflated` is registered only in
  `R/pipdata_dlw_process.R:710-712`.
- Processing stage, read only, NOT a run of the stage:
  - After `pipfun::setup_working_release()` (pipfun `a5b8ca6…`) the session
    has no option `pipfun.working_release` or `pipfun.identity`, and
    `pipdata:::pd_dependency_context()` aborts with "A single working release
    and identity are required." (`R/dependency_contract.R:266-273` at
    `202e17c…`). The string `pipfun.working_release` does not occur in
    pipfun's `R/` on `PROD`; pipdata's tests set the options by hand
    (`tests/testthat/helper-one-survey-upstream-acceptance.R:68-69`).
  - With the two options set by hand in a scratch script,
    `pipdata::pd_change_report(inv, master)` aborts with class
    `pipdata_upstream_survey_removed`, naming 4,075 surveys, none of
    Colombia. Master inventory: 4,148 rows, 4,122 surveys; Colombia 47
    surveys, all in the validated list; 144 validated Colombia surveys are
    not in the master inventory.
  - The same report with the master limited to Colombia aborts with "Alias
    "pip_deflated" is not initialised." Whether `pd_run_pipeline()` registers
    that alias itself is UNKNOWN (the validation stage prints "stamp
    initialized alias: pip_deflated").
- Read-only look at the shared inventories (run library): master inventory
  4,148 rows, 4,122 surveys, 171 countries, 47 Colombia surveys;
  `pip_data/surveys` has 4,148 entries; `gmd_valid_inv` had no version before
  this validation.
- NOT RUN: stage `process`; anything on Windows or the server; the stamp fix
  on the network share (the 7 stuck files were already recovered by hand).

## Gaps

Open decisions for Andres:

1. How the processing stage is made to run for Colombia. Two parts.
   (a) The release settings: pipdata reads two options that pipfun never
   sets (Checks run). Proposed, not applied: `pd_dependency_context()` takes
   the release from pipfun's working release, or pipfun sets the options.
   (b) The country scope. `pd_run_pipeline()` calls
   `pd_assert_no_removed_surveys()` (pipdata `R/pd_run_pipeline.R:481,516`,
   `R/dependency_execution.R:412-438` at `c000027…`): it aborts with class
   `pipdata_upstream_survey_removed` when the master inventory names a survey
   that the validated list does not. Tests pin that guard
   (`tests/testthat/test-pd-run-pipeline.R:406`). The surveys store and the
   master inventory are shared by all releases (`pip_repository/pip_data`),
   not kept per release. `SYSTEM_DESIGN.md` section 9 decides a Scoped mode
   ("one country") and leaves signatures Open. Proposed, not applied: a
   `countries` argument on `pd_run_pipeline()` that limits both lists to the
   chosen countries before the guard runs. The stage writes the master
   inventory from the table it was given
   (`R/pipeline_stage_cores.R:196,217`), so a scope must keep the rows of
   the other countries when it writes.
2. stamp pull request 25 and pipdata pull request 46: review and merge.
   After them, the run library can take stamp from `master` and pipdata from
   `PROD`.
3. Whether a failed `st_save()` should stop with an error instead of
   returning a result with no version. Existing stamp tests require the
   result (`tests/testthat/test-audit-io.R:56-98`,
   `tests/testthat/test-null-objects.R:157-176`), so it was not changed.
4. Carried over: dlw 28 ready to merge; the 32 files without a datalibweb
   subscription; the Codecov token (ClickUp `1gar0bkpd4t`); pipaux 121, 122,
   123; the unpushed stamp commit `a941313`; pushing pipsystem
   `feat/release-run-20261207`.

Proposed, not applied: the group module's pattern `^welfare` also matches
`welfare_type` and adds a "welfare_type is numeric" warning to old grouped
files; whether that is wanted is a question for the owners of
`validation_spec.yml`.

Validation keeps its results in memory and writes the report and the
inventory once, at the end. Run 1 lost 32 minutes of work that way. For a
run of all countries (10,577 files), validating country by country with the
new `countries` argument would save each country as it ends.

Later (not done, by the Minimal first rule): `st_should_save()` still
answers `no_change_policy` for a half-finished save, while `st_save()` now
saves it; pipdata could put stamp's `error` text in its save-failure record;
free dlw's temporary copy after each save; lower-case names for the 46
folders.

UNKNOWN: whether anything else stops the processing stage after the two
verified reasons; why 7 first saves stopped half way on 2026-12-08; whether the 32
refused files are needed for the test release; how long a validation of all
countries takes (Colombia, 191 files: about 32 minutes); the text of the
"50 or more warnings" of both validation runs.
