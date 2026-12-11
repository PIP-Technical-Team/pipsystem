---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261210T145352Z-one-survey-fifth-run
status: partial
updated: 2026-12-10T15:10:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 8a4fc0cacc5da849cdcd19d14674dd21edb44c81 (before the commit that holds this handoff)
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (phase 5: step 9 PARTIAL on the fifth run, step 10 NOT RUN, D11 waiting)
next: Andres decides D11 (recommended A) and approves or declines a sixth real run for the same one survey.
---

# Release run 20261207_TEST: one survey, the fifth real run

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261209T215740Z-d10-fourth-run`. Only what is new is here.

## Summary

Andres, in chat on 2026-12-10: one survey first; "Fifth real run: approved
once, for COL_2023_GEIH_INC_GPWG only, after step 1 passes."

1. One-survey option added to the run script. Read-only plan: 3 steps, all
   for that survey. No pipdata change.
2. Fifth real run, started once: **PARTIAL**. Clean passed. The metadata
   step failed on a check (F27). The price step did not run. Nothing saved
   in the shared stores. Not run again.
3. Step 10, comparison with published PIP: **NOT RUN** (no price-adjusted
   file exists).
4. Read-only number check in memory, outside the pipeline route: mean
   18.9798266653 against published 18.981452868896, -0.008567%.
5. New decision D11 for Andres. No package code changed.

## Repositories

| Repo | Path | Branch | Full SHA | Uncommitted |
|---|---|---|---|---|
| pipsystem | `/Users/acastanedaa/Developer/pip/pipsystem` | `feat/release-run-20261207` | start `0e02169d392c078819c592a651120064e566330c`; run at `8a4fc0cacc5da849cdcd19d14674dd21edb44c81` | `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not mine, not used, not committed) |
| pipdata (run checkout) | `/Users/acastanedaa/temp/pip-release-20261207/pipdata` | `feat/process-what-we-have` | `a2328c84b35d29f8cddbad97684c430873535c4c` (equal to its remote branch) | none |
| stamp (run checkout) | `/Users/acastanedaa/temp/pip-release-20261207/stamp` | not re-read | `df67ba4b5a8ce37990a14acd008fbdbad62e1c97` | not re-read |

Installed pipdata, printed by the read-only scripts: `a2328c8…`. The
registered pipdata checkout (`~/Developer/pip/pipdata`) is on another branch
(`fix/m2-cpi-admission-checkpoint`, `be161e5…`) and was not used.

## Step 1: one survey

`tools/release-run/run-release.R` takes `--survey=<validated file name>` on
`process`. It reads the validation list, keeps that file, and passes it as
`inv` to `pd_run_pipeline()`. The shared list is not cut. pipsystem
`8a4fc0c…`.

Check, read only (`plan-one-survey.R`, log
`plan-one-survey-20261210T145229Z.log`, temp share folder
`kilo_temp/release-run-20261207/`): with
`COL_2023_GEIH_V01_M_V02_A_GMD_GPWG` the plan has 3 steps: clean (rebuild,
reason `output_drift`), metadata and deflate (refresh, reason `new_entity`),
all for `COL_2023_GEIH_INC_GPWG`. 48 other Colombia surveys are reported as
"not validated now" and left as they are. The same line is in the run log
("One survey only: …"), so the option itself was exercised by the run.

## Fifth real run

`Rscript --no-init-file tools/release-run/run-release.R process COL --bootstrap --survey=COL_2023_GEIH_V01_M_V02_A_GMD_GPWG`
Log `process-COL-one-survey-20261210T145337Z.log`. 14:53:37 to 14:54:11 UTC,
exit 0.

Result: "run=3d3412741e4c3dd7653204c20b6b93f7: partial (terminal)
selected=2, attempted=2, succeeded=1, failed=1, skipped=0, cached=0,
blocked=0, warnings=1, errors=1".

Errors, all of them (one):

- `metadata COL_2023_GEIH_INC_GPWG: pipdata_metadata_base_invalid: Metadata
  must contain named numeric vectors for: cpi, ppp, pop`

Warnings (one): `clean (run): pipdata_surveys_not_validated: 48 survey(s)
processed before are not validated now. Their stored files and inventory
rows are unchanged.` Expected with one survey.

What it wrote: nothing in the shared stores. The log has 0 "Saved" lines
and 3 "Skip save" lines (the survey file, the release inventory, the shared
list). Before and after (`probe-row.R`, logs `probe-row-before-…145323Z`,
`probe-row-after-…145743Z`): shared list 4,150 rows and 38 columns; the
survey's row has data version `8682cf8f1f999284`, no metadata version,
release pointer `a5c825503438dc15`; 13 versions of the survey file; 0
metadata files and 0 price-adjusted files. On this Mac, pipdata's own run
record got one new file (generation 121, cache folder). No "EACCES", no
"permission denied".

## Diagnosis (F27), read only

`diagnose-metadata-one-survey.R` rebuilds the step's starting metadata in
memory. The CPI values of the survey are `2005_national = NA`,
`2011 = 1.821952`, `2017 = 1.428728`, `2021 = 1.259812`. PPP (9 values) and
population (3) have no missing value. `pd_validate_metadata_base()` refuses
a measure with any missing value (`R/pd_metadata_refresh.R:19-35` at
`a2328c8…`; in the code since 2026-09-01, `047df24`).

`diagnose-cpi-missing.R`: this release's CPI file has 10,228 rows, 2,557
for each base year. For base year 2005 all 2,557 have no value (172
countries, all 30 Colombia surveys); the other base years have none
missing. So the metadata step would refuse every survey of the release.
The April release (`20260401_TEST`) has the same CPI rows, and the metadata
it stored for this survey on 2026-08-07 holds the same empty 2005 value
(files read directly, no stamp call).

The existing test of the check pins four refusals (measure absent, text,
no names, duplicate names) and none for a missing value
(`tests/testthat/test-pd-metadata-refresh.R:267-281`).

## Number check in memory (not step 10)

`number-check-in-memory.R`, log `number-check-in-memory-20261210T145727Z.log`.
Cleaned file `8682cf8f1f999284` (812,752 rows), values per measure built
with `pd_aux_attr()`, price-adjusted with pipdata's `deflation()`. Column
`welfare_ppp_2021_01_02`: mean 18.9798266653, published 18.9814528689,
relative difference -0.008567%, inside 0.01%. Share of rows missing: 0 for
the 2021, 2017 and 2011 columns, 1 for the 2005 column.
A first try with `pd_deflation(dt, cpi, ppp, pop)` (three tables) stopped
with "object 'ppp_data_level' not found" (log `…145708Z`).

This checks the numbers, not the pipeline route. Step 10 stays NOT RUN.

## Changes

pipsystem:
- `tools/release-run/run-release.R`: `--survey=<file>` (`8a4fc0c…`).
- Plan: fifth run, F27, D11, Gaps.

Temp share, `kilo_temp/release-run-20261207/` (not in Git):
- New, read only: `plan-one-survey.R`, `probe-row.R`,
  `diagnose-metadata-one-survey.R`, `diagnose-cpi-missing.R`,
  `number-check-in-memory.R`, and their logs.
- `compare-published-COL.R` repaired; the old copy is
  `compare-published-COL-before-20261210.R`. Three faults, none in the rule:
  the loop variable `pip_id` had the name of a column, so the filter kept
  every row; it read with `pipload::load_pip_data(alias =)` (the F26 call);
  it expected a `version_id_deflated` column that the shared list does not
  have. The repaired script has not been run against a price-adjusted file
  (none exists).

Packages: no change.

## Decision waiting for Andres (D11)

| Option | Pros | Cons |
|---|---|---|
| **A (recommended).** pipdata: the check accepts a missing value inside a measure that has at least one value. It still refuses a measure that is absent, not numeric, unnamed, duplicated or all missing. | One condition in one function. No existing test expectation changes. The metadata stored is what April stored. | Loosens a check in package code. The price-adjusted file carries a 2005 column that is all missing. |
| B. pipdata leaves out a base year without a value when it builds a survey's CPI values. | The check stays as it is; no empty column. | At least two places to change; metadata differs from April's; the empty base year is hidden. |
| C. pipaux stops writing CPI rows for a base year without values; the release CPI is rebuilt. | Fixed where the rows are made. | Changes an auxiliary file and its package for the team; the largest change. |

Then: a sixth real run for the same one survey needs a new approval.

## Evidence for Open items (proposals, not applied)

- F27 is the third check that refuses normal data (after F15 and the two
  catalog checks of 2026-12-08). Proposal for the design's validation rule
  (Open): a new refusal in a package is first tried on one real survey.
- The shared list has no column for a price-adjusted version. Belongs to
  Question 5 of `notes/survey-data-flow.md` (what the list holds).

## Gaps

- NOT RUN: the metadata step past its check; the price step; step 10.
- UNKNOWN: whether the price step records its version in the shared list.
- UNKNOWN: whether a later check refuses an all-missing 2005 column.
- UNKNOWN: why the in-memory mean is 0.0086% below the published one.
- UNKNOWN: why the run's result line counts 2 selected steps when the plan
  had 3, and does not list the price step as blocked.
- The CPI counts are of the release's CPI file as loaded by
  `pipload::load_aux_data()`; why base year 2005 has rows without values
  was not traced into pipaux.
- stamp's installed version was not re-read today; the SHA above is the
  run checkout's.
- No test was run: no package code changed. The option's one check is the
  read-only plan.
- The plan is longer than two pages (the review's advice to cut it is not
  applied).
- Temp share folder `kilo_temp/release-run-20261207/`: keep until the
  release run is closed.
- ClickUp: comment "Progress 17" posted on `1gar0bkpawp` (id
  `1700670000039554`, marker `progress-17`); status left "in progress".
