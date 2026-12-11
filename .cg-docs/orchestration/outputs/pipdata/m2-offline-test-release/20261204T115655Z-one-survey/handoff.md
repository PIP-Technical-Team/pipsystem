---
schema: pip-handoff-v2
project: pipdata
task: m2-offline-test-release
run: 20261204T115655Z-one-survey
status: partial
updated: 2026-12-04T12:10:23Z
owner: one-survey acceptance worker
repo: /Users/acastanedaa/Developer/pip/pipdata
branch: fix/m2-cpi-admission-checkpoint
head: ca2e210faab2e578bc2bae244ff628a12f4355a9
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md (blob f1691d2ab496588b7b961bb3a5bb42cdf931c39a)
next: Main integrates the bounded raw-ID fix and reruns the Phase 1 case in the confined installed runtime.
---

# Phase 1 offline one-survey acceptance

## Summary

Added one case to the existing integration test before changing runtime code. The case uses the public acquisition, validation, cleaning and price-adjustment APIs. Main reported a baseline failure after seven assertions: validation read the lowercase saved raw ID, then cleaning tried the uppercase display ID. No Phase 1 pass is claimed.

## Changes

- `pipdata/tests/testthat/test-one-survey-upstream-acceptance.R:313-427` adds the Phase 1 case; all earlier assertions remain. Final file blob: `7fede1a964b13913a4d0025a106c9ad3cef249c2`.
- `pipdata/tests/testthat/helper-one-survey-upstream-acceptance.R:41-113,325-523` extends fixture configuration and adds the local save, DLW transport, product snapshot and fresh-reader helpers. Final file blob: `fb1ac03377ed39df4c8481a184f888adb265657e`.
- The test uses local `20261204_TEST` configuration and separate `ZXA_2012_SYNPHASE_V01_M_V01_A_GMD_GPWG` and `ZXA_2013_SYNBAD_V01_M_V01_A_GMD_GPWG` identities. Both have auxiliary inputs saved through `pipaux:::pip_aux_save`. Only `dlw_server_catalog` and `dlw_get_gmd` are substituted. The initially empty acquisition inventory is a real storage prerequisite of `pipdata_get_gmd` (`pipdata/R/pipdata_get_gmd.R:1019-1071`), not a saved product.
- The expected daily welfare is `16, 64` (`5840, 23360` divided by 365); divide by CPI 4 and PPP 2 to get `2, 8`, with weights `1, 2`. The child is launched with `Rscript --vanilla` and compares exact input and output reads with writer receipts. For the invalid survey the test requires the specific missing-weight diagnostic and compares product file paths, hashes, modification times and version catalogs before and after. Acquisition and validation records are treated as diagnostics under the plan (`:53`), consistent with `pipdata/R/pipdata_validate_gmd.R:1729-1779`.
- No runtime file edits by this worker, commits, data downloads, ClickUp updates, or publication.

## Checks run

PASS: `git rev-parse --show-toplevel --abbrev-ref HEAD`, `git rev-parse HEAD` and `git status --short --branch` confirmed the requested package branch, SHA and a clean starting tree. The hub is on `main` at `db9f04a9d80d1064ebda227ddba64b174bcc75a6`; `git hash-object` confirmed the plan blob above.

PASS: `git diff --check -- tests/testthat/test-one-survey-upstream-acceptance.R tests/testthat/helper-one-survey-upstream-acceptance.R` at the final test blobs.

The first worker attempt used `/usr/bin/sandbox-exec` with `deny network*` and writes allowed only under `/Volumes/m2-offline-115655` and to `/dev/null`, plus `Rscript --vanilla` and `testthat::test_dir` with the installed package and filter `^one-survey-upstream-acceptance$`. R did not start: `Fatal error: creating temporary file for '-e' failed`. `stat` and `hdiutil info` confirmed the volume was no longer mounted. The worker did not rerun in an unapproved location.

Main separately reported the early red result on the baseline installed package, before the raw-ID runtime fix. The seven assertions through acquisition and validation are not full V1 evidence. `pipdata/R/pipdata_dlw_compare.R:574` and `pipdata/R/inv_dlw_load.R:15-29` show the storage-ID/display-ID boundary. Main owns the confined run record and rerun.

Other package source SHAs read: `pipaux` `456cdd4bbb038f5df342754db1118b0d6c6ff3ee`, `pipfun` `7d534516a8c17c33d537681610eccd4c29211762`, `pipload` `4ef0d90a974cb6ff0725da69373bde421dd04ad5`, `stamp` `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d`, and `wbpip` `ae0d3937bc61b27fa4566e72a75c56e562ac7f88`. `wbpip/R/deflate_welfare_mean.R:32-34` confirms the formula. Main's uncommitted `inv_dlw_load.R` fix appeared after the initial baseline and is outside this worker's patch.

## Gaps

- macOS V1: FAIL at clean load in main's baseline report. Exact reopen, input resolution and numerical adjustment were NOT RUN in that baseline. V2 was NOT RUN. Windows V1 and V2 were NOT RUN; no verified executor. Later phases and review gates were outside the worker's assignment.
- Do not treat the legacy price-adjustment path as meeting the Decided column rule. `pipdata/R/pd_deflate_pipeline.R:501-520` calls the strict exact-input adapter, but `pipdata/R/pd_deflation.R:1119-1138` emits `welfare_ppp_2017_01_01`, not `welfare_2017` (`SYSTEM_DESIGN.md:162`). No decision was made about changing the legacy interface or choosing between multiple vintages for a year. The test still requires `welfare_2017` and does not rename the result.
- The exact reader uses the existing persisted dependency record as evidence, not as a planner or as a replacement for application calls. The legacy writer does not send Stamp parent pins (`pipdata/R/save_pip.R:91-95`); the test does not claim named-release lineage, row-level invalidation or a new rule for either.
- The earlier V3 loader observation expects an uppercase ID (`test-one-survey-upstream-acceptance.R:176,180-181`). Recheck it when running the old suite after the raw-ID fix. Preserve its exact version and numerical assertions.
