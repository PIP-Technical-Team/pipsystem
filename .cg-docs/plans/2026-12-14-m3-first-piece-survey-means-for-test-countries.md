---
type: plan
schema: 2
title: "M3 first piece: survey means for test countries"
date: 2026-12-14
status: superseded
intent: .cg-docs/brainstorms/2026-12-11-m3-widen-to-all-surveys-what-comes-first.md
approval: .cg-docs/approvals/2026-12-14-m3-first-piece-survey-means-for-test-countries.d7ec51cbe25c0d23.1.json
---

# M3 first piece: survey means for test countries

**Replaced on 2026-12-15** by [M3: format and save every survey module by purpose](2026-12-15-m3-save-by-purpose.md), on Andres's decision of that day. The means work and Barbados (BRB) wait. The text below is kept as it was.

The human approves this plan as it reads below. `cg.py approve` records their reply against this text, so a later change is an amendment, a dated line under `## Amendments`, and needs a new approval.

Step 1 of the first piece only: micro data in the test countries, run from the Mac. Steps 2 (all countries, Windows server) and 3 (GROUP files) get their own plans. Andres, 2026-12-14: "the processing of the data is more urgent and important" than the estimates. So processing comes first (S1 to S4, its own check); the mean comparison follows (S5, S6) as the proof that the processed data are right.

## Contract

### Goal

Surveys in scope: the PFW rows with `inpovcal == 1` of COL, JPN, BGD, CHN and the country S1 finds, one per country, survey ID year, survey acronym and welfare type. First, each has a price-adjusted file in the release `20261207_TEST`, or a reason it has none, and each stage's start and end time is recorded. Then each has at least one line in a status table, PASS (saved mean in 2021 PPP within 0.01% of the public PIP mean), FAIL or NOT RUN, each FAIL and NOT RUN with a reason; a summary gives the FAIL share over lines, the counts by reason, and minutes per survey-module group for each stage.

### Out of scope

- All countries and the Windows server (step 2, planned on the times measured here); GROUP files (step 3; here a GROUP-only survey is NOT RUN, "GROUP file: synthetic data not built yet").
- The cause of any FAIL, Colombia's 6 years included; the module selection table; the HIST against BIN rule.
- Changes to cleaning: rows with missing welfare or weight are dropped, rows with welfare of zero or below kept, and a file with no weight variable gets equal weights, as pipdata does today.
- Median, Gini, deciles; urban/rural national aggregates; new auxiliary work; changes to `SYSTEM_DESIGN.md`, `compound-gpid.md` or `roadmap.json`; downloading, unless `validate` reports files missing.

### Requirements

| ID | Requirement |
|---|---|
| R1 | A fifth country is found: surveys in scope of all countries are counted with and without a CPI, PPP and PCE value in the release's auxiliary data; the country with the fewest surveys among those lacking one is added (ties: first ISO3 code), as Andres asked under Q3. |
| R2 | A survey with no CPI or no PPP value (row missing or value NA) is not processed and gets the reason "no CPI value" or "no PPP value"; one with both but no PCE value is processed and the missing PCE reported. None stops the processing plan. |
| R3 | A status tool writes, per survey in scope, a line for each module the Decided preference picks (GPWG when present; else HIST and BIN both when both exist; else the one present), with the last stage reached and a reason when it stopped early or FAILed, and the note "no weight variable: equal weights" when it applies. It reads each mean at the version the release record names, and matches it to the published row with the same country, survey acronym, welfare type, reporting level the file covers, and PFW's decimal reporting year for that survey (Andres: "For survey years, we use the reporting years"). It exits with an error when a survey in scope has no line, a NOT RUN or FAIL has no reason, a PASS is beyond 0.01%, a line matches more than one published row, or PASS, FAIL and NOT RUN do not add up to the number of lines. |
| R4 | The test countries run through `validate` and `process` from the countries file; every survey in scope has a price-adjusted file or a reason; `run-release.R` writes each stage's start and end time. |
| R5 | The published means of the test countries are saved once from public PIP, with the read date, PPP version `2021_01_02` and the public PIP version. |
| R6 | The test countries run through `means` and `record`, and the status table and its summary cover every survey in scope. |

### Checks

A Command cell holds one command, run from the project root; its exit code is the check's. A path starting `m3-step1/` is under `kilo_temp`, which each script finds by its address.

| ID | Requirement | Command | Fails when |
|---|---|---|---|
| C1 | R1 | `Rscript --no-init-file tools/release-run/find-missing-price.R --write tools/release-run/m3-test-countries.txt` | Exit code is not 0: the counts with and without a value do not add up to the surveys in scope; the file lacks COL, JPN, BGD or CHN; or its fifth country is missing or is not the one R1's rule selects. Fails today: no script. |
| C2 | R2 | `Rscript --no-init-file -e 'testthat::test_local("/Users/acastanedaa/temp/pip-release-20261207/pipdata", filter = "missing-price-input", stop_on_failure = TRUE)'` | A failed test: on fixtures with a CPI, PPP or PCE row missing, or present with value NA, the plan stops or the survey is not handled as R2 says. Fails today: no test. |
| C3 | R2 | `Rscript --no-init-file -e 'testthat::test_local("/Users/acastanedaa/temp/pip-release-20261207/pipdata", stop_on_failure = TRUE)'` | Regression: any pipdata test fails after the change. Run first on the unchanged branch; if it fails there, S2 stops and Andres decides. |
| C4 | R3 | `Rscript --no-init-file tests/release-run/test-survey-status.R` | Exit code is not 0: on synthetic fixtures, an error case of R3 did not make the tool fail, or a correct table did. Fixtures include a newer mean beside the recorded version, GPWG beside HIST, one survey with both welfare types, and a reporting year that differs from the survey ID year. Fails today: no test. |
| C5 | R4 | `Rscript --no-init-file tools/release-run/survey-status.R --countries-file tools/release-run/m3-test-countries.txt --times m3-step1/stage-times.csv --out m3-step1/status-processing.csv` | Exit code is not 0: a survey in scope has no line, or no price-adjusted file and no reason, or a stage of run A1 has no start or end time. Fails today: no script, and only Colombia is processed. |
| C6 | R5 | `Rscript --no-init-file tools/release-run/get-published.R --out m3-step1/published-pip.csv --countries-file tools/release-run/m3-test-countries.txt` | Exit code is not 0: a country has no row; the read date or public PIP version is missing; or the PPP version is not `2021_01_02`. An existing file is checked, never rewritten. Fails today: no script. |
| C7 | R6 | `Rscript --no-init-file tools/release-run/survey-status.R --published m3-step1/published-pip.csv --countries-file tools/release-run/m3-test-countries.txt --out m3-step1/status-means.csv` | Exit code is not 0: an error case of R3, or the summary file is missing. A FAIL alone does not fail the check (intent D2). |

What no check would catch: rows dropped by cleaning that still give a PASS (approving this plan accepts this gap for step 1; a check is under Later); a published mean that is itself wrong; a PASS on the wrong survey version when PFW and public PIP share it; a module the later selection table would not choose. Urban and rural prices are not tested on micro data: CHN, the only country with them (Andres), is GROUP data.

### Predictions

Andres: "I have no idea ... in this particular case, predictions are completely unnecessary because they are irrelevant."

| ID | Number | What the human expects | What result would change their decision |
|---|---|---|---|
| E1 | FAIL share over status lines | no expectation | no expectation |
| E2 | Surveys with no price-adjusted file, by reason | no expectation | no expectation |
| E3 | Minutes per survey-module group in `process`, against Colombia's 72 minutes for 52 groups | no expectation | no expectation |

### Boundaries

- Always: Minimal first: smallest version end to end; a safeguard only against an almost-irreversible failure, other ideas under "Later"; no new dependency. Run each slice's checks. Edit `pipsystem` and a new pipdata branch from `feat/process-what-we-have` at `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f` (worktree `~/temp/pip-release-20261207/pipdata`); pin it in `tools/release-run/install-main.R` and install with `Rscript --vanilla tools/release-run/install-main.R pipdata`. Write run outputs and logs under `kilo_temp/m3-step1/`; stop a run at the first failing stage and record its message. Survey files are read, opened and changed by code only, without other limits (Andres, 2026-12-14: anonymized data, every estimate public); show aggregates, and household rows only to diagnose a stage that failed here. Counts in the report come from the summary file, never typed. When options compete: the intent, then the option a check can prove, then the smaller change. Choices expected: names of scripts and options; `data.table::fread` on the public PIP web address; wording of reasons.
- Ask first: A1 `check`, `validate` and `process` for the test countries, naming the fifth country so Andres can say it is not Confidential; A2 a `download`, only if `validate` reports missing files; A3 `means`, `record` and the status table (C7); a pipdata suite that fails before S2 (C3); commits, pushes and merges.
- Never: loosen the 0.01% tolerance or drop rows to reach a PASS; replace a PFW value with one from another file; put a household or person row into a handoff, a log under Git, a commit or a fixture; touch `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md`; run anything on the Windows server; publish outside the team.

## Data register

| Dataset | Classification | Source | Version | Owner | Permitted use |
|---|---|---|---|---|---|
| `github.com/PIP-Technical-Team/aux_pfw` | Public | GitHub, public repository; a copy is saved in the release by the `aux` stage | copy saved in `20261207_TEST`; `record` checks it against GitHub | PIP team | read by code to list the surveys in scope |
| `smb://w1wbgencifs01.wb.ad.worldbank.org/pip/PIP_ingestion_pipeline_v2/aux_repository` | Public | `aux` stage: the 25 auxiliary datasets, PFW, CPI, PPP, PCE and population among them | `20261207_TEST` | PIP team | read by code; S3 reports country names and counts |
| `smb://w1wbgencifs01.wb.ad.worldbank.org/pip/PIP_ingestion_pipeline_v2/pip_repository` | Official Use Only | datalibweb through `download` and `validate`; the `process`, `means` and `record` stages | per file, in the release record | survey owners via datalibweb; PIP team for means and record | by code; COL, JPN, BGD and CHN only (Andres: none is Confidential), and the fifth country once Andres confirms at A1 it is not Confidential |
| `https://api.worldbank.org/pip` | Public | public PIP web service | date read, saved in the file | World Bank PIP | read by S5 and saved under `kilo_temp/m3-step1/` |
| `smb://wbgmsddg001.wb.ad.worldbank.org/povcalnet/01.personal/wb384996/temp/kilo_temp/m3-step1` | Official Use Only | S5 and the status tool | run date | PIP team | read by Andres and the agent |

Shape of the data, inferred from code, not checked against a file. PFW: one row per survey (country, survey ID year, acronym, welfare type), with `inpovcal`, a decimal `reporting_year`, and flags for micro, binned or grouped data. A validated file: one row per household member, with welfare, weight and area; keyed in the release by its file name. `process` price-adjusts welfare to 2021 PPP per person per day (CPI base 2021, PPP `2021_01_02`); `means` saves one weighted mean per file. A published survey-year mean: one value per country, reporting year, acronym, welfare type and reporting level.

## Slices

| Slice | What it delivers | Files | Checks | By code or by judgement |
|---|---|---|---|---|
| S1 | The fifth test country, from PFW and the release's auxiliary data (both Public) | `tools/release-run/find-missing-price.R`, `tools/release-run/m3-test-countries.txt` | C1 | By code: an R script |
| S2 | Missing or NA CPI, PPP or PCE handled as R2 says, in pipdata, pinned and installed in the release library | pipdata `R/dependency_inputs.R`, `R/dependency_execution.R`, `tests/testthat/test-missing-price-input.R`; `tools/release-run/install-main.R` | C2, C3 | By code: a pipdata change and its test |
| S3 | The status tool and its summary, built on pipdata's `pd_completeness_report()`, proved on synthetic fixtures made by code from no real value | `tools/release-run/survey-status.R`, `tests/release-run/test-survey-status.R`, `tests/release-run/fixtures/` | C4 | By code: an R script |
| S4 | `run-release.R` reads the countries file and writes stage times; the test countries validated and processed (runs A1, A2) | `tools/release-run/run-release.R` | C5 | By code: `run-release.R` and the S3 script |
| S5 | Published means of the test countries, saved once | `tools/release-run/get-published.R` | C6 | By code: an R script |
| S6 | Means, record, status table and summary (run A3) | outputs under `kilo_temp/m3-step1/` | C7 | By code: `run-release.R` and the S3 script |

## Open questions

What only the human can decide inside this plan, with a recommended answer and the human's answer in their words.

| ID | About | Question | Recommended answer, with its trade-off | The human's answer |
|---|---|---|---|---|
| Q1 | Goal, R1, C1 | Which test countries? The cover asked by the intent: a BIN file, a HIST file, a consumption survey, urban and rural prices, one of the 60 with no PCE or CPI match. | COL as the known control; IDN for consumption and urban and rural prices (micro data); Andres names one country each for a BIN file, a HIST file and a missing PCE or CPI match, since PFW stays closed while planning. Trade-off: about five countries make S4 several hours on the Mac. | "for the BIN file, we can use any developed country, such as Japan (JPN). For the HIST file we can use ALB 1996 or ARG 1886-1887, or BGD 1995. For Group data let's use CHN, which is the only country for which we have urban/rural prices as per PFW." Missing value: "You'll need to investigate what you find in the auxiliary data." So: COL (control), JPN (BIN), BGD (HIST, 1995; chosen from the three because it is also a consumption survey, inferred), CHN (GROUP, urban and rural prices), and the country S1 finds. |
| Q2 | Data register | The level of each dataset outside the repository. | PFW Public (its GitHub repository is public); published PIP means Public; auxiliary data Official Use Only; survey means, release record and comparison table Official Use Only; survey files Confidential, so the agent never reads them. Until answered, every one of them stays closed. | "all the auxiliary data is public. That's why it's in public GitHub repositories." and "Q2: pip_repository=Official Use Only; published PIP means=Public; kilo_temp/m3-step1=Official Use Only; none of COL, JPN, BGD, CHN is Confidential". Survey data: "the survey data isn't confidential except for a few countries"; work on them by code without other limits (see Boundaries). All recorded with `cg.py setup --data`. |
| Q3 | R1, R2, S1, C1, C2 | What happens to a survey with no PCE or CPI match? | No CPI: NOT RUN with the reason "no CPI value". No PCE but a CPI value: processed, and the missing PCE reported, because the survey mean does not use PCE. Trade-off: two cases to code instead of one; the simpler choice, NOT RUN for both, loses means for those surveys. | "I don't have one. You'll need to investigate what you find in the auxiliary data. I don't remember having one without a CPI or PCE, even though it's possible." So S1 finds which cases exist, and R2 takes the recommended rule; approving this plan approves that rule. |

## Facts

Read-only checks of 2026-12-14: `.cg-docs/orchestration/outputs/pipsystem/m3-plan-first-piece/20261214T145110Z-code/handoff.md`, "Checks run" items 4 to 7. S2 rests on: a survey in scope with no PCE row stops the plan, "Missing exact pce projection." (pipdata `R/dependency_inputs.R:353-358` at `5b410d2`). Andres, 2026-12-14: the published means for JPN BIN and BGD HIST use the same weights as the files; public PIP still serves PPP `2021_01_02`; survey-year estimates use the decimal reporting year, lineup years interpolate between surveys.

## Later

- Step 2 plan: all countries on the Windows server, downloads from the Mac; the Mac-only supervisor (`run-release.R:72-84`); a no-change Colombia run there first; the list of Confidential countries; check paths that do not name one Mac (C2, C3).
- Step 3 plan: GROUP files, F16, synthetic data with wbpip, a rerun that touches only GROUP surveys.
- Checks that the test countries cover the five cases, and that the rows behind each mean match the validated file.
