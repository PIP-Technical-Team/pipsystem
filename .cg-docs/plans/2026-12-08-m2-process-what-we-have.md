---
date: 2026-12-08
title: "Process what we have: country choice, release name, PFW completeness report"
status: active
scope: "Standard"
brainstorm: null
language: "R"
estimated-effort: "medium"
deviation-policy: "autonomous"
artifact-schema-version: 1
current-phase: 5
phases: 5
tags: [m2, release-run, pipdata, scope, pfw]
---

# Plan: Process what we have

Status: **approved by Andres in chat, 2026-12-08** ("Plan approved. D1 yes,
D2 yes, D3 yes, D4 yes."). In the same message he explained how survey data
arrive and how PFW relates to releases. That explanation is written in
`notes/survey-data-flow.md` and in `SYSTEM_DESIGN.md` (sections 3.1, 3.3, 8,
9). It changes this plan in two places, marked "(2026-12-08 update)".

## Objective

Make the processing stage of release `20261207_TEST` run for Colombia alone,
and for any set of countries, with what is available at that moment. Missing
or extra surveys are reported against PFW at the end. They never stop a run.

## The rule this plan follows

Andres, in chat, 2026-12-08 (short form of his words):

- Processing one survey does not depend on other surveys being there.
- Surveys arrive at different times. We process as we receive data and always
  work with what we have.
- For the final release, every survey PFW lists should be available before
  the API takes it in. If some are not, or if we have surveys PFW does not
  list, the user is told. The system does not stop because of that.

## What the code does today (verified, read only)

Baseline: pipdata `PROD` `c00002713a065cc8085388f004aa6b169fc9b872` (pull
request 46 open at `202e17c5cbdb9aeb1fe1fdb45b5fe6dd45c1d5e8`); pipfun `PROD`
`a5b8ca60d180921a373080f6a1da0299ebc2629f`; pipsystem
`b354d4f929bb4fc27dd8441a5ff261d7cf9c7413`. Evidence: handoff
`20261208T212000Z-validate-col-stamp-save-recovery`.

| # | Fact | Where |
|---|---|---|
| F1 | The stage stops when a survey processed before is not in the validated list. With Colombia validated it names 4,075 surveys. | `R/pd_run_pipeline.R:481,516`; `R/dependency_execution.R:412-438` |
| F2 | Three tests require that stop. | `test-pd-run-pipeline.R:406`; `test-dependency-execution.R:416-441`; `test-pd-change-report.R:283` |
| F3 | pipdata reads the release from two options that pipfun never sets. The stage would stop with "A single working release and identity are required." | `R/dependency_contract.R:266-273` |
| F4 | The store for price-adjusted surveys (`pip_deflated`) is registered only by the download and validation function, not by the processing function. | `R/pipdata_dlw_process.R:710-712` |
| F5 | pipdata can already limit a first run to chosen surveys (`bootstrap = TRUE`, `bootstrap_entities`). It filters the work list and leaves the shared survey list whole. | `R/dependency_plan.R:231-282` |
| F6 | The stage writes the shared survey list (master inventory) from the table it was given. | `R/pipeline_stage_cores.R:196,217` |
| F7 | PFW of this release: 2,542 rows, 2,527 country-year-survey combinations, 30 for Colombia. All 30 are validated (191 files, several versions each). The shared survey list has 26 of the 30. World: 244 PFW surveys are not in the shared list; none in the list is missing from PFW. | read-only comparison, 2026-12-08 |

## Decisions for Andres

| ID | Decision | Recommendation |
|---|---|---|
| D1 | Record the rule in `SYSTEM_DESIGN.md`, section 9, with the wording below. | Yes |
| D2 | Change the three tests of F2: today they require the stop; they would require "no stop, and the survey is listed in the report". | Yes. This needs your word, because project rules protect such tests. |
| D3 | A survey processed in an earlier release and not validated now: leave its stored files untouched and list it. | Yes |
| D4 | A survey we have that PFW does not list: no special handling now; list it. (Today there are none.) | Yes |

All four approved. (2026-12-08 update) D4 is now sharper: such a survey is
processed and at least saved, and the user is told before processing begins.
Today cleaning cannot run without a PFW row (`R/get_country_pfw.R:88-105`),
so how far such a survey is processed is Question 1 of
`notes/survey-data-flow.md`. This plan does not change cleaning.

Proposed wording for D1:

> **Decided. Work with what is available.** A run processes the surveys that
> are available and valid at that time. It does not wait for missing surveys
> and does not stop because of them. Survey-level results do not depend on
> other surveys.
>
> **Decided. Completeness is reported, not enforced.** PFW is the list of
> surveys a release should have (section 3.3). At the end of a run, and
> before a release goes to the API, the system reports the surveys PFW lists
> that are not available and the surveys available that PFW does not list.
> The report informs the user and never stops a run. Whether the final
> ingestion needs the user to acknowledge the report stays Open.

## Steps

Working rules (Minimal first): smallest version that works end to end; one
check per change; no new safeguard unless a failure would be almost
irreversible; installed tools only. Package changes go on one pipdata branch
from `PROD` (after pull request 46 is merged, or on top of it), with a pull
request. Nothing is merged without Andres.

### Phase 1. Record the rule (pipsystem). DONE 2026-12-08
1. Add the D1 text to `SYSTEM_DESIGN.md`, section 9, with this chat as the
   approval source. Check: `pipsys check-doc` passes.
   Done, together with Andres's explanation of the survey flow. One existing
   Decided sentence was reworded (PFW role 1, section 3.3).
   Correction, 2026-12-08: an earlier version of this line said `check-doc`
   reports no problems. That was wrong. It lists 53 problems: 49 were there
   before this plan (one "no ## Gaps section", the rest are citations of
   package files, which the tool looks for inside pipsystem), and 4 are new
   citations of the same kind added with this plan. No local citation is
   broken.

### Phase 2. Release name (pipdata). DONE 2026-12-08
pipdata `76518dc0aea74ccb0436321b58505c7966349b4b`.
2. `pd_dependency_context()` takes release and identity from pipfun's working
   release when the two options are not set (F3). The options still win when
   set, so existing tests keep working.
   Check: a test that sets a working release the pipfun way and gets a valid
   context; a real read-only call after `setup_working_release()`.
3. The processing function registers the `pip_deflated` store itself, the
   same way the validation function does (F4). Check: one test.

### Phase 3. Missing surveys do not stop the run (pipdata). DONE 2026-12-08
pipdata `f64e858ef607f613defe3f612c4d40c5c0c16752` and
`5e01ba366e1fafe360419a7ee5cf21cc2461c6d8`. Three things differ from the
text below:
- The stop sat in three places, not two; all three are changed.
- To keep D3 true, the work list is limited to the surveys validated now.
  Listing a survey is not enough: the engine planned later steps for every
  survey in the shared list.
- The run result has a fixed shape, so the list is in its `warnings` (code
  `pipdata_surveys_not_validated`), not in a new field.
One column of the shared list, `latest_release_version_id`, is one value for
the whole table and changes on every row at each write. Survey rows are
otherwise untouched.
4. At the two call sites of F1 the stop becomes a record: the run goes on,
   and the surveys are returned in the run result under "processed before,
   not validated now". Their stored files and their rows in the shared list
   are not touched (D3).
   Check: the three tests of F2, changed as in D2, plus one new test that the
   untouched rows are still in the shared list after a run.

### Phase 4. Country choice (pipdata and pipsystem). DONE 2026-12-08
Same commits as Phase 3. The frozen-signature tests of `pd_run_pipeline()`
(three) gain the new argument. `run-release.R process` also takes
`--bootstrap` for the first processing run of a release.
5. `pd_run_pipeline(countries = NULL)`. With codes, the work list keeps only
   the surveys of those countries, through the existing selection of F5. The
   shared list is never cut, so the rows of other countries survive every
   write (F6). Codes are checked with the helper download and validation
   already use.
   Check: tests with two countries: only the chosen one is processed, the
   other's rows and files are unchanged; a wrong code is refused.
6. `tools/release-run/run-release.R` passes the country codes to `process`,
   as it does for `download` and `validate`.

### Phase 5. Completeness report and real evidence. Steps 7 and 8 DONE; D5 and D6 DONE; 9 FAIL (first run), PARTIAL (second run); 10 NOT RUN
Step 7: `pd_completeness_report()`, pipdata
`fbc4e66c74522df5c5bdb897febae3530d401d28`. It is called by
`tools/release-run/run-release.R` before and after the stage, not from
inside `pd_run_pipeline()` (that function's tests count every read; see
Later). Real data, Colombia: PFW lists 30 surveys, 30 validated, 0 missing,
0 extra.
Step 8: the preview plans in 10 seconds: 191 clean steps, 47 metadata, 47
price adjustment, Colombia only; needs `--bootstrap`. **It also shows that
step 9 must wait** (F8 below).
D5 (2026-12-09, approved by Andres): the stage keeps the newest version of
each survey and module. Preview again, read only, pipdata `08ab04a16035fcbe2bce14b86ce08b1dc80ad419`: 52 clean
steps, 47 metadata, 47 price adjustment, Colombia only; 52 output names and
none expected from more than one file; all 47 Colombia rows of the shared
list are among the 52 files; 5 files are new to the shared list
(`COL_1980_ENH_v01_M_v01_A_GMD_GROUP`, `COL_1988_ENH_v01_M_v01_A_GMD_GROUP`,
`COL_1989_ENH_v01_M_v01_A_GMD_GROUP`, `COL_2024_GEIH_V01_M_V01_A_GMD_ALL`,
`COL_2024_GEIH_V01_M_V01_A_GMD_GPWG`); still needs `--bootstrap`.
Step 9, first run (2026-12-09 16:15 UTC, approved by Andres, pipdata
`08ab04a16035fcbe2bce14b86ce08b1dc80ad419`): **FAIL**. Result line:
"failed (terminal) selected=52, attempted=4, succeeded=0, failed=4,
skipped=48". Findings F11 to F15 below. Step 10: NOT RUN (no price-adjusted
output exists). A second run needs D6 and a new approval.
D6 (2026-12-09, approved by Andres, "D6: option A"): done in pipdata
`13d264ac13c6790ef891f0ff40a83fd2e35cace2`. The check moved from
`format_wlf()` to the new `check_wlf()`, called right after `wbpip_clean()`
(`R/pd_dlw_clean.R:82-87,236`). No existing test was changed; four were
added. Full suite: 717 tests, 0 failed, 45 errors (the baseline's 45, by
name), 5 skipped. No-write check with it installed: 49 pass, 3 refused
(F16), as expected.
Step 9, second run (2026-12-09 17:48 to 18:02 UTC, approved once by Andres,
pipdata `13d264a…`): **PARTIAL**. Result line: "partial (terminal)
selected=52, attempted=26, succeeded=22, failed=4, skipped=26, cached=0,
blocked=26, warnings=0, errors=4". The four errors: the three of F16, and
`COL_2011_GEIH_V04_M_V01_A_GMD_GPWG`: "pipdata_clean_receipt_invalid: Clean
artifact receipt was not verified." (F18). The metadata and price-adjustment
steps did not start. Findings F18 to F22. Step 10: **NOT RUN** (the
price-adjusted store has no Colombia file). A third run needs D7 to D9 and a
new approval.
7. New function in pipdata, called at the end of the stage and usable alone:
   one table with the PFW surveys that are not available and the available
   surveys PFW does not list, by country, year and survey. It prints a short
   notice and returns the table. It never stops. With a country choice it
   covers those countries only. (2026-12-08 update) It runs before processing
   begins as well as at the end, so the user knows in advance which surveys
   are not in the current PFW.
   Check: a test with one missing and one extra survey; on real data it must
   give 0 and 0 for Colombia (F7).
8. Preview on real data, no writes: `pd_change_report()` for Colombia. It
   shows how many surveys would be cleaned and why. Record the result.
9. Real run `process COL`. **Needs Andres's approval at that moment**, with
   the preview in hand. It writes new versions into the shared surveys store,
   the shared survey list and the price-adjusted store; earlier versions are
   kept.
10. Compare one Colombia number with published PIP. PASS, FAIL or NOT RUN is
    recorded as it comes out.

## Found by the preview (2026-12-08)

| # | Fact | Where |
|---|---|---|
| F8 | The 191 validated Colombia files are 52 survey-module groups with 1 to 7 versions each. The stage would clean all 191. The output name does not carry the version, so 42 output names would be written by more than one version (example: `COL_2001_ECH_INC_ALL` by versions 6 and 5). The older route kept the newest version (`last_ver_inv()`, `R/utils.R:335-366`, called in `R/valid_dlw_load.R:123,593`); the new route does not call it. The shared list holds 47 Colombia rows, all the newest validated version. April: 10,533 validated files, 4,511 groups, 4,148 rows in the shared list. | read-only counts, pipdata `fbc4e66…` |
| F9 | 354 of 4,148 rows in the shared list (60 countries; none Colombian) cannot match PCE (349) or CPI (5) in this release's auxiliary data. The planning checked every row and stopped. It now checks the surveys in scope only (pipdata `5e01ba3…`). A run for all countries would still stop on them. | read-only count |
| F10 | At every checkpoint the stage writes the release inventory as a full copy of the shared list. | `R/dependency_manifest.R`, `pd_finalize_checkpoint()` |
| F11 | The run script printed the one-line result and not the errors, so the four error messages of the first real run were lost. Fixed: `tools/release-run/run-release.R` now prints every error and warning of the run and of each step. | log `process-COL-20261209T161533Z.log` on the temp share |
| F12 | What the failed run wrote: first version of the release inventory (4,148 rows) and of `recode_spec` for `20261207_TEST`; a new version of the shared list in which only `latest_release_version_id` differs (all rows); a new version `62ce3e174090ca15` of `COL_1991_ENH_INC_GROUP` in the surveys store that the shared list does not point to. That version equals the August one except for rounding in the last digits of `welfare` (`all.equal()` is TRUE). No manifest was written. | read-only comparison of store versions |
| F13 | Cause of the stop: `pd_revalidate_snapshot()` matched the receipt of a saved file to its catalog row by the address as text. The catalog holds the Windows address in lower case; a save from the Mac reports the Mac address. Fixed in pipdata `ee97c097f59f90dde962285a7a6ac72a504c8607` (`pd_catalog_path()`), also in `pd_advance_execution_state()`. | `R/dependency_execution.R`; emulation on real data |
| F14 | In a session that only processes, haven is not loaded and cleaning micro data stops hard with "Can't convert `x` <haven_labelled> to <character>". Fixed in pipdata `6a6bc5b0a33a2a1d76aae0c0b9216ae32826cdd0` (`inv_dlw_load()` loads haven). | `R/inv_dlw_load.R`; `COL_2001_ECH_V01_M_V06_A_GMD_ALL` |
| F15 | 38 of the 52 Colombia files have rows with no welfare value (0.25% to 1.5% of rows in the six files measured). `format_wlf()` refuses the survey when any value is missing. That check was added on 2026-11-02 (pipdata `57006c2f39fc6f3e03413515ee941d122e44c6dd`) and runs before `wbpip_clean()`, the step that drops those rows. The August versions in the store have exactly those rows dropped (2018: 762,753 raw rows, 3,000 without welfare, 759,753 stored). Not fixed: decision D6. | `R/pd_dlw_clean.R:75-76,190-213`; read-only counts |
| F16 | `COL_1980`, `COL_1988` and `COL_1989` `ENH` GROUP files have no `gd_type` variable; cleaning refuses them (`gd_type_miss`) and the run goes on. They were never in the shared list. PFW lists them. | no-write check |
| F18 | Second run: the share refused the folder rename that ends a stamp save of `COL_2011_GEIH_INC_GPWG` ("[EACCES] Failed to move …/versions/snapshot-152dcbf6ed7 to …/versions/c34f3c07c9023be0: permission denied"). The installed stamp tries 5 times, 0.5 seconds apart. The 65 saves before it in this run (21 survey files, 22 of the shared list, 22 of the release inventory) passed the same step. Left behind: the survey's main file and its small record are the new content (content hash `55b958cb4cb72111`, 18:02:31 UTC), no version folder for it, and an empty folder `snapshot-152dcbf6ed7`. The shared list still points to the August version `58f28f17889df19f`, which is intact. stamp's fix for a half-finished save (pull request 25, open, `4d06f4f`) is not in the installed stamp `f25aa9d…`. | run log `process-COL-20261209T174850Z.log`; stamp `R/version_store.R:911-961` at `f25aa9d…`; folder listing |
| F19 | pipdata stops the whole run when one save fails: the class `pipdata_clean_receipt_invalid` is not in the list of errors the run survives. 26 files were never tried. | `R/pd_process_data.R:264-268`; `R/pipeline_stage_cores.R:130-134` |
| F20 | Each clean checkpoint of a survey that already has a row adds 19 columns to the shared list and to the release inventory: the join `old[add, on = "pip_id"]` keeps both sides' columns (15 named `i.…`, plus `pipeline_version`, `latest_version_id`, `file_path`, `Checksum`), and the final `rbindlist(fill = TRUE)` spreads them to all rows. Shared list: 38 columns before the run (`24756edb0a45dc4e`), 57 after the first survey, 456 after the 22nd (`f1bbbe4e393e4044`). Rows: 4,148, same `pip_id` set, no duplicates. The run wrote 22 new versions of each list. The no-write check could not see this: it replaces the two list writers. | `R/reconcile_pip_inventory.R:41-52`; read-only comparison of versions |
| F21 | After the second run, 22 Colombia rows of the shared list point to the data versions written today and have no metadata version (the clean step empties the later fields on purpose, `R/reconcile_pip_inventory.R:25-49`; the metadata step never ran). The other 25 Colombia rows and every other country are unchanged in the 38 original columns, except `latest_release_version_id` (all rows, now `1ea29f505ad2bc8e`). | read-only comparison |
| F22 | pipdata's own record of a release (the manifest) and its lock are kept in a cache folder of the machine that runs (`tools::R_user_dir("pipdata", "cache")`), not on the shared drive. This Mac holds generations 20 to 22 for `20261207_TEST`; no lock is left. A run from another machine would not see them. | `R/zzz.R:4`; `R/dependency_manifest.R:1-4,53-66`; folder listing |
| F17 | A file processed on the Mac differs from the Windows version in the last digits of `welfare`, so its content hash differs and it gets a new version although the numbers are equal for practical use. Seen on one file. | F12 |

No-write check (`tools/release-run/process-dry-run.R`, clean step only,
pipdata `6a6bc5b…` installed, nothing saved): 11 files pass (1991 GROUP and
the ten ECH files of 2001 to 2005), 41 are refused and the run goes on (38
for F15, 3 for F16), none stops the run. With the F15 check tried after the
drop step (`--welfare-check-after`, in memory only): 49 pass, 3 are refused
(F16), none stops the run.

New decision for Andres:

| ID | Decision | Recommendation |
|---|---|---|
| D5 | Before step 9: the processing stage keeps the newest version of each survey and module (highest master version, then highest alternative version), as the older route did. | Yes. Without it the real run is not safe to start. This is Question 2 of `notes/survey-data-flow.md`. **Approved by Andres on 2026-12-09 ("D5: option A").** Done in pipdata `08ab04a16035fcbe2bce14b86ce08b1dc80ad419` (`pd_newest_survey_versions()`). |
| D6 | The check "no missing welfare value" (F15) runs after the step that drops rows with missing values, not before. The check on the cleaned output (`.validate_clean_survey()`) still refuses any missing value in what is saved. | Yes. Without it 38 of 52 Colombia surveys cannot be processed. **Approved by Andres on 2026-12-09 ("D6: option A").** Done in pipdata `13d264ac13c6790ef891f0ff40a83fd2e35cace2`. No existing test changed; four added. |
| D7 | F20: fix `pd_reconcile_inventory()` so a checkpoint keeps the list's own columns, with a test that the column names do not change; then save one new version of the shared list and of the release inventory without the 418 extra columns. | Yes to both. The code fix is a package change on the same branch. The one-off save writes to the shared store, so it needs Andres's word; earlier versions stay. **Open.** |
| D8 | F18: add stamp's half-finished-save fix (pull request 25) to the stamp branch the run uses, and lengthen the wait for the folder rename (today 5 tries in 2 seconds). | Yes. Without the first, the next save of `COL_2011_GEIH_INC_GPWG` is expected to fail again (seen on 2026-12-08 with 7 files; not tried again today). **Open.** |
| D9 | F19: a failed save of one survey is recorded and the run goes on with the other surveys, as it does for a survey that fails cleaning. | Yes. It follows "survey-level results do not depend on other surveys" (`SYSTEM_DESIGN.md`, section 9). It changes what a run does on a failed save and the tests that pin it, so it needs Andres's word. **Open.** |

## Out of scope

- Sending a release to the API, and any check at that door.
- Validating or processing all countries.
- How a release uses an older version of a survey on purpose. (The newest
  version rule itself came into scope with D5.)
- Windows and server runs.

## Later

- Comparing PFW and available surveys also by welfare type (PFW has 2,542
  rows for 2,527 country-year-survey combinations).
- Saving the completeness table in the release folder.
- pipfun setting the two options itself, if the team prefers that side.
- Calling the completeness report from inside `pd_run_pipeline()`.
- A survey in scope that cannot match its inputs (F9): report it and skip it
  instead of stopping the plan. Needed before a run for all countries.
- `pd_snapshot_current()` asks for GDP and PCE in the metadata step although
  `pd_run_pipeline()` passes `metadata_measures = c("cpi", "ppp", "pop")`;
  whether that is intended is UNKNOWN.
- What the release inventory should hold (F10; Question 5 of the note).
- F15: when rows are dropped for a missing welfare value, say how many in
  the run's warnings.
- F17: whether a content hash should ignore rounding in the last digits.
- F16: whether PFW should list the three old GROUP files, or the files
  should get a `gd_type`.
- F22: where the manifest and the lock should live so that every machine
  sees them. Evidence for an Open design item; not changed.
- `format_wgt()` still refuses a survey with any missing weight before the
  drop step, which also drops rows without weight. Colombia has no such
  file.
- A save failure reaches the run result without its reason; the reason is
  only in an R warning. stamp pull request 25 keeps the reason in the save
  result; pipdata could then put it in the error message.
- A unit test for F14 (it needs a session without haven loaded).
- D5, to confirm with Andres: the newest version is chosen among all the
  files that were checked. When it is not valid, the older valid version
  does not take its place (as `last_ver_inv()` does). Colombia has no such
  case. The run prints how many valid files are left out as older versions;
  it does not list a survey whose newest version is not valid.
- D5: a file of the shared list that is valid and no longer the newest
  version is reported with the surveys "not validated now". The wording
  should name the two cases. Colombia has none.

## Gaps

- UNKNOWN: whether anything else stops the stage once it starts writing. The
  plan-only preview passes; the stage itself has never run on this data from
  the Mac.
- Answered by the preview: the stage would clean all 191 Colombia files; the
  choice of version is not made in this route (F8). Fixed by D5.
- UNKNOWN: what the reconciliation of the shared list does when two versions
  give the same output name. Not tried; D5 avoids the case within one run.
  It can still happen across runs: a new version of a survey arrives while
  the shared list holds the row of the older version. Colombia has no such
  row today (47 of 47 are the newest).
- The price-adjusted store is one shared folder
  (`pip_repository/pip_deflated`), not one per release. Whether that is
  intended was not checked against the design.
- F4 was seen in a preview and in the code, not in a run of the stage.
- NOT RUN after the second run: the metadata and price-adjustment steps, on
  any file; the clean step for the 26 files after `COL_2011_GEIH_INC_GPWG`
  (the no-write check passes for them).
- UNKNOWN: why the share refused the rename for one save out of 66.
- UNKNOWN: what a rerun does with the half-finished save of
  `COL_2011_GEIH_INC_GPWG` on the installed stamp; not tried.
- The one existing test that sends a missing welfare value through the
  clean step (`test-m2-one-survey-acquire-format.R:598`, Case A) needs an E:
  drive and does not run on the Mac. Its input also has an infinite value,
  so by reading it still expects a refusal; that was not executed.
