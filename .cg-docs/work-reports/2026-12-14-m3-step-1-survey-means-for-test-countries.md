---
type: work-report
schema: 2
title: "M3 step 1: survey means for test countries"
date: 2026-12-14
status: in-progress
size: standard
plan: .cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md
---

# M3 step 1: survey means for test countries

## Asked

Andres, 2026-12-14: "/cg work on the approved Plan .cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md, starting with slice S1." Priority: "processing first (S1-S4), the mean comparison after (S5-S6)." Done for this session: "S1 to S4 checks pass (C1 to C5), or a stop is reported with its message."

Goal of the Plan: every survey in scope (PFW rows with `inpovcal == 1` of COL, JPN, BGD, CHN and the country S1 finds) has a price-adjusted file in release `20261207_TEST`, or a reason it has none, with each stage's start and end time recorded; then a status line per survey and module, PASS, FAIL or NOT RUN against the public PIP mean at 0.01%, and a summary.

Restatement: this session runs S1 to S4 in order. S1 writes the countries file by code; S2 changes pipdata so a missing or NA price value does not stop the run; S3 writes the status tool and its synthetic test; S4 lets `run-release.R` read the countries file and log stage times, then runs A1 (check, validate, process) once Andres names the fifth country as not Confidential. S5 and S6 come after.

## Risk

S1: personal no (PFW, CPI, PPP and PCE are Public auxiliary tables, no person data); irreversible no (writes two new files under Git); interface no (new script and new file; nothing else reads them yet); choice no (R1 states the rule and the plan's choice rules settle the details, D1 and D2); no-check no (C1).

S2: personal no (synthetic test fixtures only); irreversible no (a new pipdata branch, local); choice no (R2 states the rule). S2 is stopped before any change: C3 fails on the unchanged pipdata (D5).

S3: personal no (synthetic fixtures written in the test); irreversible no; interface no (new script; S4 adds the conditions file it reads); choice no (R3 and the plan's choice rules; D6 to D9); no-check no (C4).

S4: number no (the code adds times and a conditions file; no estimate); personal no; irreversible no (appends to files under kilo_temp, which a rerun rewrites); interface yes (`run-release.R` gains two options and writes two files); no-check no (C5, after run A1). Reads: the release's survey lists (Official Use Only, cleared), PFW (Public), kilo_temp/m3-step1 (Official Use Only, cleared).

## Changed

| File | What changed and why |
|---|---|
| `tools/release-run/find-missing-price.R` | S1, new: counts surveys in scope with and without a CPI, PPP and PCE value and picks the fifth test country by R1's rule. |
| `tools/release-run/m3-test-countries.txt` | S1, new: written by the script; COL, JPN, BGD, CHN, BRB. |
| `tools/release-run/survey-status.R` | S3, new: the status table and its summary (R3), in a processing mode (C5) and a means mode (C7). |
| `tests/release-run/test-survey-status.R` | S3, new: 26 tests on synthetic tables built in the file (C4). |
| `tools/release-run/run-release.R` | S4: `--countries-file=<file>` takes the country codes from a file; `--times=<file>` appends each stage's start and end time, and with it `process` writes `process-conditions.csv` beside the times for the status tool. A failed stage still gets its time row, then stops as before. |

## Checks

| Check | What a failure of it would show, and what it does not look at |
|---|---|
| C1 | Fails when the counts do not add up to the scope, a named country has no survey in scope, no fifth country exists, or the file read back is not the five. It does not catch a wrong rule inside the script, since the same code applies and checks it (round-3 finding, contract, plan:46; see D3). |
| C3 | The whole pipdata suite, a regression check. Fails on the unchanged branch today (records `0005`, `0006`; D4, D5). |
| C5 | Fails when a survey in scope has no line, a line with no price-adjusted file has no reason, or `validate` or `process` has no start or end time. Not verified yet: it needs run A1 (record `0012`, before the change). |
| C4 | Fails when an error case of R3 does not make the tool report a problem, or a correct table does; covers the recorded mean beside a newer one, GPWG beside HIST, HIST and BIN, both welfare types, a reporting year that differs from the survey year, the 2021 PPP column, a GROUP survey, no published row, and stage times. It does not read real files: the loaders (`load_*()` in the script) are run only by C5 and C7. |

## Evidence

Code records each run of a check: its command, its exit code, its verdict, a digest of what it printed and the commit. `cg.py evidence` with this file as `--report` lists the records. They hold digests and counts and never data, and this file holds no data either.

- Digest of each output file the change produced or moved: S1: `tools/release-run/m3-test-countries.txt` is new (no baseline); its digest is in the commit of S1.
- S3: three broken copies of the tool (no GPWG preference; tolerance 1%; newest mean instead of the recorded one) each make C4's test file exit with an error (ad hoc record `0010`).
- S4: a round trip on made-up values, `write_stage_time()` and `condition_rows()` from `run-release.R` into the status tool's readers (ad hoc record `0014`). `run-release.R` itself was not run: each stage of A1 needs Andres's yes.
- Validation, for a number: S1: C1 record `0003` printed 2542 surveys in scope, 93 countries and 309 surveys lacking a value. The intent's earlier figure, 354 PFW rows in 60 countries (`notes/survey-data-flow.md:161-163`, 2026-12-09), used another definition (rows without a CPI or PCE match, any base year), so the two are not compared; no independent count exists for this definition.

## Not checked

- Stopped on 2026-12-14 after S4's code. S1 and S3 are done (C1 and C4 verified). S2 has not started: C3 fails on the unchanged pipdata (D5), and the plan leaves that to Andres. S4's C5 waits for run A1 and for S2 (D12). S5 and S6 were not started: Andres set S1 to S4 as this session's scope.
- C2 was not run: its test file does not exist until S2.
- No real-data stage was run: A1, A2 and A3 need Andres's yes, each run.
- `run-release.R` was not run after the change; only its new functions, on made-up values (record `0014`).
- The status tool's loaders (`load_scope()`, `load_valid()`, `load_processed()`, `load_record_means()`) have not read the release; C5 and C7 do that.
- `.cg-docs/verification.md` names the summary `status-summary.csv`; the tool writes `<out>-summary.csv` (`status-processing-summary.csv`, `status-means-summary.csv`). The profile is a draft and was not edited (not in the slices' files).
- The note "no weight variable: equal weights" (R3) is not written (D9).

## Noticed but not touching

- PPP table of `20261207_TEST`: `ppp_default` is TRUE for the 2017 round, not 2021 (seen in the column summary while writing S1). The means of this plan are read at `welfare_ppp_2021_01_02`, so S1 to S4 do not depend on it; whether any stage uses the default round is not checked.

## Decisions

Each choice the work made alone, and each action it took outside its files, with how to undo it. D1, D2 and so on number the decisions; A1, A2 and so on number the actions that cannot be undone, in the order of the `tier` records that stop for them, and each A row names its record. A row cites by its ID (F1, O1, K1) or its pointer each finding of the review that `route` decided, each P0 or P1 finding still unfixed, each finding of the `ownership` verdict and each flag of `record` that `route --stage sign-off` decided. A row that cites a finding decided `amend` or `dispute` has ★★ at the start of its "Decision or action" cell, and an `amend`'s says that it is a proposed amendment. Change no row after the human's reply: it holds for the list as it then read.

| ID | Decision or action | The options, and the choice with its reason | How to undo it |
|---|---|---|---|
| D1 | S1: what "a value is present" means | Options: any PPP round and any CPI year, as pipdata's `filter_aux_data()` takes them (`R/pd_aux_attr.R:135-185` at `5b410d2`); or only the 2021 base the release uses. Chosen: CPI at `cpi_year` 2021, PPP at version `2021_01_02` (`ppp_year` 2021, `v1`, `v2`), PCE at the survey year; present when the key has a row and none of its rows is NA. Reason: the goal is a mean in 2021 PPP, and the round-3 finding on plan:34 (domain-lenses, P2) says a survey with an older PPP only would reach the comparison with no 2021 mean. | Edit the filters in `find-missing-price.R` and rerun C1. |
| D2 | S1: candidates for the fifth country | Options: all countries lacking a value, or those other than COL, JPN, BGD, CHN. Chosen: the others, since R1 adds "a fifth country". | Remove the `NAMED_COUNTRIES` filter and rerun C1. |
| D3 | Round-3 finding on plan:46 (contract, P1): C1 is checked by the script that applies the rule | Options: add a fixture test of the rule (a new check: an amendment the plan's yes does not cover), or keep C1 as approved. Chosen: keep C1 as approved; the rule is 12 lines and its result is printed with the full country table in the C1 record, so a reader can check it. Proposed amendment: a fixture test of the rule. | Add the test after an approved amendment. |
| D4 | C3 and C2 run with `R_LIBS` set to the release library, then the dev library (`~/Library/Application Support/pipsystem/R/arm64/4.6/main:.../dev`) | The first run of C3 (record `0005`) loaded no test: pipdata's dependencies are not in R's default library. Options: change the command (an amendment), or give R the libraries the release uses, in the order `use_main_library()` sets (`tools/release-run/main-library.R:15-27`). Chosen: the environment; the command text stays as approved. | Run without `R_LIBS`. |
| D5 | S2 stopped: C3 fails on the unchanged pipdata `5b410d2` (record `0006`) | The plan: "Run first on the unchanged branch; if it fails there, S2 stops and Andres decides." Failures: `test-m2-engine-authority.R`, 9 errors, `nzchar(run) is not TRUE` (the setting `PDM2_RUN`, the folder of a recorded run, is empty here; lines 26 and 349); `test-dependency-manifest.R:39`, 1 error, "The same-host lease owner process is still alive." Both look tied to this machine (inferred, not proven). Waits for Andres (final report). | Nothing changed. |
| D6 | S3: fixtures | The plan lists `tests/release-run/fixtures/`. Chosen: build every fixture as a literal table inside the test file, as the round-3 determinism finding on plan:90 asks; the folder is not created. | Move the tables to files. |
| D7 | S3: where reasons come from | Options: the tool recomputes "no CPI value" from the auxiliary data (as S1 does), or reads the conditions the `process` stage reports. Chosen: the conditions, saved by `run-release.R` as `process-conditions.csv` beside the stage times (S4), so a reason is what `process` said; the tool adds only "GROUP file: synthetic data not built yet" and "no valid file in the validation list". A file with no price-adjusted version and no reason makes the tool fail. | Recompute the reasons in the tool. |
| D8 | S3: reporting level of a file | Round-3 finding on plan:35 (domain-lenses, P3): R3 names no source. Chosen: PFW `reporting_coverage` (COL has 4 surveys with `urban`, seen in the column counts). | Change `load_scope()`. |
| D9 | S3: the note "no weight variable: equal weights" | No file or condition says when it applies, and the round-3 finding on plan:26 reads the pinned code as stopping on a missing weight. Chosen: not written; a `process` condition about weights would appear as a note. Gap in the final report. | Add a source and the note. |
| D11 | S4: installing S2's pipdata | `install-main.R` installs pipdata from GitHub by commit ("This commit must be pushed before the install can find it"), and a push needs Andres. Options: push the new pipdata branch; or install from the local worktree's Git at the pinned commit (`remotes::install_git`), which records the same commit in the library. Chosen when S2 resumes: the local install, so no push is needed for step 1; a push stays with Andres. | Install from GitHub after a push. |
| D12 | S4 stopped at C5 | C5 needs run A1 (`check`, `validate`, `process` for COL, JPN, BGD, CHN, BRB), which waits for Andres. `process` also needs S2: BRB has no PCE value, and today a survey in the run with no PCE row stops the whole `process` stage (pipdata `R/dependency_inputs.R:353-358` at `5b410d2`). The validation list holds Colombia only (counts read for S3), so `validate` will likely report JPN, BGD, CHN and BRB files missing, which is A2 (`download`). Code committed as a checkpoint. | `git revert` the S4 commit. |
| D10 | S3: modules with neither GPWG, HIST nor BIN (for example ALL alone) | R3: "else the one present". Chosen: each module present gets its line. | Change `pick_modules()`. |

## Final report

<written last, for the human: the table of predictions and results, the misses first; what was done against each slice, the slices blocked and why; the table of verdicts that conformance --table prints; and the one question, which one reply answers as grilling.md lists>
