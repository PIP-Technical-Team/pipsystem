---
schema: pip-handoff-v2
project: pipsystem
task: m3-continue
run: 20261221T230229Z-coordinator
status: completed
updated: 2026-12-22T17:27:59Z
owner: Claude coordinator (Opus 5.5, high, T3 Code)
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: ab60579066593b31551e726d6f7df65193b74012
plan: .cg-docs/plans/2026-12-21-m3-rebuild-25-files.md rev 1 (active; scope cut by Andres, option A; done); .cg-docs/plans/2026-12-21-m3-04-run-report-table.md rev 1 (withdrawn: not task 04's scope; see Corrections)
next: a new coordinator session runs .cg-docs/plans/2026-12-22-stamp-planner-reads-once.md rev 1 (approved by Andres). This session is closed. Independent of it: 06a. Later, Andres: how failed surveys are released once stamp decides; merges of the pipdata branches; the uncommitted pipsystem files of Dec 18-21.
---

# M3 · rebuild done for the 4 COL raw files; 21 left to the expansion; 04 planned
## Summary
State matched the [previous handoff](../20261221T155053Z-coordinator/handoff.md) (SHAs, release library stamp df67ba4 / pipdata 97507a8, 4 SMB mounts). Approved rule added to AGENTS.md "Autonomy" (a plan's approval covers the real-data runs it names). Rebuild step 1: the 21 formatted files and their 21 sources fail the strict check, and none is on the test release's validation list (4 pilot countries only), so step 3 could not run; Andres chose option A (21 wait for the M3 expansion). Step 2: the 4 COL GPWG raw files were downloaded again from live DLW: 4 new versions pass the strict check and equal their previous versions. The Dec 18 NOT RUN comparison ran: old and current source versions hold the same welfare values (row order differs). Three branches pushed. Next task 04 needs Andres (Open item).
## Changes
- pipsystem `8aa5295`: tools/release-run/force-download.R + tests (Astra, fresh Opus review, coordinator fix). Uncommitted: AGENTS.md rule line; rebuild plan (approval, decision A); new 04 plan; 5 steps rows; notes/m3-survey-coverage.md Dec 21 update; this folder.
- pipdata `feat/hash-method-v2` `5f5f3eaac9269f0547aadad34dcb4314b1d97900` (Remotes pin → stamp f642614).
- Pushed: stamp feat/hash-r-version-free `f6426144b8d92e32ecd1ec075b2b746c91fdbe83`; pipdata feat/hash-method-v2 `5f5f3ea…` and feat/m3-dlw-revisions `b9e4edbd73c05eeb3e7fd495939c309fc62ad26a` (also published parents f196cb6, 97507a8; scanned: no private addresses or credentials). No merge, PR or tag.
- Shared store `dlw_data`: 4 new versions (386ec68ead2bc946, 2291f82ed9960873, 216fcd632aa6441f, 2653ad74ad53c0a0). Nothing else written.
- ~/.agents/my-style.md learned rule (label "you"/"I"); style log line.
## Checks run
- `probe-latest.R` → 0; only the master changed since Dec 18 (dca85f79… → 61e700ee7876337c).
- `scope-21.R` → 0; 21 FAIL as Dec 18; sources 21 FAIL; validated 0 of 21. `probe-validation.R` → 0; validation list 288 rows, 4 countries; DLW lists all 21.
- `sources-4.R` → 1 (expected: same 4 raw FAIL as Dec 18, R 4.5.2).
- `Rscript --vanilla tests/release-run/test-force-download.R` → 0, 5 tests.
- `force-download.R raw-4.txt` (23:15–23:18 UTC) → 0; 4 done, strict TRUE, same_as_before TRUE.
- `compare-4.R` → 0: same rows; 19 shared columns, 8 identical by position. `compare-4-detail.R` → 0 (one plain fix: haven labels): all numeric columns equal once sorted; subnatid2/3 recoded; old-only countrycode, subnatid; current-only welfaretype, subnatid1, gaul_adm3_code, code.
- `pipsys.R check-doc` on the two plans and the coverage note → no problems. Syndesmos refresh → 2 modified, 833 files.
- ClickUp: get 02; comment on 02 `1700670000060423` (key `[host-op:pipsystem-m3-20261221T2302-5a-rebuild]`); read-back shows it. **ClickUp sync: 2026-12-21T23:20Z, verified; 3 calls; pending: none (04 comment waits for Andres's decision).**
## Gaps
- The 21 older-store files (16 countries, IDs in `scope-21.R` output) stay unverified until the expansion.
- The validation list still names the old R 4.5.2 raw versions for COL 2021/2022; the next `validate` run picks up the new ones. Rebuilt hashes are obj-v1 on R 4.6.2 and fail again after an R upgrade until the obj-v2 rollout (plan Gaps).
- "Same values once sorted" compares columns one by one, not whole rows.
- Uncommitted pipsystem files from Dec 18–21 sessions (AGENTS.md also holds older uncommitted edits); not swept into commits.
- The engine choice is Andres's. The full list of outcomes of a processing run is not saved; whether and where to save it is not settled.
## Open-item evidence (task 04, SYSTEM_DESIGN.md:237, read at pipdata 5f5f3eaac9269f0547aadad34dcb4314b1d97900)
- `pd_run_pipeline()` has two routes. With `recipes` it runs `pd_engine_run()` and returns a data.table of stamp feedback (`pipdata/R/pd_run_pipeline.R:349-352,509`; added 2026-10-28, `36ea541`, "opt-in stamp recipe authority"). Without `recipes` it runs the staged executor and returns the list `pipdata_pipeline_result` (`pipdata/R/pd_run_pipeline.R:347,880`; `pipdata/R/pipeline_run_result.R:99-138`; added 2026-08-26 to 09-01, `16ffca2`, `d6f6d3d`).
- The list predates the Decided item (approved 2026-10-07). It mixes the run record (run_id, plan_hashes, manifest_before/after, log_ref, times) with feedback (counts, per-stage unit tables); the design keeps these separate.
- `tools/release-run/run-release.R:338` calls the older route (no `recipes` in the file). The recipes route rejects force, countries and clean_only (`pipdata/R/pd_run_pipeline.R:497-505`).
## Root cause (task 04 study, read-only, 2026-12-22; pipdata 5f5f3eaac9269f0547aadad34dcb4314b1d97900, pipsystem 8aa529513fa4d0db538ca52f9ba5e608d3ae8eb2 plus uncommitted files)
- Two engines in one function, and the choice between them was never made. The older route decides reruns with pipdata's own manifest and planner (`pipdata/R/dependency_execution.R:712` `pd_snapshot_current`; `pipdata/R/dependency_plan.R:1` `pd_dependency_plan`); stamp's planner (`st_plan_rebuild`, `st_rebuild`) is called only inside `pd_engine_run` (`pipdata/R/dependency_execution.R:65-213`, calls at 145, 149). This contradicts Decided `SYSTEM_DESIGN.md:208,239,339` (stamp decides what reruns). Already recorded on 2026-10-30 in `notes/pipdata.md:118` ("an architectural mismatch to resolve"), with the advice not to add a second source of currentness without a decision (`notes/pipdata.md:116`).
- The recipes route (M2 task 03, "done", DELIVERY_PLAN.md:199) follows the design but is test-only by contract: recipes allow only base R plus `pd_deflate_microdata`, and it "does not activate production stages" (`pipdata/R/pd_run_pipeline.R:400-475`). Real cleaning cannot run there. Since the Dec 8 plan (`.cg-docs/plans/2026-12-08-m2-process-what-we-have.md`), real work runs on the older route; no plan records that choice (grep for "recipe" in Dec 8–21 plans: none).
- Run record: the list is returned and then dropped. A summary goes to the in-memory `pipdata_log` (`pipdata/R/pd_run_pipeline.R:213-275`); only the download stage saves a log checkpoint (`pipdata/R/pipdata_dlw_process.R:479`). So the Decided "persistent run records" (`SYSTEM_DESIGN.md:237`) do not exist for processing.
- Downstream: rerun tasks 11, 13, A4, A6, B3 and D1 (DELIVERY_PLAN.md:108-136) all assume one rerun authority.
## Corrections (2026-12-22, replaces what differs above)
- **Task 04 is not blocked.** Its row (DELIVERY_PLAN.md:101) is the survey comparison report; items a-d are covered by tests (`m3-continue/20261220T020700Z-coordinator/checks.md`, "04 acceptance map"). The return type of `pd_run_pipeline()` is a separate mismatch with SYSTEM_DESIGN.md:237, noted beside 04 on December 19.
- **The two engines were on record** (pipdata plan `2026-10-26-m2-pipdata-authority.md`; review `pipdata-upstream-review/20261103T152032Z-orchestrator`). The later decision to connect them is what is missing.
- **Some run files are saved:** `run-release.R process --times=` writes process-conditions.csv and process-saves.csv (:520-575); `record` saves the exact file versions. The full outcome list is not saved.
- **Rerun tasks are affected, not blocked:** 11, 13, 17, A4 and A6 need one rerun authority. D1 and B3 were overstated.
## Decision brief checks (2026-12-22; scripts in this folder; made-up data except code-mix.R)
- `partial-code-change.R <helper from pipdata 97507a8>` -> 0: after a code change, Colombia first, Peru redone 0 of 1 in clean, metadata and deflate; without the Colombia run, 1 of 1. Defect confirmed.
- `code-mix.R` (read-only, aggregates) -> 0: build record generation 190; 103 clean files, one code version, same as installed; no metadata or deflate records.
- `stamp-planner-limits.R` -> 0: input in another store refused; used-rows fingerprint and code change select the right file; plan 4.9 s for 400 files on local disk.
- ClickUp: no calls since 2026-12-21T23:20Z (3 this session). Superseded by the sync line below.
## Decision and results (2026-12-22)
- **Decided by Andres (chat):** path 1, join the two engines, and fix the defect. Brief: `.cg-docs/brainstorms/2026-12-22-m3-which-engine-decides-reruns.md` (decided; trial result added).
- **Fix:** pipdata `fix/m3-partial-run-code-record` `0be39cf216b97c78e4883725d343744f8e749298`, parent 97507a8a469457147d1fc98964dab15b3f6fea6e. Written by Astra (medium), checked by the coordinator. Merges cleanly with feat/hash-method-v2 and feat/m3-dlw-revisions (`git merge-tree`). Pushed and installed later the same day (next section); not merged. pipdata's checkout is on this branch; feat/hash-method-v2 is unchanged at 5f5f3ea.
- `run-suite.R` (new, reusable) -> 773 blocks, 3,720 checks, 0 failed, 11 known errors, 5 skipped.
- `price-adjustment-trial.R <helper>` -> 23 cases on 97507a8: older engine wrong in 2, stamp wrong in 2. With the pipdata folder as second argument (0be39cf): older engine wrong in 1 (it repeats an unchanged error).
- `failure-release.R` -> known error: correction plus review releases it; unrecognised error: nothing does.
- Syndesmos refreshed after the commit.
- **ClickUp sync: 2026-12-22T16:55Z, verified.** Comments 1700670000061419 (05), 1700670000061420 (04), 1700670000061421 (11), keys `[host-op:pipsystem-m3-20261222-5f-partial-run]`, `-5e-scope]`, `-55-engines]`; 6 calls today, 9 this session; statuses not changed; pending: none.
## Push, install and timing (2026-12-22, approved by Andres in chat: "push, install and time it")
- **Pushed:** pipdata `fix/m3-partial-run-code-record` `0be39cf216b97c78e4883725d343744f8e749298`; origin shows the same SHA. No merge, PR or tag.
- **Installed:** release library pipdata `0be39cf…` (was 97507a8…); stamp df67ba4 and the rest unchanged. Pin in `tools/release-run/install-main.R`, pipsystem `ab60579066593b31551e726d6f7df65193b74012` (local commit, not pushed).
- After the install: `partial-code-change.R` -> Peru redone 1 of 1 in clean, metadata and deflate, also after the Colombia run. Code fingerprints of the three stages are the same before and after, so the install causes no rerun. `code-mix.R` -> 103 clean files, all with the installed code.
- `planner-timing.R` -> this Mac's disk: 12 to 16 ms per unchanged file, 10 to 160 files. Shared drive (`kilo_temp`): save 32.7 s per file, plan 55.2 and 48.2 s for 10 files; stopped before 20 files by its time limit; 498 s in all.
- The script could not remove its share folder (`test folder deleted: FALSE`). Only empty folders were left; removed with `rmdir`, and the folder is gone.
- `planner-trips.R`, `planner-file-size.R` (local): about 60 disk calls per unchanged file (upper count, some are nested), 5 reads of the version list, data file read about 3 times.
- `plan-country-timed.R COL` (read only, pipeline store; the Dec 11 `plan-country.R` with a timer) -> pipdata's planner: 156 steps in 12.6 s, then 5.5 s. It would rebuild 4 clean files (`aux_gdm_changed`) and make 52 metadata and 52 price-adjusted entries that the build record does not have. Nothing was run.
- `read-speed.R` (read only) -> 20.7 MB in 1.8 s; two small files 0.3 and 0.5 s.
- **Gaps:** the two planners were timed on different servers (`kilo_temp` and the pipeline store); the share figure rests on 10 files; not timed on Windows, where the worldwide run is planned; the 4 clean files marked `aux_gdm_changed` were not studied.
- **ClickUp sync: 2026-12-22T17:22Z, verified.** Comments 1700670000061520 (05) and 1700670000061521 (11), keys `[host-op:pipsystem-m3-20261222-5f-installed]` and `-55-planner-time]`; 10 calls today, 13 this session; statuses not changed; pending: none.
- **Approved by Andres (chat, "option 1, go"), not started:** plan `.cg-docs/plans/2026-12-22-stamp-planner-reads-once.md`. In short: stamp branch from df67ba4b5a8ce37990a14acd008fbdbad62e1c97 (the installed commit, so the new hash method is not mixed in): one read of each version list per plan, each data file read at most once, the check for missing or damaged files kept.
- **Rule added at Andres's request:** AGENTS.md, Records, "Short sessions" (uncommitted, like the older edits in that file).
