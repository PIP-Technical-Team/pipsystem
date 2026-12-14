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

## Changed

| File | What changed and why |
|---|---|
| `tools/release-run/find-missing-price.R` | S1, new: counts surveys in scope with and without a CPI, PPP and PCE value and picks the fifth test country by R1's rule. |
| `tools/release-run/m3-test-countries.txt` | S1, new: written by the script; COL, JPN, BGD, CHN, BRB. |

## Checks

| Check | What a failure of it would show, and what it does not look at |
|---|---|
| C1 | Fails when the counts do not add up to the scope, a named country has no survey in scope, no fifth country exists, or the file read back is not the five. It does not catch a wrong rule inside the script, since the same code applies and checks it (round-3 finding, contract, plan:46; see D3). |

## Evidence

Code records each run of a check: its command, its exit code, its verdict, a digest of what it printed and the commit. `cg.py evidence` with this file as `--report` lists the records. They hold digests and counts and never data, and this file holds no data either.

- Digest of each output file the change produced or moved: S1: `tools/release-run/m3-test-countries.txt` is new (no baseline); its digest is in the commit of S1.
- Validation, for a number: S1: C1 record `0003` printed 2542 surveys in scope, 93 countries and 309 surveys lacking a value. The intent's earlier figure, 354 PFW rows in 60 countries (`notes/survey-data-flow.md:161-163`, 2026-12-09), used another definition (rows without a CPI or PCE match, any base year), so the two are not compared; no independent count exists for this definition.

## Not checked

<what you did not check, and why>

## Noticed but not touching

- PPP table of `20261207_TEST`: `ppp_default` is TRUE for the 2017 round, not 2021 (seen in the column summary while writing S1). The means of this plan are read at `welfare_ppp_2021_01_02`, so S1 to S4 do not depend on it; whether any stage uses the default round is not checked.

## Decisions

Each choice the work made alone, and each action it took outside its files, with how to undo it. D1, D2 and so on number the decisions; A1, A2 and so on number the actions that cannot be undone, in the order of the `tier` records that stop for them, and each A row names its record. A row cites by its ID (F1, O1, K1) or its pointer each finding of the review that `route` decided, each P0 or P1 finding still unfixed, each finding of the `ownership` verdict and each flag of `record` that `route --stage sign-off` decided. A row that cites a finding decided `amend` or `dispute` has ★★ at the start of its "Decision or action" cell, and an `amend`'s says that it is a proposed amendment. Change no row after the human's reply: it holds for the list as it then read.

| ID | Decision or action | The options, and the choice with its reason | How to undo it |
|---|---|---|---|
| D1 | S1: what "a value is present" means | Options: any PPP round and any CPI year, as pipdata's `filter_aux_data()` takes them (`R/pd_aux_attr.R:135-185` at `5b410d2`); or only the 2021 base the release uses. Chosen: CPI at `cpi_year` 2021, PPP at version `2021_01_02` (`ppp_year` 2021, `v1`, `v2`), PCE at the survey year; present when the key has a row and none of its rows is NA. Reason: the goal is a mean in 2021 PPP, and the round-3 finding on plan:34 (domain-lenses, P2) says a survey with an older PPP only would reach the comparison with no 2021 mean. | Edit the filters in `find-missing-price.R` and rerun C1. |
| D2 | S1: candidates for the fifth country | Options: all countries lacking a value, or those other than COL, JPN, BGD, CHN. Chosen: the others, since R1 adds "a fifth country". | Remove the `NAMED_COUNTRIES` filter and rerun C1. |
| D3 | Round-3 finding on plan:46 (contract, P1): C1 is checked by the script that applies the rule | Options: add a fixture test of the rule (a new check: an amendment the plan's yes does not cover), or keep C1 as approved. Chosen: keep C1 as approved; the rule is 12 lines and its result is printed with the full country table in the C1 record, so a reader can check it. Proposed amendment: a fixture test of the rule. | Add the test after an approved amendment. |

## Final report

<written last, for the human: the table of predictions and results, the misses first; what was done against each slice, the slices blocked and why; the table of verdicts that conformance --table prints; and the one question, which one reply answers as grilling.md lists>
