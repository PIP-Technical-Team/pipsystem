---
schema: pip-handoff-v2
project: pipsystem
task: m2-mean-step
run: 20261211T140000Z-code
status: complete
updated: 2026-12-11T13:40:00Z
owner: Claude Code (cg-work, Phase 1)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: fe95d11fcb3db88b5d88788e78299a5d5aafc2a0 (before this update's own commit)
plan: .cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md (as committed in 1037b7a), Phase 1 only
next: Phase 2 (release record), `/cg-work phase2` on the same plan, in a new session.
---

# M2 step 1: save each survey's mean

## Summary
`pipdata::pd_survey_means()` saves the mean of each price-adjusted file in a
new stamp store, `pip_means`, with the price-adjusted file and version as its
parent. The required test passes. With Andres's approval (2026-12-11) the
pipdata branch was pushed, installed, and `means COL` was run on the real
release: 48 means computed, 1 grouped file listed, 0 failed. The comparison
through the saved means gives the same 20 PASS, 6 FAIL, with the same
versions and the same means to six decimals. Acceptance V1 is met; the plan
frontmatter now says `completed-phases: [1]`, `current-phase: 2`.

First task (plan, Gaps): stamp plain mode with a parent in another store, on
a fixture: **PASS**. Not stale before the parent changes, stale after,
whichever store is the default (log below).

## Changes
- pipdata `/Users/acastanedaa/temp/pip-release-20261207/pipdata`, branch
  feat/process-what-we-have, base 2949f67b4f2d01c3a7b16e000718d5ceb8c11ea7,
  three local commits, not pushed (HEAD
  b06fd10e87685426b946ec7360480c6f535cff3c):
  - `9d12395d601767b05264b9d0b3ca06bb9078d264` feat(means): new
    `R/pd_survey_means.R`, `tests/testthat/test-pd-survey-means.R`,
    `man/pd_survey_means.Rd`; `NAMESPACE` (export); `DESCRIPTION` (pipster
    in Imports and Remotes, pinned 1a3555647f7389f0e7e19ac24abba959181970e0);
    `R/pipeline_context.R` (store `pip_means` registered with the other
    pipdata stores); `tests/testthat/test-dependency-contract.R` (expects the
    new store; nothing removed).
  - `53f6cf699a30cbfc9a35591e0267a2b70e8ec092` docs: help page regenerated.
  - `b06fd10e87685426b946ec7360480c6f535cff3c` test: the full suite showed
    three expectations the new export and store change
    (`test-dependency-api-contract.R:136-141`, `test-pipdata_dlw_process.R:460`;
    each list gains the new name, nothing removed) and the mean test's stores
    clashing with a store an earlier test left registered.
- pipsystem `2c17bd9c67cf61bfde516ce974218a5872f97897` and
  `29e4481835ddb200db87c00988c97c2546e5f00e` (pin moved to b06fd10):
  `tools/release-run/run-release.R` (stage `means`; `check` lists pipster);
  `tools/release-run/install-main.R` (pipster 1a35556 before pipdata; pipdata
  pinned to b06fd10, which must be pushed before the install finds it).
- Release library (`~/Library/Application Support/pipsystem/R/arm64/4.6/main`):
  pipster 0.0.0.9002 at 1a3555647f7389f0e7e19ac24abba959181970e0 installed
  with `Rscript --vanilla tools/release-run/install-main.R pipster`.
- Temp share (not in Git), folder `kilo_temp/release-run-20261207`:
  `compare-published-COL.R` now reads the saved mean and requires it to come
  from the version the shared list records; the previous script is kept as
  `compare-published-COL-fmean-20261210.R`.
- `GLOSSARY.md` (local, excluded from Git): five terms.

Deviations from the plan (policy autonomous):
1. `pd_survey_means(countries = NULL, master = NULL, verbose = ...)`: `master`
   added so tests pass the shared list (as `pd_completeness_report()` does).
2. The saved table has a fourth column, `version_id_deflated`. stamp skips a
   save whose content is unchanged (stamp df67ba4 `R/IO_core.R:251-256`), so
   without it a new parent with the same mean would never be recorded and
   the mean would be recomputed on every run.
3. A saved mean is current only when stamp says not stale **and** it comes
   from the version the shared list names (review finding 1).
4. Before deciding, the function checks that stamp finds the parent by its
   address (`st_latest(parent_path, alias = NULL)`); if not, the file fails
   (review finding 2: otherwise staleness could never fire).
5. Review: one read-only Opus reviewer covering the data-risk roles, not the
   eight Kilo agents (not available in Claude Code).

## Checks run
- Checkouts at start: pipsystem feat/release-run-20261207
  b1e40d315343f54dfe0bf0240da9db7e1629a120 (one unrelated uncommitted file,
  `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md`, untouched); pipdata
  feat/process-what-we-have 2949f67b4f2d01c3a7b16e000718d5ceb8c11ea7, clean.
  Read only: stamp checkout is on ready_cran a9413131b4ef0302ff3ab7b4803f98ed9249af35;
  the installed stamp df67ba4b5a8ce37990a14acd008fbdbad62e1c97 was read with
  `git show df67ba4:...`. pipster checkout PROD
  1a3555647f7389f0e7e19ac24abba959181970e0 (on origin only in branch
  feat/m2-offline-test-release). pipload installed 4ef0d90a974cb6ff0725da69373bde421dd04ad5
  read with `git show`.
- Trial, plain mode with a parent in another store:
  `Rscript --no-init-file kilo_temp/m2-mean-step-20261211/trial-plain-mode.R`
  → `TRIAL PASS` (3 of 3), log `kilo_temp/m2-mean-step-20261211/trial-plain-mode.log`.
- Red phase: `test-pd-survey-means.R` failed before the function existed
  ("could not find function pd_survey_means").
- Required check, pipdata at 53f6cf6, release library plus
  `devtools::test(filter = "pd-survey-means|dependency-contract")`:
  pd-survey-means 26 passed, dependency-contract 9 passed, 0 failed
  (again at b06fd10 with dependency-api-contract and pipdata_dlw_process). Covers:
  2.5 saved; second call computes nothing (one saved version); a new parent
  version computes again (4); a file without `weight` is recorded and the
  others go on; GROUP listed, not computed; a new parent with the same mean
  is recorded once; the mean follows the version the shared list names.
- Mutation check: without `version = version` in the read, only the new
  "follows the version" test fails (2 failures); file restored, `cmp` equal.
- Review (data-risk, read-only Opus): no P0; comparison cannot give a false
  PASS. Fixed: findings 1-4, the caller's table no longer modified, the
  comparison's version check is NA-safe. Not changed: 5 (see Gaps), 6 (pin
  moved to 53f6cf6).
- Full pipdata suite, release library plus `devtools::test()`:
  - at 53f6cf6: 3201 tests, 3 failed, 49 errors; the 3 failures and 4 of
    the errors were this task's (fixed in b06fd10). Log
    `kilo_temp/m2-mean-step-20261211/pipdata-full-suite-53f6cf6-all-reports.log`.
  - at b06fd10: **3227 tests, 0 failed, 45 errors, 5 skipped**. The 45
    errors equal the plan's known baseline (closed plan:496) and sit in
    `test-m2-engine-authority.R` (39, need a saved run folder),
    `test-m2-one-survey-acquire-format.R` (5, need `E:/`),
    `test-dependency-manifest.R` (1, lease owner alive). Log
    `kilo_temp/m2-mean-step-20261211/pipdata-full-suite-b06fd10.log`.
- ClickUp: comment 1700670000041133 on task 1gar0bknz21 (check passed);
  comment 1700670000042171 after the real run.
- Approved by Andres in chat (2026-12-11): "approved: push pipdata and run
  means COL".
- Push: `git -C .../pipdata push origin feat/process-what-we-have` →
  `2949f67..b06fd10` (updates pull request 47).
- Install: `Rscript --vanilla tools/release-run/install-main.R pipdata` →
  receipt `pipdata 1.0.0 b06fd10e87685426b946ec7360480c6f535cff3c`.
- Real run: `Rscript --no-init-file tools/release-run/run-release.R means COL`
  → exit 0, "Survey means: group 1, computed 48." Log
  `kilo_temp/release-run-20261207/means-COL-20261211T132714Z.log`. Store
  `/Volumes/pip-1/PIP_ingestion_pipeline_v2/pip_repository/pip_means`.
  Warnings: the shared list has no primary key recorded; file locking is not
  supported on the share ("Use one writer at a time").
- Comparison: `Rscript --vanilla kilo_temp/release-run-20261207/compare-published-COL.R
  .../published-pip-COL-20261209.csv` → exit 0, "Count: FAIL 6, PASS 20";
  the 26 rows (year, pip_id, version, mean, published, difference, result)
  equal the baseline log `compare-published-COL-20261210T184413Z.log`. Log
  `kilo_temp/release-run-20261207/compare-published-COL-20261211T132714Z.log`.
  **V1: PASS.**

## Gaps
- NOT RUN: a second real `means COL` run (expected: all 48 `current`). It
  belongs to Phase 3, step 3 (rerun checks).
- `pipmd_mean()` stops on any missing welfare or weight value; the old
  `collapse::fmean()` dropped them silently. No Colombia file failed, but
  another country may.
- The comparison's `rows` column is now NA (it reads the saved mean, not the
  survey). Cosmetic.
- The pipsystem branch `feat/release-run-20261207` is not pushed (not
  approved).
- Six years still FAIL (1992-2001 HIST/ECH and 2020); they are outside this
  step, unchanged from the eighth run.
- Parents are recorded by absolute address. A different Mac mount name or a
  Windows session makes every file fail loudly (deviation 4), not silently.
  Already in the plan's Later (Windows).
- A stamp `default` alias pointing elsewhere made stamp miss the parent
  (review probe E); deviation 4 turns that into a visible failure.
- A changed mean function is not detected (D2 = A); pipster is pinned by SHA.
- Columns are `welfare_ppp_*`, not the Decided `welfare_YYYY`
  (`SYSTEM_DESIGN.md:416`); the table stays provisional.
- No test of the `countries` filter (it reuses `pd_survey_country()`).
- `roadmap.json` still links the feature to the old plan (not changed:
  outside the allowed files).
