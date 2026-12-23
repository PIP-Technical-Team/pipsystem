---
schema: pip-handoff-v2
project: pipsystem
task: working-version
run: 20261223T023800Z-coordinator
status: complete
updated: 2026-12-23T18:59:00Z
owner: coordinator (Opus), thread 3ba72946-0cd9-40f8-aa38-8b669f715861
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: beeb5bc
plan: NONE (Andres's goal of 2026-12-23T02:38Z, quoted in NEXT.md)
next: Andres's answers in NEXT.md; push of the package branches; the ALL files of the world
---

# A pipeline that works from download to estimates

## Summary
The pipeline works from download to estimates, and the whole world has gone
through it on the test release `20261207_TEST`: 2,910 survey files cleaned, with
metadata, deflated and with their 7 estimates, and a release record. The saved
numbers equal the ones calculated in memory, and 2,537 of 2,567 survey means equal
public PIP within 0.01%. A second run repeats nothing. `run-release.R all BGD` runs
the whole chain with one command.

## Changes
Local commits, nothing pushed:
- pipdata `feat/m3-working-version`, HEAD `593173c`, installed. Since `ceab214`:
  auxiliary files found from any address (`b9d0fd5`), failures of a group taken
  out in one write (`b3badcf`), whole-number count of violations (`1317ad0`),
  survey year by PFW, rows without a weight, `subnatid0` (`c22324e`), CPI and
  population by the years PFW gives (`8a67d02`), the areas of a grouped survey
  always get their population, old rule R055 (`120bbf4`), negative incomes of a
  fitted curve stay as zero and get the minimum, rule R037 (`06b4c3f`),
  downloads one by one in the main session, because on macOS a copy of an R
  session cannot use the network (`78fed41`), a newer file version replaces the
  rows of the older one in the shared list (`c1d3680`), the income and
  consumption files of one survey keep their own names (`101d942`), a survey's own price
  columns are not taken for the release's (`593173c`).
- pipster `feat/m3-survey-estimates` `dfd8387`.
- stamp `perf/batch-saves` `748bec3`, installed: fewer trips to the drive per save.
- pipsystem `3ddf84b`: stages that start again by themselves, `--workers`,
  validation in groups, `compare-published.R --estimates`.

## Checks run
- COL JPN BGD CHN saved end to end on `b3badcf`: `process` 152 succeeded, 76
  current, 0 failed; `estimates` 76 files, 7 tables; `record` with no gap.
- Whole world in memory at `8a67d02` (`practice.R`, scratch folder
  `/Users/acastanedaa/temp/pip-runs/working-version/`): 68 of 2,957 files give no
  estimate: 54 not in PFW, 7 not used by PFW or without grouped-data type,
  6 with values that are not positive, 1 without a national mean.
- `compare-published.R` against `20260922_2021_01_02_PROD`, 0.01%: mean 2,531 of
  2,561, Gini 2,552 of 2,565, headcount 7,598 of 7,683. Before the CPI fix the
  mean agreed in 1,952.
- pipdata suite at `593173c`: 803 blocks, 3,603 checks, 0 failed, 44 errors, all
  old (39 need a run-folder setting, 5 a Windows folder). stamp suite at
  `748bec3`: 449 blocks, 4,713 checks, 0 failed.
- DOM GNB KEN MRT SLV SWZ in memory at `06b4c3f`: the six refused surveys give
  estimates; GNB 1991 and SLV 1989 equal public PIP on every number compared.
- 23 old grouped surveys with another mean: rebuilding their incomes with the
  wbpip before `a9be749` gives public PIP's mean to four decimals, in all 29
  rows tried (six of them controls or second areas). The new mean equals gdm.
  DOM 1992, KEN 1992, MRT 1993 and SWZ 1994 show the same pattern (mean 0.6% to
  1.2% higher); they were not rebuilt.
- Validation of every country (`run-release.R validate
  --modules=GPWG,BIN,GROUP,HIST`): 0 invalid, 0 failed.
- Live download of six files already held (COL ALB BGD GHA PER AUS), in memory:
  welfare equals the stored file in all six.

- Whole world, `process`, first part (09:01Z to 13:03Z): 2,910 cleaned files
  saved, 62 files refused, the same 62 as in memory. Then planning stopped:
  seven surveys had two rows in the shared list, one per file version. Fixed in
  `c1d3680`; the seven old rows were taken out once with
  `/Users/acastanedaa/temp/pip-runs/working-version/repair-list.R` (stamp keeps
  the list before it). Started again 13:08Z: cleaned files current, metadata
  under way.

- Whole world saved, end to end, on `c1d3680` (after a restart of the Mac at
  14:20Z): `process` 2,910 files cleaned, with metadata and deflated, 62 refused;
  `estimates` 2,910 files, 7 tables, 20,370 results, 0 failed; `record`
  `4071f331036957e4`, no processed file without an estimate.
- Second run of `process`, `estimates` and `record`, nothing changed in between:
  8,715 results current, 0 files saved, record unchanged. 18 minutes.
- Saved estimates against the same numbers calculated in memory: 26 means differed.
  Income and consumption were swapped in the names of 13 surveys (Nicaragua and
  the Philippines). Old defect of `pd_split_alt_welfare()`, fixed in `101d942`;
  the world is run again with it.

- The corrected world on `101d942`: 26 files had new content, 8,652 saves were
  skipped as identical, 182 estimates calculated and 20,188 current. All 69,417
  numbers compared equal the ones calculated in memory; with public PIP: mean
  2,537 of 2,567, Gini 2,560 of 2,571, headcount 7,613 of 7,701.
- `run-release.R all BGD --bootstrap`, all modules: aux, download, validate,
  process, estimates and record in 4 minutes. BGD 2022 ALL failed at deflation (its
  own `ppp_2011`); fixed in `593173c`, then 15 of 15 succeeded.

- Last run of the world on `593173c`: no file with new content, 20,370 estimates
  current, record `3424722d3de81116`, all 69,417 numbers as before.

## Gaps
- The ALL files of the world (Table Maker): NOT RUN.
- 6 surveys with imputed welfare: the old pipeline averages the results of each
  imputation (R136, R137), the new code pools them. Gini differs by up to 0.23%.
- India 1977: the mean agrees, the Gini does not (0.322 against 0.297). Both
  areas of this file have a higher Gini than public PIP; which points public PIP
  used is UNKNOWN. India 1983: the file mixes rural and urban points without a
  label, and gdm has a mean for each only.
- 16 surveys of PFW are not downloaded. Datalibweb refused all of them
  on December 7, and on December 23 the five files tried again (BRA, CAN, IND,
  UGA): "Not subscribed", code 674. The list marks 32 files as not available,
  ALL files included. Andres has to ask for the subscriptions.
- Storage of the estimates (one table per estimate) is this coordinator's
  choice on an Open item of `SYSTEM_DESIGN.md`.
- ClickUp sync: 2026-12-23T18:59Z, read 1gar0bknz25 (M3), one comment there. 2 calls. Pending: a
  comment on 1gar0bknz55 when task 11 ends.
