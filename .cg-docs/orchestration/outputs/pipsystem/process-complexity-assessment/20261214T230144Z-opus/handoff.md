---
schema: pip-handoff-v2
project: pipsystem
task: process-complexity-assessment
run: 20261214T230144Z-opus
status: completed
updated: 2026-12-14T23:55:00Z
owner: independent reviewer (Opus sub-agent, read only)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 90522f3b0b960618bb273114c9d6859352d10317
plan: .cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md (read, not changed)
next: Andres reads the verdict, the table and "Smallest path", then answers the four questions in step 0; the main session writes a one-page plan from his answers.
---

# Are we overcomplicating PIP? Third review, against the narrower goal

## Summary/verdict

Yes, overcomplicated. Most of the weight is in the process: for the current
114-line plan there were 15 review runs and 71 findings, plus a second set of
records (the cg records) on top of the handoffs. The other part is scope: about
840 of the 1,170 new lines of R serve the mean comparison, which the new goal
sets aside. The code needed for the new goal is small. But one fact changes the
plan: **today a missing CPI, PPP or PCE row stops even the formatting step**,
not only the price adjustment (fact 4a). So the first code change is to make
formatting run without prices. Everything about means, published PIP and the
fifth country can wait.

Words used below: a **store** is a folder that `stamp` manages; it keeps every
version of every file saved there. The **clean step** is pipdata's name for
"format and validate" (design stage 3). **Deflate** means converting welfare
from local currency to PPP dollars (stage 4). A **fixture** is small made-up
data used in a test.

### What exists or is planned, marked for the new goal

| Item | Mark | Reason, in one line |
|---|---|---|
| S1 fifth country (BRB) and `find-missing-price.R`, `m3-test-countries.txt` | Keep as done; BRB postponed | Done (C1 passed). BRB was chosen to test a missing price, which is about deflation; its Confidential status is still unanswered. |
| S2 missing CPI/PPP/PCE gives "NOT RUN, no CPI value" at the price steps | Replace with a smaller change | The new goal needs no price at all, but today the clean step looks up prices before it saves (fact 4a). Make the clean step run without prices; keep the NOT RUN rule for the deflation talk. |
| S3 status tool `survey-status.R` (483 lines) and its test (353 lines) | Keep the processing part, change two rules; postpone the means part | As written it counts only price-adjusted files (`survey-status.R:339-350`) and drops ALL when GPWG exists (`:57-68`). The new goal needs "cleaned file saved" for GPWG and ALL. |
| S4 countries file and stage times in `run-release.R` | Keep (done) | Small; already used tonight for `check` and `validate`. |
| S5 published means (`get-published.R`, not written) | Postpone | Comparing means is estimation, out of scope now. |
| S6 means, record, status table with PASS/FAIL | Postpone | Same reason. |
| C1 counts and fifth country | Keep (done) | Passed, record `0003`. |
| C2 test for missing prices | Keep, reworded | New wording: on fixtures with no CPI, PPP or PCE row, the clean step still saves the cleaned file. |
| C3 full pipdata test suite before any change | Change; needs Andres | It fails on unchanged code with 10 errors that look tied to this Mac (`PDM2_RUN` not set; a lease test). Record them as the known starting point; run the tests the change touches, and the full suite before merge. |
| C4 synthetic test of the status tool | Keep (done); update with S3's two rules | Cheap; it already caught three broken copies (record `0010`). |
| C5 every survey has a saved file or a reason, plus stage times | Keep, reworded | This is the core check of the new goal: every survey and module (GPWG and ALL) in scope has a cleaned file or a reason. |
| C6 published means file | Postpone | Estimation. |
| C7 means status table | Postpone | Estimation. |
| `run-release.R` | Keep | The one entry point for every stage; prints every error. |
| `survey-status.R` | Keep, adjusted | See S3. |
| `process-dry-run.R` (219 lines, clean step without writing) | Postpone | A real one-survey run is faster and stamp keeps old versions (second review, recommendation 4). Use only if a clean fault hits many files. |
| `surveys-dry-run.R` (97 lines) | Postpone | Colombia is written into it (`surveys-dry-run.R:13`); validation already ran for the four countries. |
| `repair-downloads.R` | Keep, unused | One-off repair from 2026-12-08; no work needed. |
| `install-main.R`, `main-library.R` | Keep | Pinned package versions make each run reproducible. |
| `tools/pipsys/` (`pipsys.R`, 1,889 lines) | Keep as is, no new work | Coordination tooling, not on the path to saved data. |
| `compare-published-COL.R` (on the temp share) | Postpone | Estimation. |
| cg playbook: brainstorm, plan, 5 reviewer viewpoints x 3 rounds, approval file, evidence JSON per check, work report | Lighten | See "Process weight". One-page plan, one review round, results in one handoff. |
| Predictions table in the plan | Drop for this goal | Andres: "predictions are completely unnecessary" (plan:59). |
| Data register table | Keep | Already answered; one table. |
| One living handoff per task | Keep, shorter | Since 2026-12-11 there is one handoff per task, but each runs 160-306 lines. |
| cg work report next to the handoff | Drop one of the two | They repeat each other (work report:31-91 and handoff:21-58 hold the same slices, checks and decisions). |
| ClickUp | Keep, one comment per milestone or per day | The protection is the handoff and Git; ClickUp is for tracking. |
| Approval before each real run that writes the shared stores | Keep | Gate in AGENTS.md; the scoped "rerun after a plain fix" approval is already in place (user memory). |
| Approval for commits, pushes, merges | Keep | Gate in AGENTS.md:33. |
| No change to a Decided design item without approval | Keep | Needed: option B and the folder rule touch Decided items (fact 4b and "Deflation talk"). |
| Confidential check before reading a new country | Keep | Protects private data; BRB still open. |
| Stop rule "if C3 fails before the change, S2 stops" | Replace | See C3. It stopped S2 for 10 errors unrelated to S2. |
| Setup card with nine labels for every command offered to Andres | Lighten for this goal | Useful for prompts pasted into another tool; heavy for a one-line `Rscript` command (ORCHESTRATOR.md:85-125). |
| Minimal first, no fabrication, full SHAs | Keep | They are the right rules; the problem is that they are not applied to the process itself. |

## Repositories read

All read only. Nothing installed, no tests run, no survey file opened.

| Repo | Path | Branch | Full SHA | Uncommitted |
|---|---|---|---|---|
| pipsystem | `/Users/acastanedaa/Developer/pip/pipsystem` | `plan/m3-widen-to-all-surveys` | `90522f3b0b960618bb273114c9d6859352d10317` | ` M .cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not used); the step 1 handoff changed during this review (re-read) |
| pipdata (release worktree) | `/Users/acastanedaa/temp/pip-release-20261207/pipdata` | `feat/process-what-we-have` | `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f` (as expected) | none |
| pipfun | `/Users/acastanedaa/Developer/pip/pipfun` | `PROD` | `a5b8ca60d180921a373080f6a1da0299ebc2629f` (the commit pinned in `install-main.R:55`) | none |
| wbpip | `/Users/acastanedaa/Developer/pip/wbpip` | `PROD` | `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` | none |
| pipster | `/Users/acastanedaa/Developer/pip/pipster` | `PROD` | `1a3555647f7389f0e7e19ac24abba959181970e0` (pinned, `install-main.R:45`) | none |
| pipaux | `/Users/acastanedaa/Developer/pip/pipaux` | `fix/m2-aux-validator-checkpoint` | `456cdd4bbb038f5df342754db1118b0d6c6ff3ee` (the run uses `aa712fbc13…`, per the step 1 handoff) | none |
| pipload | `/Users/acastanedaa/Developer/pip/pipload` | `feat/m2-stamp-adapter` | `83a187acb402477faa97f574aef5907bf6262f67` (grep only) | none |
| pipfaker | `/Users/acastanedaa/Developer/pip/pipfaker` | `main` | `5070978187e569bf8815e6514657d9ac57145942` (grep only) | none |
| dlw | `/Users/acastanedaa/Developer/pub-Rpackages/dlw` | `master` | `b10f184ec68366fbb20f1a7c4454847dd33abe63` (grep only; the run uses `5315636f9a…`) | none |

## Process weight

**What M3 has produced so far** (`git diff --numstat 98235a6 HEAD`, from the M2
merge to now):

- R: 1,169 lines added in 4 files. Of these, 836 (`survey-status.R` 483, its
  test 353) build the status and mean comparison; 197
  (`find-missing-price.R`) pick a country to test missing prices. Under the
  new goal most of that is for later.
- Records: 1,542 lines in 26 files (Markdown 975, JSON 552, JSONL 15). Plus
  three handoffs (166, 238 and 84 lines).
- Surveys: none formatted yet in M3. Tonight's `validate` took 2 minutes 18
  seconds (23:02:14 to 23:04:32 UTC) and validated 97 new files for BGD, CHN
  and JPN (step 1 handoff:69).

**The plan review.** The review record
(`.cg-docs/conformance/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.jsonl`)
holds 15 independent reviewer runs: five viewpoints (contract, governance,
determinism, domain, simplicity), three rounds, 71 findings, all FLAG, for a
114-line plan. The simplicity reviewer asked three times to split the plan
(lines 5, 9, 13 of that file) and to reuse what exists
(`pd_completeness_report()`, `compare-published-COL.R`). The plan was not
split, and S3 wrote a new 483-line tool.

**The evidence records.** Each check run writes a JSON record with a
fingerprint of what it printed, not the text (14 records). Example: decision
D3 says a reader can check the fifth-country rule from "the full country
table in the C1 record" (work report:81). Record `0003` holds only the
fingerprint of that table (119 lines, 6,001 bytes), so no one can read it.
The cost buys little.

**What actually protects against the almost-irreversible failures** (AGENTS.md
"Minimal first", rule 2, lines 47-62):

| Failure | What protects now | Needed for this goal? |
|---|---|---|
| Loss of data, work or Git history | stamp keeps every version; Git; approval for `reset --hard` and the like | Yes. Keep. |
| Wrong numbers published | Nothing is published in this goal: no means, no API | The 0.01% comparison is not needed now. |
| Credentials or private data exposed | No household rows in Git, handoffs or fixtures; Confidential check per country | Yes. Keep. |
| Changes to production or shared branches | Approval before real runs that write the shared stores; approval for commits and pushes | Yes. Keep. |

Everything else (the review rounds, evidence JSON, work report, predictions,
setup cards for one-line commands, per-run ClickUp comments) protects against
failures that Git or a rerun can undo. Under Minimal first these are optional.

**Recommended lighter form** (recommendation only; nothing changed):

1. One-page plan for the new goal: goal, 4-6 steps, one check per step, the
   gates. No predictions table. The data register stays as one table.
2. One review round, two viewpoints (simplicity and contract), before
   approval. Not three rounds of five.
3. One living handoff per task, about 60 lines, updated in place. It records
   each check as "command, exit code, one-line result". No separate evidence
   JSON and no separate work report. If `/cg` is used, let its work report be
   the record and make the handoff a short pointer to it, not a copy.
4. ClickUp: one comment per milestone or per day.
5. Keep the four gates in the table above. Approval for real runs stays per
   run, with the scoped "rerun after a plain fix" approval already adopted.

Approval needed: items 1-4 change how AGENTS.md and the cg setup are used, so
Andres decides. Item 5 changes nothing.

## Facts for the next plan

### 4a. Can pipdata format and save GPWG and ALL without CPI, PPP or PCE?

**No, not today.** A missing price row stops the formatting step itself, in
two places:

1. **During cleaning.** `pd_execute_clean()` builds the price metadata before
   it saves the cleaned file: `pd_aux_attr()` at `R/pd_process_data.R:250`,
   save at `:257`. `pd_aux_attr()` looks up CPI, PPP, population, GDP and PCE
   and aborts "Missing exact <measure> projection." when a row is missing
   (`R/pd_aux_attr.R:45-55,99-102`). That error class
   (`pipdata_dependency_input_missing`) is not in the list of errors that
   only fail one survey (`R/pipeline_stage_cores.R:132-136`). So the error is
   passed on (`R/pd_process_data.R:293-294`), the clean loop stops at that
   survey (`R/pipeline_stage_cores.R:165,251-263`), and the metadata and
   price steps do not start (`R/pd_run_pipeline.R:687-694`). Surveys cleaned
   earlier in the same run stay saved.
2. **When planning a rerun.** Before cleaning, planning works out the price
   inputs of every survey in scope that already has a cleaned file
   (`R/pd_run_pipeline.R:607` → `R/dependency_execution.R:352` →
   `pd_snapshot_current()` at `:760-797` → `R/dependency_inputs.R:350-361`).
   That call is outside the run's error handler, which starts at
   `R/pd_run_pipeline.R:661`. So on a rerun a missing price stops the whole
   `process` stage before anything is cleaned (by reading; not run).

This corrects the earlier reading, which said the stop comes "once it has a
cleaned file" (plan handoff
`m3-plan-first-piece/20261214T145110Z-code/handoff.md:40-44,138-152`).

The price metadata made in the clean step is used only to check that the
file names match (`R/dependency_inputs.R:609-621`). The metadata step
computes it again (`R/pd_metadata_refresh.R:77`). Planning loads auxiliary
tables only for the measures it is asked for
(`R/dependency_execution.R:323-325`). So a "clean only" option that asks for
PFW alone and stops after the clean stage should remove both stops (inferred;
needs a fixture test). `pd_run_pipeline()` has no such option today
(`R/pd_run_pipeline.R:472-483`).

Whether any survey of COL, JPN, BGD or CHN lacks a price row is UNKNOWN. C1
printed the table but its record keeps only a fingerprint. The step 1 work
named only BRB as lacking a value (work report:89, D12).

### 4b. Where GPWG and ALL are saved today, and what the design decides

- **Today: one folder for all modules.** The clean step saves every cleaned
  file to the store `pip` (`R/pd_process_data.R:257`). pipfun maps `pip` to
  `<pipeline>/pip_repository/pip_data/surveys`
  (pipfun `R/working_release.R:276,507`), and this folder is shared by all
  releases (it is not in the release-specific list, `:514-519`). GPWG, ALL,
  HIST, BIN and GROUP files sit side by side, told apart only by the last
  part of the name, for example `COL_2001_ECH_INC_ALL`
  (`notes/survey-data-flow.md:126`). The clean step keeps every column of an
  ALL file; it only reorders them (`R/pd_dlw_clean.R:590-640`).
- Price metadata: store `pip_meta`, one folder per release
  (`pip_data/surveys_metadata/<release>`, pipfun `R/working_release.R:284,508,514-519`).
  Price-adjusted files: store `pip_deflated` at `pip_repository/pip_deflated`,
  shared, all modules together (`R/pipeline_context.R:150-168`).
- **Design.** Decided: "Both modules are processed for every survey that has
  them" (`SYSTEM_DESIGN.md:133`). Decided, stage 9: "The ALL module is
  cleaned and saved separately for Table Maker" (`SYSTEM_DESIGN.md:173,198`).
  The text does not say whether "separately" means a separate file or a
  separate folder. Today each module is a separate file in one folder. If
  Andres reads it as "own folder", today's code does not meet it. Changing
  the wording of that Decided item needs his approval.
- The other modules: the new goal names folders for GPWG and ALL only. Where
  HIST, BIN and the GROUP synthetic files go is an open question for Andres.
  Recommended: one folder per module, one rule for all.

### 4c. Is synthetic data for GROUP surveys built anywhere?

**No, not in the new pipeline.**

- wbpip has the method: `sd_create_synth_vector(welfare, population, mean,
  pop, p0, nobs = 1e5, selected_model)`. It picks the better Lorenz fit and
  needs the **mean** as an input (wbpip `R/sd_create_synth_vector.R:1-33` at
  `ae0d393…`). It is internal, not exported. No code in pipdata, pipster,
  pipload, pipaux or pipapi calls it (grep over each `R/` folder). The
  brainstorm found the same (`.cg-docs/brainstorms/2026-12-11-m3-widen-to-all-surveys-what-comes-first.md:131`).
- pipdata's clean step for GROUP files only puts the points into one
  standard form (`wbpip::gd_clean_data()`, `R/pd_wbpip_clean.R:60-75,120-134`).
  It stops for a file with no `gd_type` (`:84-109`; that is F16, three old
  files).
- pipster fits Lorenz curves (`R/pipgd_params.R`, `R/pipgd_lorenz.R`) but
  has no synthetic-data function.
- The mean: pipaux's `gdm` table has `survey_mean_lcu`, the mean in local
  currency (pipaux `R/aux_gdm.R:102,219`). Its period is UNKNOWN: the line
  that converts it to daily values is commented out (`:231`). pipdata does
  not load `gdm` today (`R/pd_run_pipeline.R:1` lists pfw, cpi, ppp, pop,
  gdp, pce). Whether `gdm` is in the `20261207_TEST` auxiliary folder is
  UNKNOWN.
- The current production pipeline (the `targets` project) probably builds
  it. That code is not in a registered repository and was not read: UNKNOWN.
- Means and the release record skip GROUP files today
  (`R/pd_survey_means.R:124-131`, `R/pd_release_record.R:396-400`).

Note for the deflation talk: built in local currency with the `gdm` mean,
synthetic data need no CPI or PPP (inferred from the inputs above).

### 4d. Checks, validators and logs that already exist

- **Download.** `pipdata_dlw_process(get_dlw_data = TRUE)`
  (`tools/release-run/run-release.R:263-273`). It compares the datalibweb
  catalog with what is saved and downloads what is new
  (`R/pipdata_dlw_compare.R`, 1,322 lines; `R/pipdata_get_gmd.R`, 1,578
  lines). Its log is saved as a versioned file in the store `dlw_meta`
  (`R/pipdata_dlw_process.R:473-482`).
- **Validate.** For each file: load it, read its stamp record, then run the
  module's rules (`R/pipdata_validate_gmd.R:569-640`). The rules are in one
  file, `inst/extdata/validation_spec.yml` (448 lines), with sections for
  GPWG, GROUP, BIN, HIST, ALL, ASPIRE and L (lines 14, 89, 158, 219, 282,
  344, 389). The rule helpers check numbers, urban and gender codes, values
  above zero and required variables (`R/pipdata_dlw_validation.R:817-1002`).
  A file that fails is not used (Decided, `SYSTEM_DESIGN.md:231`). Tonight:
  97 of 97 new files valid (step 1 handoff:69).
- **Format (clean).** Welfare is turned into local currency per day
  (`R/pd_dlw_clean.R:200-215`; line 215 divides by 365). After the rows with missing
  or negative welfare are dropped, `check_wlf()` refuses a file with no row
  left (`:236`). Before saving, `pd_validate_clean_output()` checks that the
  table is not empty, welfare and weight are finite numbers, weights are not
  negative and sum above zero, the identity fields are set, and `area` exists
  when needed (`R/pd_dlw_clean.R:667-769`). Errors of one survey are recorded
  and the run goes on (`R/pipeline_stage_cores.R:132-136,176-207`); others
  stop the stage.
- **Completeness.** `pd_completeness_report()` lists the surveys PFW names
  that are not available, and the reverse (`R/pd_completeness_report.R:51`).
  `run-release.R` prints it before and after `process` (`:295,323-330`).
- **Logs and summaries.** pipfun's log `pipdata_log` (`pipfun::log_add`, for
  example `R/save_pip.R:67`). An end-of-run result table
  (`R/pipeline_run_result.R`), as the design asks (`SYSTEM_DESIGN.md:233`).
  `log_report()` writes a Markdown summary of download, validation,
  processing and price steps (`R/log_report.R:1-64`). `run-release.R`
  writes stage start and end times and, for `process`,
  `process-conditions.csv` (S4).
- **Status by survey.** `survey-status.R`, processing mode (C5), with the two
  limits named under S3.
- **One weak check found.** 50 of 288 validation rows carry the checksum (a
  fingerprint of a file's content) of empty input (step 1 handoff:72).
  pipdata does not compute that checksum: it takes the `Checksum` column from
  the datalibweb catalog and allows empty values
  (`R/pipdata_dlw_compare.R:141-144,508-512`). So the value most likely comes
  from datalibweb (inferred). This does not match the step 1 handoff's guess
  that the checksum is taken on a folder. A new DLW version has a new file
  name, so it is still found. Only a change that keeps the same name would be
  missed (inferred). Put it under Later.
- **Missing for the new goal.** No per-survey, per-module table of
  "downloaded, valid, formatted and saved, or reason" that counts cleaned
  files. No synthetic step. No folder per module.

## Smallest path

Goal: GPWG and ALL formatted and saved in their own folders, GROUP as
synthetic data, with checks, validators and logs, for COL, JPN, BGD and CHN.
Already done: `check` and `validate` for the four countries (step 1 handoff:67-71).

0. **Andres decides, in one reply** (APPROVAL). (a) Folder rule: one folder
   per module, for example `pip_data/surveys/GPWG/`, `.../ALL/`,
   `.../GROUP_SYNTH/`? (b) Does "saved separately" in stage 9 mean "own
   folder"? (c) Take the 10 Mac-only test errors as the known starting point
   for C3? (d) Replace the current plan with a one-page plan for this goal,
   with S5, S6, C6, C7 and BRB postponed?
1. **pipdata: format without prices.** Add a "clean only" option to
   `pd_run_pipeline()`: it asks for PFW alone and stops after the clean
   stage. Add `--clean-only` to `run-release.R`. Test: a fixture with no CPI,
   PPP or PCE row is cleaned and saved (C2, reworded). Run the touched tests.
   Small, on a new pipdata branch. Commit: APPROVAL.
2. **pipdata or pipfun: one folder per module.** Save each cleaned file in
   its module's folder. Change every reader of the store `pip`
   (`R/build_pip_inventory.R:154`, `R/dependency_execution.R:327,719`,
   `R/pd_deflation.R:445,522,550`, `R/pd_metadata_refresh.R:68`). Effort
   UNKNOWN until the layout is chosen. Files already saved stay where they
   are; stamp keeps them. Commit: APPROVAL.
3. **Status table.** In `survey-status.R`, count cleaned files, not
   price-adjusted ones, and list GPWG and ALL. Update C4's fixtures. C5 becomes
   the check: each survey and module in scope has a saved file or a reason,
   and each stage has its start and end time.
4. **Run** (APPROVAL, per run): `process --clean-only` for COL, JPN, BGD and
   CHN, with `--times`. Then C5. The log, the stage times, the conditions
   file and `log_report()` together are the logging for this part. Expect
   GPWG and ALL saved for COL, JPN (BIN) and BGD (HIST, ALL where present),
   and CHN listed as "GROUP: synthetic not built".
5. **pipdata: GROUP synthetic data.** In the clean step of GROUP files, call
   wbpip's method once per area, with the `gdm` mean, in local currency. Save
   to the GROUP folder. First confirm: `gdm` is in the release, the unit of
   `survey_mean_lcu`, and what to do with the F16 files. Check: the synthetic
   file's mean equals the `gdm` mean (a check, not an estimate) and its row
   count is right. Rerun CHN only (APPROVAL).
6. **Record.** One living handoff; one ClickUp comment; commit and push on
   Andres's word (APPROVAL).

No step changes a Decided item, unless Andres's reading in 0(b) needs new
wording in stage 9. That wording change needs his approval.

**Deflation talk (for later, not a step).** Option B touches three Decided
items: stage 4 (`SYSTEM_DESIGN.md:168,180`), the PPP-columns trade-off
(`:219`) and the planned pipapi change (`:349`, "receive welfare already in
PPP"). The code already saves option B's two parts: the cleaned file in local
currency per day (`R/pd_dlw_clean.R:215`) and, per release, the metadata
with CPI, PPP, population, GDP and PCE (`pip_meta`). The `pip_deflated`
store is option A's extra step. So the path above does not force the choice.

## Earlier reviews: was the advice followed?

| Review | Advice | Followed? | Evidence |
|---|---|---|---|
| 2026-12-09 | One survey end to end before whole countries | Yes; it worked | `--survey` option, commit `8a4fc0c`; first PASS 2026-12-10 |
| 2026-12-09 | Postpone hardening of fence, manifest, lease | Yes | no such commits since |
| 2026-12-09 | Fewer handoffs, plan to two pages | Partly | Since 2026-12-11, one handoff per task (7 in four days, against 13 in 46 hours before), but each is 160-306 lines; the M3 plan is 114 lines but about 2,700-3,000 words, flagged three times |
| 2026-12-09 | Touched tests only, full suite before merge | Not in M3 | C3 runs the full suite before any change and stopped S2 (D5) |
| 2026-12-10 | Write each run once | Partly, then reversed | Living handoffs adopted, but M3 added a second record set (cg brainstorm, plan, 15 reviews, approval, 14 evidence files, work report) that repeats the handoffs |
| 2026-12-10 | One ClickUp comment per milestone or day | UNKNOWN | ClickUp not read; step 1 handoff:19 names one comment for the session |
| 2026-12-10 | One scoped approval for reruns | Yes | user memory "Reruns after a plain fix approved" |
| 2026-12-10 | Skip the no-write check for one-survey runs | Likely yes (inferred) | not named in the M3 plan or step 1 handoff |
| 2026-12-10 | Fix F25 next | Yes | commits `876e7a1`, `d5ca953` |
| 2026-12-10 | Take run status out of `SYSTEM_DESIGN.md` | No | `SYSTEM_DESIGN.md:419` still holds the 2026-12-09 run results |

What came back: the same pattern in a new form. The code advice was mostly
taken and worked. The process advice was partly taken, then the cg playbook
added a second, heavier layer of records.

## Changes

NONE, apart from this report.

## Checks run

Read only: `git rev-parse`, `git branch --show-current`, `git status --short`,
`git log`, `git diff --numstat` and `--stat` on pipsystem; `git rev-parse`,
`git status` on the other checkouts in the table; `sed`, `grep`, `wc`, `awk`,
`find` on source and records; `python3` to count the review JSONL and read
evidence record `0003`. No R, no tests, no runs, no network writes. The
`check` and `validate` run that the parent started was not touched; its
results are taken from the step 1 handoff (re-read at 23:15 UTC).

## Gaps

- 4a's second stop (planning a rerun) is by reading only; no run has shown it.
- The "clean only" option (step 1) is inferred to remove both stops; it is
  not written or tested. Other checks in planning may still ask for a price
  table: UNKNOWN until a fixture test runs.
- UNKNOWN: whether any survey of COL, JPN, BGD or CHN lacks a CPI, PPP or
  PCE row. C1's record keeps only a fingerprint of its table.
- UNKNOWN: the period of `gdm` `survey_mean_lcu` (monthly or daily), and
  whether `gdm` is in the `20261207_TEST` auxiliary folder.
- UNKNOWN: how the current production (`targets`) pipeline builds synthetic
  data; not in a registered repository, not read.
- The empty-input checksum origin (datalibweb catalog) is inferred from
  pipdata code; the datalibweb side was not read.
- Effort of step 2 (one folder per module) is UNKNOWN until the layout is
  chosen; pipload's `pip_write()` and `pip_read()` were not read.
- ClickUp comments were not read.
- The 10 C3 test errors are called machine-tied by the step 1 handoff
  (inferred there); not checked here.
- `compound-gpid.md` Current Focus (last reviewed 2026-11-25) still describes
  M2 Phase 3 as next; out of date (`compound-gpid.md:34-39`).
- New terms (store, clean step, fixture) were not added to `GLOSSARY.md`:
  this review was allowed one write, this file.
