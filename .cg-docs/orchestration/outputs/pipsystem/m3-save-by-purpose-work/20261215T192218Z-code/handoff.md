---
schema: pip-handoff-v2
project: pipsystem
task: m3-save-by-purpose-work
run: 20261215T192218Z-code
status: completed
updated: 2026-12-15T22:00:00Z
owner: Claude Code (plan execution, steps 0 to 6)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: a96f2ca62b81c48e91776d606601e95a9f5e3ff8 (plus this handoff and the qmd, committed after)
plan: .cg-docs/plans/2026-12-15-m3-save-by-purpose.md (approved, commit 4c063daf21788e6db758d42b3d85e1e87367a946)
next: Andres reviews; push and merge on his word; decide where gd_type of 6 GROUP files comes from
---

# M3: save each module by purpose (steps 0 to 6)

## Summary

All steps done. Clean-only real run of COL, JPN, BGD, CHN (20261207_TEST): 103 survey-module lines, 95 saved (`pip_pc` 68, `pip_tm` 27), 8 not saved with a reason, 0 with neither. Result: `experiments/m3/save-by-purpose.qmd`. Nothing pushed.

## Changes

- pipdata worktree `/Users/acastanedaa/temp/pipdata-m3-save-by-purpose`, branch `feat/m3-save-by-purpose` from `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f`: `5602821dabb9d9d28b957649d586cb7a88c46d0b` (clean-only), `56574fb827e79716ef602b10d469791f2bf8e7fb` (review fixes), `91855d57b2eea460f05cdf71126c484033d955ec` (stores), `4ffdd39be2be687196e106b5e2913c7d42a157a5` (synthetic GROUP), `7118a191c167f87d178bdee04821de08117b31ba` (log line per save). Installed in the release library from `7118a19`.
- pipsystem: `f8f75c89ea617947bc7f016f268bf34cf418f097`, `1cb8142da354fa4665e00b1a8b3cb63aad31424a` (`--clean-only`), `b9e8e579fb5580115ebe08f2aa71fb3174387de8` (status by store, saves log), `e139612b2e51d06952820afeae7098704aceb806` (install from a local commit), `a96f2ca62b81c48e91776d606601e95a9f5e3ff8` (status tool reads PFW `survey_coverage` and INC/CON).
- Shared stores: new `pip_repository/pc_data/surveys` and `tm_data/surveys`; shared survey list was `717889e27e14de67` before the run. Old `pip_data/surveys` unchanged.

## Checks run

1. Start: `git rev-parse HEAD; git status --porcelain` → exit 0, `3eef731…`, only the M2 plan modified (not mine). `pkgmap.R check` → exit 0.
2. Step 0 (read `gdm` and the validation list) → exit 0: gdm has a mean for every validated GROUP file (CHN 23 rural+urban, BGD 3, COL 4).
3. Baseline C4 at `5b410d2` (`run-tests.R`, release library, no failure limit) → exit 0: 738 tests, 45 fail (39 need `PDM2_RUN`, 5 need a Windows E: drive, 1 lease). The plan's "10 known" counted an early-stopped run.
4. C1 → exit 0; control without the planner fix → 1 fail, "attempt to set an attribute on NULL".
5. C2, C3 → exit 0; C3 control (gdm input off) → the replan test fails.
6. C4 after each step, `compare-suite.R` vs baseline → exit 0, 0 newly broken; last: 754 tests, the same 45 fail.
7. Reviews (read only): step 1 Opus, step 2 Sonnet, step 3 Opus, step 4 Sonnet, whole pipdata diff Opus. Blocking findings fixed: synthetic rows inherited a stale data.table index; an old shared-list row counted as saved. Whole diff: nothing blocks; no path deletes or overwrites shared files.
8. `Rscript --vanilla tools/release-run/install-main.R pipdata` → exit 0, pipdata RemoteSha `7118a19…`.
9. C5 `run-release.R process COL JPN BGD CHN --clean-only --bootstrap --times=m3-save-by-purpose/stage-times.csv` → exit 0, 20:43-21:23 UTC; 95 succeeded, 8 failed with reasons.
10. `survey-status.R --countries-file …/countries-4.txt --out m3-save-by-purpose/status-processing.csv` → first exit 1 (PFW column `reporting_coverage` absent; INC/CON not matched), fixed (plain fix), rerun → exit 0. `--times` left out: it requires validate times and only `process` ran.
11. Saves log vs status: 95 = 95, same store and version for all. `find pip_data/surveys -newermt <run start>` → no files.
12. `test-survey-status.R` → exit 0 after each change.
13. Final simplification review (Opus, report only): core minimal. Could go now: the status tool's "no store or version" check (cannot fire) and its own copy of the store rule (call `pipdata:::pd_clean_store`). Later: the local-commit install (at push), `pd_clean_store`/`pd_synth_abort` out of fingerprints, merged duplicate tests. Not applied (report only).
14. ClickUp comment on 1gar0bknz5a; status set to in progress.

## Decisions

- D1 `clean_only` is an explicit `pd_run_pipeline()` argument. D2 gdm is a GROUP clean input (`aux_gdm`) compared by content. D4 full runs load gdm too, so both routes plan GROUP alike.
- D3 Only help files of changed functions regenerated. D5 catalog-read budget 13 = 1 + 4×3 became 1 + 5×3 (one more store; same rule). D6 `pd_clean_store` in the metadata and deflate fingerprints.
- D7 Tests that register stores hold temporary `pip_pc`/`pip_tm`; before, they made a stray `smb:` folder in `tests/testthat` (removed; no files).
- D8 A GROUP file with no area takes the survey's only gdm mean (COL urban-only surveys).
- Logs and tables: kilo_temp `m3-save-by-purpose/` (run1-process.log, process-saves.csv, process-conditions.csv, status-processing.csv, suite CSVs).

## Findings

- `gd_type` comes from the survey file (`R/inv_dlw_load.R:178-180`), not PFW (plan R3). Six BGD/COL GROUP files lack it ("There is no gd_type variable"); gdm has a `gd_type` column, PFW none. Open: which file should give it (Andres).
- CHN 1990 and 1993 rural synthetic means miss the 0.1% check (0.14%, 5.7%).

## Gaps

- Rows of other countries in the shared survey list point to versions in the old `pip` store, but readers now pick the store from the module (`R/pd_release_record.R:98`, `R/pd_deflation.R:445,522,550`, `R/pd_metadata_refresh.R:68`). Do not run `means`/`record` before the master records the store (`R/reconcile_pip_inventory.R:38-40`).
- `path_data` in the master is not updated at clean (pre-existing); old paths sit beside new versions.
- Synthetic files keep class `pipgd` with weight 1 per area; deflation of them is for the deflation talk (Q2).
- The fingerprint hashes `sd_create_synth_vector` only, not its wbpip helpers or version.
- The old `process_data()` route still saves to `pip` (plan Later). No test starts from a master with old-store rows (whole-diff review).
- Temporary: `/Users/acastanedaa/temp/pipdata-m3-baseline` (delete any time); the M3 worktree stays until merge.
