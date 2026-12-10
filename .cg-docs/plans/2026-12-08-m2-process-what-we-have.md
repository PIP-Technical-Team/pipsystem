---
date: 2026-12-08
title: "Process what we have: country choice, release name, PFW completeness report"
status: closed  # 2026-12-10; continued in .cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md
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

### Phase 5. Completeness report and real evidence. Steps 7 and 8 DONE; D5 to D10 DONE; 9 FAIL (first run), PARTIAL (second to sixth runs), PASS for one survey (seventh run), PARTIAL for Colombia with only F16 (eighth run); 10: 20 PASS, 6 FAIL of 26 years; D11 DONE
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
D7, D8, D9 (2026-12-09, approved by Andres, "D7 yes, D8 yes, D9 yes"): done,
see the decisions table. pipdata `eb60d7637ec47c0bb764be23acef367e222faf6f`,
stamp `df67ba4b5a8ce37990a14acd008fbdbad62e1c97`. The no-write check with
them installed did not give 49 and 3: it found F23. With F23 fixed (pipdata
`278e0b323527577a7a153ae1272aa396dc2bf618`): 49 pass, 3 refused (F16).
Step 9, third run (2026-12-09 20:00 to 20:31 UTC, approved once by Andres,
pipdata `278e0b3…`, stamp `df67ba4…`): **PARTIAL**. Result line: "partial
(terminal) selected=52, attempted=52, succeeded=49, failed=3, skipped=0,
cached=0, blocked=0, warnings=0, errors=4". The clean step finished: 49
files cleaned (27 saved as new versions, 22 unchanged since the second run),
3 refused (F16). No save failed; `COL_2011_GEIH_INC_GPWG` got its version
(`2dd4c4a1d92773e3`). The shared list kept its 38 columns. The fourth error:
"metadata (run): pipdata_dependency_input_missing: Dependency keys must be
nonmissing scalar values." (F24). The metadata and price-adjustment steps
did not start. Step 10: **NOT RUN** (the price-adjusted store is empty).
F24 is fixed in code (pipdata `bea6cb8a5aded4f9144f0fc9a9302b3f92c10d4e`).
D10 was approved and saved on 2026-12-09 (21:58 UTC).

Step 9, fourth run (2026-12-09 22:15 to 22:39 UTC, approved once by Andres,
pipdata `bea6cb8…`, stamp `df67ba4…`): **PARTIAL**. Result line: "partial
(terminal) selected=101, attempted=53, succeeded=49, failed=4, skipped=48,
cached=0, blocked=48, warnings=0, errors=4". The clean step finished: 49
files cleaned, every save skipped as unchanged, 3 refused (F16). The
metadata step started for the first time and stopped at its first survey:
"metadata COL_1991_ENH_INC_GROUP: simpleError: unused argument (alias =
"pip")" (F26); the other 48 were blocked. The run saved nothing: the two
lists are still the versions of D10. Step 10: **NOT RUN** (the
price-adjusted store is empty). F26 is fixed in code (pipdata
`a2328c84b35d29f8cddbad97684c430873535c4c`, installed). A fifth run needs a
new approval; the review below advises one survey, not all of Colombia.

Step 9, fifth run (2026-12-10 14:53 to 14:54 UTC, approved once by Andres
for one survey, pipdata `a2328c8…`, stamp `df67ba4…`, pipsystem
`8a4fc0cacc5da849cdcd19d14674dd21edb44c81`): **PARTIAL**. One survey only,
with the new option `run-release.R process COL --bootstrap
--survey=COL_2023_GEIH_V01_M_V02_A_GMD_GPWG` (read-only plan before the run:
3 steps, clean, metadata and price adjustment, all for
`COL_2023_GEIH_INC_GPWG`; no pipdata change needed). Result line: "partial
(terminal) selected=2, attempted=2, succeeded=1, failed=1, skipped=0,
cached=0, blocked=0, warnings=1, errors=1". Clean passed and its save was
skipped as unchanged. The metadata step got past its first read (F26 is
gone) and failed: "metadata COL_2023_GEIH_INC_GPWG:
pipdata_metadata_base_invalid: Metadata must contain named numeric vectors
for: cpi, ppp, pop" (F27). The price step did not run. The run saved
nothing in the shared stores. Step 10: **NOT RUN** (no price-adjusted file).
Not run again. A sixth run needs D11 and a new approval.
Read-only number check, in memory, not the pipeline route and not step 10:
the cleaned file `8682cf8f1f999284` price-adjusted with pipdata's
`deflation()` and this release's CPI, PPP and population values gives a
2021 PPP mean of 18.9798266653 against the published 18.9814528689, a
relative difference of -0.008567% (the rule allows 0.01%). The 2005 column
is all missing; the 2011, 2017 and 2021 columns are complete.

Sixth real run (2026-12-10 16:04:45 to 16:06:16 UTC, exit 0), approved once
by Andres in chat with his D11 decision ("start the sixth real run:
approved, same survey"). pipdata `22bccf9b5add1c26e223b7161aeb2b73e8a17e7a`
(D11: the 2005 PPP round is left out), the same command as the fifth run.
Result line: "partial (terminal) selected=3, attempted=3, succeeded=2,
failed=1, skipped=0, cached=0, blocked=0, warnings=1, errors=1". Clean
passed (save skipped, unchanged). **The metadata step passed and saved for
the first time**: metadata version `c17b8c00e86f14fa`, release inventory
`720a620a50164566`, shared list `847eeaccd543bedb` (now 41 columns: the
three price-adjustment columns were added, empty). **The price step
computed and saved its file for the first time**: `pip_deflated`, version
`2e1eef30d308b4e2`, 812,752 rows, columns for 2011, 2017 and 2021 and none
for 2005. Then its checkpoint failed: "deflate (run):
pipdata_checkpoint_provenance_error: Checkpoint clean_data does not match
its committed receipt" (F28). So the price-adjusted version is in its store
and not in the shared list or in pipdata's build record. Not run again.
Step 10 on that file: **PASS**. `compare-published-COL.R`, log
`compare-published-COL-20261210T160705Z.log`: column
`welfare_ppp_2021_01_02`, mean 18.9798266653 against the published
18.9814528689, relative difference -0.008567% (the rule: 0.01% or less).
The version was taken as the newest in the price-adjusted store, because
the shared list does not record it yet. F28 is fixed and installed
(pipdata `a01cb960474afce53a9de877b9b3cb560b7f53c0`); a seventh run, which
would record the version, needs a new approval.

Seventh real run (2026-12-10 16:40:36 to 16:42:58 UTC, exit 0), approved
once by Andres in chat ("Seventh real run: approved once, same survey").
pipdata `a01cb96…`, the same command. Result line: "run=341f1cc6034eca8c43dcd99f126b1ce0:
success selected=3, attempted=3, succeeded=3, failed=0, skipped=0,
cached=0, blocked=0, warnings=1, errors=0". **First run of the processing
stage that finishes on real data.** The three files were unchanged and not
written again (3 "Skip save"); the price-adjusted version of the sixth run,
`2e1eef30d308b4e2`, was reused. Each of the three checkpoints saved the
release inventory and the shared list (6 "Saved"); the last are
`7f9bfb4b793c7e87` and `a5cf523c75ec540b`. The survey's row now has
`version_id_deflated` `2e1eef30d308b4e2` and `deflated` TRUE (1 of 49
Colombia rows). F28's fix is shown by this run. Step 10 again, log
`compare-published-COL-20261210T164308Z.log`: version taken from the shared
list, same file, mean 18.9798266653 against 18.9814528689, -0.008567%,
**PASS**. This is one survey; the other 48 Colombia files have not gone
through the metadata and price steps.

Eighth real run, all of Colombia (2026-12-10, 17:31 to 18:44 UTC, approved once): PARTIAL, 147 of 150 steps; all 49 files have metadata and a price-adjusted file; errors only F16 (3 GROUP files).
Step 10, all 26 published years: 20 PASS, 6 FAIL (1992, 1996, 1999, 2000, 2001, 2020; -0.03% to -0.20%); CPI × PPP equal to published, so the gap is in welfare or weights, cause UNKNOWN.
After the run: reruns after a plain fix approved by Andres (all reruns); the 6 FAIL years diagnosed read only (no row lost in cleaning, no older version matches; cause UNKNOWN, postponed); F25 fixed (above).
Details: handoff `20261210T173111Z-colombia-49`; second process review `process-complexity-assessment/20261210T173116Z-opus` ("partly overcomplicated"; nothing applied).

Review of the process (2026-12-09, Opus sub-agent, read only, asked by
Andres): `.cg-docs/orchestration/outputs/pipsystem/process-complexity-assessment/20261209T215740Z-opus/handoff.md`.
Verdict "partly yes": most faults came from the safety and bookkeeping
code, none from the data; order the work as one survey compared with
published PIP, then Colombia, then hardening. Its recommendations are
proposals; none is applied here.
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
| F23 | A run that starts from the record of an earlier run stopped at its first survey: "pipdata_dependency_snapshot_stale: The execution context or code fingerprint changed." Nothing had changed. `pd_snapshot_facts()` filtered the snapshot's table of code fingerprints with `table[stage == x]`, which leaves a data.table index on that table; `pd_revalidate_snapshot()` compares it with `identical()`. The filter runs only for a survey that already has a record, so the first and second runs did not meet it. Found by the no-write check before the third run (3 refused, 49 "would stop the run"). Fixed in pipdata `278e0b323527577a7a153ae1272aa396dc2bf618`: the rows are chosen by position, as `pd_finalize_checkpoint()` already does; the comparison is unchanged. One test added; it fails on the old code. | `R/dependency_execution.R:968-971,1014-1018` at `eb60d76…`; log `process-dry-run-COL-20261209T193440Z.log` |
| F24 | Third run: the two surveys new to the shared list (`COL_2024_GEIH_INC_ALL`, `COL_2024_GEIH_INC_GPWG`) got rows without `welfare_type`. The planning of the metadata step needs it for every row in scope (`pd_dependency_key_adapter()`), so it stopped the step for all 49 surveys. The older route fills it from the fourth part of the output name (`build_pip_inventory()`); the clean checkpoint did not. Fixed in code, pipdata `bea6cb8a5aded4f9144f0fc9a9302b3f92c10d4e` (two tests added; one fails on the old code). The two rows already saved still have no welfare type: decision D10. Read-only check: with the welfare type of the two rows filled in memory, the planning passes and gives 49 metadata and 49 price-adjustment steps. The same rows have no `path_data`, `size_bytes_data`, `created_at_data`, recode version, auxiliary hashes, `*_dlw` fields or `first_release_version_id`; the checkpoint does not write those for any survey (for the 47 older rows they keep their August values). | `R/dependency_inputs.R:147-171`; `R/build_pip_inventory.R:330-357`; `R/reconcile_pip_inventory.R`; run log `process-COL-20261209T200009Z.log` |
| F25 | FIXED 2026-12-10, pipdata `2949f67…`: the clean fingerprint included the file address, which differs between the Mac run and the stamp catalog (Windows); it now uses version and content hash only; shown on one survey (plan after a rerun: 0 reasons). Every run cleans every file again. In the third run the 22 files saved by the second run were cleaned again and their save was skipped as unchanged. The read-only plan after the third run again lists 49 clean steps with the reason `output_drift`. Cause UNKNOWN. Cost: about 30 minutes for Colombia per run. | run log; read-only plan, pipdata `278e0b3…` |
| F26 | Fourth run: the metadata step stopped at its first survey with "unused argument (alias = "pip")". `pd_reconstruct_metadata_base()` and `pd_execute_metadata()` called `pipload::load_pip_data()` with an `alias` and a `pip_id`; that function has neither argument on any branch of pipload. The tests replaced the function with a stand-in that had them. A plain R error is not a recoverable class, so the run stopped. Fixed: both calls use `pipload::pip_read()`, which already has an argument-list test (`test-dependency-api-contract.R:27`). Read only, after the fix: `pip_read()` returns the 1991 and 2023 cleaned files with the hash the shared list records. | run log; `R/pd_metadata_refresh.R:63,101` at `bea6cb8…`; pipload `4ef0d90…` `R/load_pip_data.R:54-70` |
| F27 | Fifth run: the metadata step refuses every survey of this release. The CPI file has one row per survey and base year (2005, 2011, 2017, 2021). All 2,557 rows of base year 2005 have no value (172 countries; all 30 Colombia surveys); the other base years have none missing. `pd_validate_metadata_base()` refuses a measure with any missing value (`!anyNA(value)`). The check is from 2026-09-01 (pipdata `047df24`). The April release had the same CPI rows (2,557 of 2,557 missing for 2005), and the metadata it stored for this survey on 2026-08-07 holds the empty 2005 value. The test of the check pins four refusals (a measure absent, text, no names, duplicate names) and none for a missing value. Fixed 2026-12-10 by D11: pipdata `22bccf9b5add1c26e223b7161aeb2b73e8a17e7a`, `filter_aux_data()` leaves the 2005 round out of CPI and PPP; the check is unchanged. In the sixth run the metadata step passed. | run log `process-COL-one-survey-20261210T145337Z.log`; `R/pd_metadata_refresh.R:19-35`; `R/pd_aux_attr.R:195-202`; `tests/testthat/test-pd-metadata-refresh.R:267-281`; logs `diagnose-metadata-one-survey-20261210T145455Z.log`, `diagnose-cpi-missing-20261210T145556Z.log` |
| F28 | Sixth run: the price step saves its file and then its checkpoint refuses it: "Checkpoint clean_data does not match its committed receipt". The worker `pd_execute_deflate()` returned the versions of the cleaned file and of the metadata without their content hashes; `pd_assert_checkpoint_provenance()` (since `d302b42`, 2026-08-31) requires both hashes, and a missing one gives this message. Read after the run, the build record and the shared list agree on the cleaned file (`8682cf8f1f999284`, `8557c92f3dc5cb2a`), so the receipts were right and only the worker's answer was short. The test stand-in for the worker returns the hashes, so the tests passed (the F26 pattern). Fixed: pipdata `a01cb960474afce53a9de877b9b3cb560b7f53c0`, the worker returns `data_hash` and `metadata_hash`; its own test checks the four fields. Shown by the seventh run (the deflate checkpoint passed). | run log `process-COL-one-survey-20261210T160445Z.log`; `R/pd_deflate_pipeline.R:555-565`; `R/dependency_manifest.R:395-404`; `tests/testthat/helper-dependency-fixtures.R:601-611`; log `diagnose-checkpoint-one-survey-20261210T160735Z.log` |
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
| D7 | F20: fix `pd_reconcile_inventory()` so a checkpoint keeps the list's own columns, with a test that the column names do not change; then save one new version of the shared list and of the release inventory without the 418 extra columns. | Yes to both. The code fix is a package change on the same branch. The one-off save writes to the shared store, so it needs Andres's word; earlier versions stay. **Approved by Andres on 2026-12-09 ("D7 yes").** Done: pipdata `efe644d2` (two tests added); lists saved once, shared list `21a6c62919b112bb`, release inventory `3efd9a4728bf2fb7`, both 4,148 rows and 38 columns. |
| D8 | F18: add stamp's half-finished-save fix (pull request 25) to the stamp branch the run uses, and lengthen the wait for the folder rename (today 5 tries in 2 seconds). | Yes. Without the first, the next save of `COL_2011_GEIH_INC_GPWG` is expected to fail again (seen on 2026-12-08 with 7 files; not tried again today). **Approved by Andres on 2026-12-09 ("D8 yes").** Done: stamp branch `run/release-20261207-test` at `df67ba4b5a8ce37990a14acd008fbdbad62e1c97` = master + pull request 25 + `fix/snapshot-move-longer-wait` (`f52636f`: 10 tries, pause doubling to 8 seconds, about 47 seconds). stamp suite: 414 tests, 0 failed. |
| D9 | F19: a failed save of one survey is recorded and the run goes on with the other surveys, as it does for a survey that fails cleaning. | Yes. It follows "survey-level results do not depend on other surveys" (`SYSTEM_DESIGN.md`, section 9). It changes what a run does on a failed save and the tests that pin it, so it needs Andres's word. **Approved by Andres on 2026-12-09 ("D9 yes").** Done in pipdata `eb60d763`: clean step and metadata step (the price step already did it, `R/pd_deflate_pipeline.R:536-552`); the reason stamp gives is kept in the message. One existing test changed: `V10 crash restart matrix` in `test-pd-run-pipeline.R` expects `entity_failed`, before `fatal_uncommitted`, for a metadata save that failed; its other checks are unchanged. Four tests added. A survey whose save fails loses its pointers in the shared list for this release until a later run saves it (`pd_invalidate_failed_action()`), as a survey that fails cleaning does. |
| D10 | F24: save one new version of the shared list and of the release inventory in which the two `COL_2024_GEIH` rows have `welfare_type` "INC" (the fourth part of their output name). Nothing else changes. Script, read-only pass done: `repair-welfare-type-20261209.R` on the temp share. | Yes. Without it no run for Colombia can be planned (verified read only). It writes to the shared store, so it needs Andres's word; earlier versions stay. **Approved by Andres 2026-12-09 and done**: release inventory `a5c825503438dc15`, shared list `729c4a59ce8687d2`; besides the two cells, the save sets the list's pointer to the new release inventory, as every save does. |

| D11 | F27: how the empty 2005 CPI value gets through the metadata step. A: the check accepts a missing value inside a measure that has at least one value; it still refuses a measure that is absent, not numeric, unnamed, duplicated or all missing. B: pipdata leaves out a base year without a value when it builds a survey's CPI values. C: pipaux stops writing CPI rows for a base year without values, and the release's CPI file is rebuilt. | A. One condition in one function, no existing test expectation changes, and the stored metadata is what April stored. It loosens a check in package code, so it needs Andres's word. **Decided 2026-12-10 (Andres, in chat): not A. The 2005 round is excluded altogether by a fixed rule; PIP uses 2011, 2017, 2021 and later rounds. The check stays strict.** Done as B with a fixed rule in pipdata (`22bccf9…`, one function, `filter_aux_data()`), for CPI and PPP. One existing expectation changed with it: the stored metadata in `test-one-survey-upstream-acceptance.R` loses its 2005 elements (that test runs only on the Windows server; not run). |

## Out of scope

- Sending a release to the API, and any check at that door.
- Validating or processing all countries.
- How a release uses an older version of a survey on purpose. (The newest
  version rule itself came into scope with D5.)
- Windows and server runs.

## Later

- On the record (Andres, 2026-12-10): a PPP round that is kept may one day
  have CPI values for some countries and not for others. Not seen yet.
  Today the metadata check would refuse each survey without a value, list
  it as an error, and go on with the others. Whether that is the wanted
  behaviour (refuse the survey, or leave that round out for that survey
  only) is to be decided when it happens.
- The 2005 rule lives in pipdata (`filter_aux_data()`). The auxiliary files
  still carry 2005 rows (CPI without values, PPP with values). Whether
  pipaux should stop writing them is for the team.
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
- F24: a row of the shared list without a key stops the planning of the
  whole run. It could be reported and skipped, as for F9.
- F24: the clean checkpoint does not write `path_data`, `size_bytes_data`,
  `created_at_data`, the recode version, the auxiliary hashes or the `*_dlw`
  fields of a row. Whether the list should hold them, and who writes them,
  is part of Question 5 of `notes/survey-data-flow.md`.
- F25: fixed 2026-12-10 (pipdata `2949f67…`).
- D8: if the share still refuses a folder move after 47 seconds, copy the
  files into the version folder instead of renaming the folder.
- The empty folder `versions/snapshot-152dcbf6ed7` of
  `COL_2011_GEIH_INC_GPWG` (left by the second run) is still there. Removing
  it needs Andres's approval; it does no harm.
- stamp: `fix/snapshot-move-longer-wait` (`f52636f`) has no pull request and
  no NEWS line yet.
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
- After the seventh run: one survey has gone through the three steps and
  their checkpoints. NOT RUN: the metadata and price steps for the other
  48 Colombia files, and for any other country.
- A run of one survey saves three versions of the release inventory and
  three of the shared list (one per checkpoint), also when no file
  changed. How many a run of 49 files saves was not counted.
- In the seventh run the clean step computed the file again although
  nothing changed (F25), then skipped the save.
- The sixth run's metadata checkpoint added the three price-adjustment
  columns to the shared list (`version_id_deflated`,
  `content_hash_deflated`, `deflated`), empty for every row.
  `compare-published-COL.R` took the newest version in the price-adjusted
  store and says so; after a run that passes the checkpoint it will take
  the version from the shared list.
- Answered by the seventh run: the price-adjusted version saved by the
  sixth run (`2e1eef30d308b4e2`) was reused and is now in the shared list.
- The static check after F26 looked at argument names, not at what a
  function returns; F28 is of the second kind. The other two workers
  (clean, metadata) passed their checkpoints in real runs.
- The upstream acceptance test whose expectation changed with D11 needs
  the Windows E: drive; it was skipped on the Mac (4 of 4 skipped).
- The in-memory mean differs from the published one by -0.0086%, close to
  the 0.01% limit. Cause not looked for (published CPI 1.2598124863, here
  1.259812; published PPP 1506.5522460938).
- `pd_deflation()` with the three auxiliary tables (the review's path 2)
  stops with "object 'ppp_data_level' not found"; not followed up.
- The fifth run's result line counts 2 selected steps; the plan had 3. The
  price step is not listed as blocked. Not followed up. (The sixth run's
  line counts 3.)
- F25, one more fact: the read-only plan gives the clean step the reason
  `output_drift`, old `717f1e2b4ff2c1d6`, new `2a6875fe9ff28a70`. Neither
  is the content hash of the stored file (`8557c92f3dc5cb2a`).
- A static check of pipdata's calls to the other PIP packages (164 calls,
  named arguments against the installed functions) found only F26. It does
  not check arguments passed by position or what a function returns. It
  also lists `wbpip::md_clean_data`, `pipaux::compare_aux_releases` and
  `pipaux::compare_aux_vintages` as not exported; not followed up (the
  clean step runs).
- F25 in the fourth run: all 49 files were cleaned again (24 minutes) and no
  save was needed. Cause still UNKNOWN.
- One survey: `run-release.R process --survey=<file>` (done 2026-12-10).
  It takes the name of the validated file, not the output name. A run with
  it reports the other surveys of the country as "processed before, not
  validated now" (48 for Colombia); they are left as they are.
- On 2026-12-09 the main branches of pipdata, pipload, pipfun, pipaux, wbpip
  and stamp moved by documentation commits only (0 code lines in `R/`,
  checked by diff). The run library pins commits and is unaffected.
- UNKNOWN: why the share refused the rename for one save out of 66 in the
  second run. The third run made 81 saves (27 survey files, 27 of each
  list) and none was refused; whether the longer wait was ever needed is
  not in the log.
- D9 was not exercised by the third run (no save failed). It is covered by
  unit tests only.
- The full pipdata suite was not rerun after the one-line label change in
  `test-pd-run-pipeline.R` at `eb60d76…`; it was rerun at `278e0b3…` and
  `bea6cb8…` (724 and 726 tests, 0 failed, the baseline's 45 errors).
- UNKNOWN: what a rerun does with the half-finished save of
  `COL_2011_GEIH_INC_GPWG` on the installed stamp; not tried.
- The one existing test that sends a missing welfare value through the
  clean step (`test-m2-one-survey-acquire-format.R:598`, Case A) needs an E:
  drive and does not run on the Mac. Its input also has an infinite value,
  so by reading it still expects a refusal; that was not executed.
