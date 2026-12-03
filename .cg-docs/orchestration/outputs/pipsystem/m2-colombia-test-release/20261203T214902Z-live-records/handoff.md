---
schema: pip-handoff-v2
project: pipsystem
task: m2-colombia-test-release
run: 20261203T214902Z-live-records
status: blocked
updated: 2026-12-03T21:49:02Z
owner: cg-work
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: 6e0db66c88d260c4b47829b8c9ec92e2334d1c3c
plan: .cg-docs/plans/2026-12-02-m2-colombia-test-release.md (working copy)
next: Identify a matching survey archive or documented revision link and an archive of the April selections or a recorded replacement decision.
---

## Summary
The active PIP share is now mounted. The March production survey row identifies V04/V01, not the required V02/V09. The April catalog names all six intended versions; none is present at the catalog path. The earlier report's search limit no longer applies to these locations.

## Changes
Evidence only; no package, data, plan or release change.

## Checks run
Matched mount server/share to the private map. Inspected eight aggregate FST files in the supplied March estimations folder. One national COL 2010 income row in survey_means (430), survey ID COL_2010_GEIH_V04_M_V01_A_PIP_PC-GPWG. prod_svy_estimation (498) and dist_stats (521) agree on the survey mean. interpolated_means and prod_ref_estimation (1974 each) also identify that survey. lineup_dist_stats (1962) has no survey ID; prod_refy_estimation (1502) lacks the needed values; lineup_years has no survey ID or mean. No documented rounding rule found. Production numbers are not copied here.

Read the April aux_data and aux_metadata .stamp/catalog.qs2 files, checked all six selected artifact paths and compared saved metadata. The selected IDs and retained IDs are in the work report's six-role table. All six retained files exist under different IDs; recorded content fingerprints match, not newly verified file contents. No parent links in either catalog. No auxiliary version IDs found in the checked update log versions. Checked source references against April GitHub branches: matches for five saved source file IDs; GDP did not match. The pip_info releases.csv at 12fceeb07c61d599129c25581bd5a9ee40c61638 lists the release and identity only. No producers or survey pipeline ran.

## Gaps
No evidence connecting the two survey revisions, no matching independent mean or precision, and no verified authorization to substitute retained versions. No Phase 1 start. GitHub source identity is not the stored processed version identity.
