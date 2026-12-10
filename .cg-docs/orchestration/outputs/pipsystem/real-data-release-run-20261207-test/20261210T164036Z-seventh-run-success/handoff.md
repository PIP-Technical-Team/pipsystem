---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261210T164036Z-seventh-run-success
status: partial
updated: 2026-12-10T16:55:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 0ab5fcfdd18dca124965067f198be676c1577cb5 (before the commit that holds this handoff)
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (phase 5: steps 9 and 10 PASS for one survey)
next: Andres approves or declines a real run for all of Colombia (49 files). Each real run needs its own approval.
---

# Release run 20261207_TEST: the seventh real run (one survey, success)

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261210T160445Z-d11-sixth-run`. Only what is new is here.
Status is partial because the task is the Colombia run; one survey of 49
is through.

## Summary

Andres, in chat on 2026-12-10: "Seventh real run: approved once, same
survey".

1. Seventh real run, started once: **SUCCESS**. 3 steps, 3 succeeded, 0
   errors. First run of the processing stage that finishes on real data.
2. The shared list records the price-adjusted version of
   `COL_2023_GEIH_INC_GPWG`.
3. Step 10, comparison with published PIP, version read from the shared
   list: **PASS**, -0.008567% (rule: 0.01% or less).
4. No code changed in this run.

## Repositories

| Repo | Path | Branch | Full SHA | Uncommitted |
|---|---|---|---|---|
| pipsystem | `/Users/acastanedaa/Developer/pip/pipsystem` | `feat/release-run-20261207` | `0ab5fcfdd18dca124965067f198be676c1577cb5` | `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not mine, not used, not committed) |
| pipdata (installed) | run library | from `feat/process-what-we-have` | `a01cb960474afce53a9de877b9b3cb560b7f53c0` (install receipt, printed before the run) | not applicable |
| stamp (run checkout) | `/Users/acastanedaa/temp/pip-release-20261207/stamp` | not re-read | `df67ba4b5a8ce37990a14acd008fbdbad62e1c97` (from the earlier handoff) | not re-read |

## Seventh real run

`Rscript --no-init-file tools/release-run/run-release.R process COL --bootstrap --survey=COL_2023_GEIH_V01_M_V02_A_GMD_GPWG`
Log `process-COL-one-survey-20261210T164036Z.log` (temp share folder
`kilo_temp/release-run-20261207/`). 16:40:36 to 16:42:58 UTC, exit 0.

Result: "run=341f1cc6034eca8c43dcd99f126b1ce0: success selected=3,
attempted=3, succeeded=3, failed=0, skipped=0, cached=0, blocked=0,
warnings=1, errors=0".

Errors: none.

Warnings (one): `clean (run): pipdata_surveys_not_validated: 48 survey(s)
processed before are not validated now. …` Expected with one survey.

What it wrote: the three files (cleaned, metadata, price-adjusted) were
unchanged and not written again (3 "Skip save"). Each checkpoint saved the
release inventory and the shared list (6 "Saved"): after clean
`0683d17197287f2f` and `d7c716edb0442943`, after metadata
`5e81b6c5a74e66bb` and `9d356b1bde233351`, after price adjustment
`7f9bfb4b793c7e87` and `a5cf523c75ec540b`. No "EACCES", no "permission
denied".

Before and after (`probe-row-before-20261210T164031Z.log`,
`probe-row-after-20261210T164304Z.log`): shared list 4,150 rows and 41
columns both times. The survey's row: `version_id_deflated` empty before,
`2e1eef30d308b4e2` after (hash `ee76068f8cc2bf09`, `deflated` TRUE). Data
`8682cf8f1f999284` and metadata `c17b8c00e86f14fa` unchanged. Stores: 13,
1 and 1 versions, as before. Colombia rows with a price-adjusted version:
1 of 49. The completeness report after the run: "PFW lists 30 surveys; 1
processed."

## Comparison with published PIP (step 10)

`compare-published-COL.R`, log `compare-published-COL-20261210T164308Z.log`.
"version from: shared list". `COL_2023_GEIH_INC_GPWG`, version
`2e1eef30d308b4e2`, 812,752 rows, column `welfare_ppp_2021_01_02`: mean
18.9798266653, published 18.9814528689, relative difference -0.008567%.
**PASS**. `COL_2023_GEIH_INC_ALL`: NOT RUN, no price-adjusted version.

## Changes

pipsystem: the plan (seventh run, F28 shown, Gaps). Packages: none.

## Evidence for Open items (proposals, not applied)

- None new. Those of the sixth-run handoff stand.

## Gaps

- One survey only. NOT RUN: the metadata and price steps for the other 48
  Colombia files; any other country.
- UNKNOWN: why the mean is 0.0086% below the published one. Other surveys
  may fall outside 0.01%.
- A one-survey run saves three versions of each list, also when no file
  changed. Not counted for a 49-file run.
- The clean step computed the file again although nothing changed (F25).
- The 3 old GROUP files will still be refused (`gd_type_miss`, F16).
- The upstream acceptance test changed with D11 was not executed (Windows
  only).
- Pull request 47's body does not mention D11 or F28.
- The plan is longer than two pages.
- Temp share folder `kilo_temp/release-run-20261207/`: keep until the
  release run is closed.
- ClickUp: comment "Progress 19" posted on `1gar0bkpawp` (id
  `1700670000040126`, marker `progress-19`); status left "in progress".
