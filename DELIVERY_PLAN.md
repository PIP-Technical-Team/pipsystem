# PIP delivery plan

Revision 1 · December 18, 2026 · New York dates · [PIP coordinator](https://app.clickup.com/t/1gar0bknz10)

**The February 28, 2027 target is at risk.** Aim to finish the comparison of a
complete test release by February 26. This leaves two calendar days. Dates
are working targets. They confer no permission to run or publish anything.

## Current checkpoint · December 18

The [survey list](notes/m3-survey-coverage.md) has 2,542 eligible surveys.
Of 237 without a calculator file, 221 have possible downloads on file.
The December log records a subscription refusal for all 16 others.
Current access is unknown. Keep **01** open.

For **02**, the [floor](notes/m3-welfare-floor.md) still needs numerical
review. The original source versions for all 103 pilot files are recorded
locally. Eight are missing in the shared master inventory. Resolve this
and the [older file checks](notes/m3-survey-coverage.md#exact-version-checks)
before relying on these records for expansion.

For **03–05**, [the latest checks](.cg-docs/orchestration/outputs/pipsystem/m3-continue/20261218T204026Z-coordinator/checks.md)
cover price errors, restricted selection and 43 reporting examples.
Check the five waiting jobs before repeating any work on shared storage.
For **06**, all 2,542 public means agree with the historical reference
within 0.01%. No new estimates were compared. The four-country run still
needs **03–05**, numerical review and separate approval. Keep the grouped
area questions open. Continue the [A1 research](notes/m4-inputs.md)
and saved examples for **07–08** independently.

## How to work

1. Open **01** in ClickUp. Confirm the test release, the dated PFW (the
   price framework file listing surveys) and the unit of comparison. Count
   eligible surveys once each, even when several files describe one survey.
2. In parallel, check the approved rules in **02** and the evidence in
   **A1**. Use existing tools, the smallest working change and one check
   per step. Add safeguards only for near-irreversible harm. Use one writer
   per file or shared output. The coordinator checks the work and its evidence.
3. When a decision blocks one task, record who can resolve it and continue
   independent work. Keep the current [approval rules](AGENTS.md#autonomy)
   and [design](SYSTEM_DESIGN.md#6-dependencies-and-rebuild-rules). Ask
   Andres about methods, unresolved design, scope, publishing and each run
   that writes shared results or calls live DatalibWeb, the survey source.
   No automatic runs or retries, except one second try on our own drive
   (design, section 6).
4. At each checkpoint, compare results with the acceptance test, record the
   exact versions, update the matching ClickUp task and the verified
   [roadmap](roadmap.json) status. Keep dates here and in ClickUp together.
   Record one handoff per session and the check in the milestone steps file.

## Calendar

| Milestone | Start | Due | What counts |
|---|---|---|---|
| [M0 Settle the design](https://app.clickup.com/t/1gar0bknz1e) | 2026-11-30 | 2026-12-04 | Design decisions recorded. Historical, complete. |
| [M1 Know the code](https://app.clickup.com/t/1gar0bknz1g) | 2026-11-30 | 2027-01-22 | Decide how a changed input row affects reruns. Record it after the M3 evidence. |
| [M2 Walking skeleton](https://app.clickup.com/t/1gar0bknz1h) | 2026-11-30 | 2026-12-18 | The limited demonstration is complete in the roadmap. Keep separate review of integration evidence in ClickUp. |
| [M3 Widen to all surveys](https://app.clickup.com/t/1gar0bknz25) | 2026-12-14 | 2027-02-05 | Worldwide comparison, selective reruns, other estimates and remaining survey work. |
| [M4 Lineups and missing countries](https://app.clickup.com/t/1gar0bknz26) | 2026-12-21 | 2027-02-05 | Common-year estimates and countries with missing data. Research can start now. |
| [M5 Release and API](https://app.clickup.com/t/1gar0bknz27) | 2027-02-08 | 2027-02-26 | Test release served and compared. No production release is authorized. |
| [M6 Interface and platform](https://app.clickup.com/t/1gar0bknz28) | 2027-01-25 | 2027-01-29 | January analyst guide. Interface, platform and logging remain unscheduled until after March. |

## Comparison checkpoints

| Target | Result required before moving on |
|---|---|
| Dec 23 | **01** Compare the survey list with what is available. Report missing and extra surveys. Andres approved [R032–R037](notes/m3-welfare-floor.md) on Dec 18. |
| Dec 31 | **02–05** Check the reporting denominator and the handling of missing prices on made-up data. Show before and after results for removed exceptions. Investigate the 45 earlier package test failures before claiming the full checks passed. |
| Jan 8 | **06a** Test Colombia, Japan, Bangladesh and China first. Check the exact clean and price-adjusted versions, including both file locations. Start with household surveys. Test grouped surveys separately and add them without redoing unchanged work. Barbados remains on hold. |
| Jan 14 | **06b** Produce the worldwide household survey comparison in 2021 purchasing power parity (PPP). Include a reason for every omitted or unresolved grouped survey. Report coverage and time on Windows. Keep downloads on the Mac. |
| Jan 20–22 | **06c, 09, 10, D1, D2** Explain differences, including Colombia’s six years. Confirm grouped coverage and survey choices. Use observed reruns to choose and document how changes to individual input rows should work. |
| Feb 5 | **06d, 09, 11–17, A7** Repeat comparisons for other estimates. Verify the final rerun rules at scale. Check common years and missing countries before B1. |
| Feb 26 | **B6** Compare the complete test release and show that prior results can be retrieved. Report unresolved gaps and their impact. B7 follows the full test separately and can slip beyond March under the [original strategy](.cg-docs/strategy/2026-10-07-pip-backend-roadmap.md#m5-release-and-api). |

**Comparison rule.** Save the public PIP reference date and version. Match
the same survey, welfare type, reporting year and reporting level. Read the
version named by the release. Every eligible survey gets one result.
PASS means a relative difference of at most **0.01%** for the 2021 PPP mean.
Give a reason for each FAIL and NOT RUN. Report both counts and shares
over all eligible surveys. Keep file-level details separate. Never force a
choice between ambiguous files, or invent a national figure from separate
areas. The [M3 intent](.cg-docs/brainstorms/2026-12-11-m3-widen-to-all-surveys-what-comes-first.md#goal)
allows the first comparison to finish before every difference is explained.

## Task order

Links open existing ClickUp tasks. The owner column identifies who decides
or which package holds the work. Andres remains the ClickUp assignee.
A date window includes preparation. Wait for the stated input before doing
dependent work. Tasks that span multiple checkpoints stay open through their
last check. Parallel work is optional.


### Survey results and reruns

| Step | Task | Start | Due | Owner | Work and check |
|---|---|---|---|---|---|
| 01 | [Survey list from PFW](https://app.clickup.com/t/1gar0bknz57) | 2026-12-15 | 2026-12-23 | PIP team | Start here. Freeze the list of surveys in the price framework file (PFW) for comparison. Account for inclusions, exclusions, grouped files and duplicates separately. Check all 30 grouped selections by survey, not just country totals. |
| 02 | [Format validate and deflate all surveys](https://app.clickup.com/t/1gar0bknz5a) | 2026-12-16 | 2027-01-14 | pipdata | Start on made-up inputs. Apply [R032–R037](notes/m3-welfare-floor.md) in local currency before each conversion. Compare retained rules against old aggregates once. Check minimum welfare by purchasing power parity (PPP) round, missing prices, both storage locations, historical versions and grouped means. Then run the approved pilot and expand only after 06a. |
| 03 | [Failure handling](https://app.clickup.com/t/1gar0bknz5d) | 2026-12-15 | 2026-12-30 | pipdata | Alongside 01, test one missing required input, one optional input and one good survey. Record reasons, continue good work, and avoid retrying unchanged errors. |
| 04 | [End of run report](https://app.clickup.com/t/1gar0bknz5e) | 2026-12-17 | 2026-12-31 | pipsystem | Use 01 and 03. Keep file details separate from a single comparison result per eligible survey. Reproduce the six-survey, ten-file example. Test duplicate, missing and ambiguous cases. Totals must reconcile. |
| 05 | [Scoped mode](https://app.clickup.com/t/1gar0bknz5f) | 2026-12-15 | 2026-12-31 | pipdata | Verify a country and survey restriction on made-up data. An unrelated country must neither stop the run nor change. Require 03–05 before 06a. |
| 06 | [Worldwide survey comparison with public PIP — 2021 PPP means, then other estimates](https://app.clickup.com/t/1gar0bknz5k) | 2027-01-04 | 2027-02-05 | pipsystem | 06a by Jan 8, compare pilot means with dated public PIP data. 06b by Jan 14, account for every eligible survey worldwide. 06c by Jan 20, investigate differences including Colombia and feed 10. 06d by Feb 5, repeat for the other estimates after 12 and 13. |
| 07 | [DLW change detection for all surveys](https://app.clickup.com/t/1gar0bknz58) | 2026-12-28 | 2027-01-06 | pipdata | Alongside 02, distinguish new, corrected and unchanged surveys using saved examples. Preserve each previous version. Ask before a live download. |
| 08 | [Revision manifest](https://app.clickup.com/t/1gar0bknz59) | 2027-01-07 | 2027-01-08 | pipdata | After 07, show a bad download is recorded for revision and cannot advance. A valid survey in the same run continues. |
| 09 | [Scale test](https://app.clickup.com/t/1gar0bknz5j) | 2027-01-11 | 2027-02-04 | pipdata | After 06a and 08, run the approved worldwide work on Windows with Mac downloads. By Jan 20 measure unchanged and changed cases for M1. After 11, repeat and verify unaffected results. Check multiple workers against a single worker with separate outputs. |
| 10 | [Module selection table](https://app.clickup.com/t/1gar0bknz56) | 2027-01-15 | 2027-01-20 | pipdata | After 06b, explain missing and competing files. Generate and version the selection by survey. Take unresolved choices to Andres. Reconcile 06c against PFW without duplicate surveys. |
| D1 | [Decide row level change detection](https://app.clickup.com/t/1gar0bknz3f) | 2026-12-01 | 2027-01-21 | Andres | Use 09 evidence and 10. Compare options for one changed, removed or unused price or PFW entry. Decide how to identify what must rerun. Record any cases still unknown. |
| D2 | [Update SYSTEM_DESIGN with M1 findings](https://app.clickup.com/t/1gar0bknz3q) | 2026-12-14 | 2027-01-22 | pipsystem | After D1 approval, record the decision and evidence in SYSTEM_DESIGN.md with source lines and exact versions. Close M1 only when both deliverables are verified. |
| 11 | [Row level change detection](https://app.clickup.com/t/1gar0bknz55) | 2027-01-22 | 2027-01-27 | stamp + pipdata | After D1 and its recorded decision, implement the agreed method. Test add, change, removal and no change. Only affected estimates rerun. Repeat 09 with real data when authorized. |
| 12 | [All stage 5 estimates](https://app.clickup.com/t/1gar0bknz5b) | 2027-01-25 | 2027-01-29 | pipster | After 06c and D1, check median, Gini, decile shares, cutpoints and remaining approved estimates against independent examples. Save successful results separately through pipdata. |
| 13 | [Per estimate dependencies](https://app.clickup.com/t/1gar0bknz5c) | 2027-02-01 | 2027-02-02 | pipdata | After 11 and 12, change a population input, then a calculation rule. Show exactly which estimates rerun. Preserve successful results if assembly fails. |
| 14 | [All aux series through stamp](https://app.clickup.com/t/1gar0bknz53) | 2027-01-11 | 2027-01-27 | pipaux | In parallel, list auxiliary inputs and their sources. Verify saved versions and show how a source revision reaches dependent series. Use the pilot’s existing inputs first. |
| 15 | [Legacy aux repos as inputs](https://app.clickup.com/t/1gar0bknz54) | 2027-01-28 | 2027-02-02 | pipaux | After 14, check that changed outputs from older repositories are detected and identical outputs are reused. Never run the old pipeline. |
| 16 | [ALL module for Table Maker](https://app.clickup.com/t/1gar0bknz5h) | 2026-12-15 | 2027-02-02 | pipdata | Build on the four-country cleaning result. Verify Table Maker files stay separate from poverty estimates. Test version retrieval and missing records at scale after 06b. |
| 17 | [Plan only mode](https://app.clickup.com/t/1gar0bknz5g) | 2027-01-28 | 2027-02-02 | pipdata | After 05 and 11, preview selected work and its reasons. Compare with an authorized run and verify the preview changed no files. |

### Common years and missing countries

| Step | Task | Start | Due | Owner | Work and check |
|---|---|---|---|---|---|
| A1 | [Harvest targets project](https://app.clickup.com/t/1gar0bknz40) | 2026-12-21 | 2027-01-08 | pipsystem | Start alongside 01. Use the methods table to identify inputs, survey choices and remaining unknowns for common years and missing countries. Trace each to a source line. Use aggregate results only. |
| A2 | [Decide targets replacement](https://app.clickup.com/t/1gar0bknz41) | 2027-01-11 | 2027-01-15 | Andres | After A1, decide what replaces the old processing tool. Record the decision and dependencies before changing affected code. |
| A3 | [Port lineups](https://app.clickup.com/t/1gar0bknz42) | 2027-01-11 | 2027-01-22 | pipster | After A1, prepare examples. Apply only approved methods after A2. Reproduce a year between surveys and a year beyond the last survey. |
| A4 | [Track lineup dependencies](https://app.clickup.com/t/1gar0bknz43) | 2027-01-25 | 2027-01-29 | stamp + pipdata | After A3, add a survey and check which years need recalculation. Verify an unrelated country stays unchanged. |
| A5 | [Port missing countries](https://app.clickup.com/t/1gar0bknz44) | 2027-01-25 | 2027-01-29 | pipster | After A3, implement the approved missing-country method. Compare a worked example with the reference. Can overlap A4 with separate files. |
| A6 | [Track missing country dependencies](https://app.clickup.com/t/1gar0bknz46) | 2027-02-01 | 2027-02-02 | stamp + pipdata | After A5, vary a contributing country and check affected and unaffected countries. |
| A7 | [Compare lineups with current pipeline](https://app.clickup.com/t/1gar0bknz47) | 2027-02-03 | 2027-02-05 | PIP team | After A4–A6 and the required survey estimates, compare both sets of results with reference aggregates. Explain differences and record unresolved blockers. |

### Test release and comparison

| Step | Task | Start | Due | Owner | Work and check |
|---|---|---|---|---|---|
| B1 | [Write release folder](https://app.clickup.com/t/1gar0bknz48) | 2027-02-08 | 2027-02-10 | pipdata | After M3 and M4 pass, assemble one test release. Check its file list, units and exact saved versions against the release record. |
| B2 | [Build a round](https://app.clickup.com/t/1gar0bknz49) | 2027-02-11 | 2027-02-16 | pipdata | After B1, build the releases for each PPP round. Verify the same underlying survey versions across rounds. |
| B3 | [Release states](https://app.clickup.com/t/1gar0bknz4a) | 2027-02-11 | 2027-02-16 | pipdata + stamp | After B1, demonstrate a correction, recover the prior result and show a frozen release cannot change. |
| B4 | [Ingest into pipapi](https://app.clickup.com/t/1gar0bknz4b) | 2027-02-11 | 2027-02-16 | pipapi | After B1, load a test copy into the service that supplies PIP results. Verify the same units, names, keys and previous releases. No production deployment. |
| B5 | [Full test release](https://app.clickup.com/t/1gar0bknz4c) | 2027-02-17 | 2027-02-19 | PIP team | After B2–B4, run the complete approved test release, retrieve earlier versions and repeat unchanged work. Account for failures and omissions. |
| B6 | [Compare full release with current pipeline](https://app.clickup.com/t/1gar0bknz4d) | 2027-02-22 | 2027-02-26 | PIP team | After B5, reconcile survey, common-year and missing-country outputs against the reference. Report differences and a readiness recommendation to Andres by Feb 26. |
| B7 | [Move PPP conversion out of pipapi](https://app.clickup.com/t/1gar0bknz52) | 2027-02-22 | 2027-02-26 | pipapi | After B5, check the planned change to where PPP conversion occurs on a separate copy. Prove there is no double conversion. If unresolved, retain current units and flag the follow-up. |

### Analyst use

| Step | Task | Start | Due | Owner | Work and check |
|---|---|---|---|---|---|
| C1 | [Document run functions for analysts](https://app.clickup.com/t/1gar0bknz3u) | 2027-01-25 | 2027-01-29 | pipsystem | Use the verified pilot to document how to preview, restrict and run work and interpret failures. Have an analyst try it. Mark any unavailable step and recheck after 17. |
| C2 | [Decide interface](https://app.clickup.com/t/1gar0bknz3v) | After March | Unscheduled | Andres | After March, review analyst feedback before choosing an interface. |
| C3 | [Decide platform](https://app.clickup.com/t/1gar0bknz3w) | After March | Unscheduled | Andres | After March, use scale results to choose where the system runs. Keep the rerun decision independent of that choice. |
| C4 | [Move logging to general package](https://app.clickup.com/t/1gar0bknz3y) | After March | Unscheduled | Andres | After March, decide whether moving logging has sufficient benefit. Keep logs separate from rerun decisions. |

## What can run together

- **December** — 01 and 04 can use made-up surveys while the methods work
  in 02 and A1 checks the old rules. Split research by rule. One person
  records the decisions. Use the old pipeline only as a read-only reference.
- **January** — 07–08 can use saved examples while the comparison is prepared.
  A3 and A5 can use independent examples before final survey results exist.
  Check the real results only once the required survey estimates are ready.
  Work on 14 may proceed separately. Never change the inputs of a comparison
  in progress. Reconcile the final survey list with the complete inputs.
- **February** — B2, B3 and B4 can use separate test copies after B1.
  The coordinator checks their combined result before B5. Never let two
  workers update the same shared files. Run B7 separately from B6.
- If an input is late, record the affected checkpoint, owner and next action.
  Continue independent checks. Keep the February 28 target visible.

## Roadmap and evidence

The [roadmap](roadmap.json) holds feature status. These dates replace the
October estimates in the [brief](STRATEGY_BRIEF.md) and [strategy](.cg-docs/strategy/2026-10-07-pip-backend-roadmap.md).
Historical records keep their original dates. The [milestone agreement](.cg-docs/brainstorms/2026-11-24-pip-system-roadmap-agreement.md#milestone-outcomes-and-exit-checks)
sets the checks for closing work. ClickUp tracks individual tasks and review.
An old status in a task description is a snapshot. Use the current status
field and the latest dated planning comment.

Six M3 features share existing tasks. The [December checks](experiments/m3/steps.md)
and [methods list](notes/old-pipeline-methods.md) support the following split.

| Roadmap feature | ClickUp step | What remains |
|---|---|---|
| Save every module by purpose | 02, 16 | Four-country cleaning recorded. Verify both locations at scale. |
| PFW decides use of grouped files | 01 | All 30 pilot selections match by survey. Repeat at worldwide scale. |
| Remove country exceptions | 02, A1 | One change recorded. The two old exceptions R157 and R226 start at drop. Confirm effects with aggregates. |
| Explain grouped mean gap | 02, 06 | Input mean check recorded. Still compare the price-adjusted means with public PIP. |
| Old pipeline methods harvest | 02, A1 | The 245-rule inventory exists. Review marks and check kept rules against old aggregates. |
| Bottom floor by PPP round | 02 | Keep R032–R037. Use each round’s own price factor before conversion in stage 4. |

### M2 review record

These are historical step dates. They are separate from the 01–17 sequence
above. M2 has nine roadmap features and ten ClickUp steps because the first
phase also tracks the initial work agreements. The [December 11 record](.cg-docs/orchestration/outputs/pipsystem/m2-rerun-checks/20261211T170303Z-code/handoff.md)
distinguishes the Colombia run from checks using made-up data.

| M2 step | Start | Due | ClickUp on Dec 18 |
|---|---|---|---|
| [01 · Stabilize the bounded contracts and work orders](https://app.clickup.com/t/1gar0bknz1n) | 2026-11-30 | 2026-12-01 | done |
| [02 · Close and test required generic stamp mechanisms](https://app.clickup.com/t/1gar0bknz1p) | 2026-11-30 | 2026-12-01 | done |
| [03 · Integrate stamp authority with minimal pipdata engine](https://app.clickup.com/t/1gar0bknz1q) | 2026-11-30 | 2026-12-01 | done |
| [04 · Save CPI, PPP, and PFW through stamp](https://app.clickup.com/t/1gar0bknz1t) | 2026-12-02 | 2026-12-18 | in review |
| [05 · Download one explicitly selected GMD survey](https://app.clickup.com/t/1gar0bknz1u) | 2026-12-02 | 2026-12-18 | in review |
| [06 · Format and validate before saving](https://app.clickup.com/t/1gar0bknz1v) | 2026-12-02 | 2026-12-15 | in review |
| [07 · Deflate with exact input and weight dependencies](https://app.clickup.com/t/1gar0bknz20) | 2026-12-07 | 2026-12-17 | in review |
| [08 · Compute and independently save the mean](https://app.clickup.com/t/1gar0bknz21) | 2026-12-10 | 2026-12-11 | in review |
| [09 · Register and retrieve the test release](https://app.clickup.com/t/1gar0bknz23) | 2026-12-14 | 2026-12-15 | in review |
| [10 · Execute incremental and recovery acceptance suite](https://app.clickup.com/t/1gar0bknz24) | 2026-12-16 | 2026-12-18 | done |

## Gaps

- Worldwide coverage, timings and performance are unknown. Dates are planning
  assumptions, not forecasts. The four-country check covered cleaning only.
- M2 completion in the roadmap covers the demonstration. Its ClickUp review
  and older evidence tasks need their own closure checks. The separate
  real-data task and deferred coverage work do not certify a release.
- The [December 14 plan](.cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md)
  was superseded. It grants no current run authority. The [December 15 plan](.cg-docs/plans/2026-12-15-m3-save-by-purpose.md)
  covered cleaning only. Retain every numerical and exact-version check.
