---
schema: pip-handoff-v2
project: pipsystem
task: m3-step1-work
run: 20261214T213940Z-code
status: blocked
updated: 2026-12-14T23:15:00Z
owner: Claude Code (/cg work, M3 step 1)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 86e567c9eb09b8e6bcf19033dc5425e2ce1c8d50
plan: .cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md (in-progress)
work-report: .cg-docs/work-reports/2026-12-14-m3-step-1-survey-means-for-test-countries.md
next: Andres narrowed the goal (see "Update after the stop"). A new short plan replaces this one after he reads the overcomplication review; S2, S5, S6 and BRB are set aside until then.
---

# M3 step 1 work: S1 to S4

ClickUp: subtask `1gar0bknz5a` (parent `1gar0bknz25`, verified with `clickup_get_task`). Comment `1700670000047325` posted (progress and block). Status left at "to do".

## Summary

- S1 done: fifth test country **BRB**: one micro survey in scope (2016, BSLC, consumption) with CPI and PPP but no PCE value. C1 verified (record `0003`). Counts printed by C1: 2542 surveys in scope, 93 countries with at least one survey lacking a value, 309 such surveys.
- S2 stopped before any change: C3 (whole pipdata suite) fails on the unchanged pipdata `5b410d2` (record `0006`). The plan: "if it fails there, S2 stops and Andres decides."
- S3 done: `tools/release-run/survey-status.R` and `tests/release-run/test-survey-status.R`. C4 verified (record `0009`); three broken copies of the tool fail the test (record `0010`).
- S4 code done, check waiting: `run-release.R` takes `--countries-file=` and `--times=`, writes a time row per stage and, for `process`, `process-conditions.csv`. C5 needs run A1 and S2.
- S5, S6 not started (outside this session's scope, per Andres).

## Changes

| Commit | Files |
|---|---|
| `6098aa228ceb77a4178d314823641ffb556ba0d9` | `tools/release-run/find-missing-price.R`, `tools/release-run/m3-test-countries.txt`, work report, evidence, plan status (`in-progress`, set by `cg.py new work-report`) |
| `9a42d5eaa51fe019c344b6657f0c30ede06c7768` | `tools/release-run/survey-status.R`, `tests/release-run/test-survey-status.R`, work report, evidence |
| `86e567c9eb09b8e6bcf19033dc5425e2ce1c8d50` | `tools/release-run/run-release.R`, work report, evidence |

Not pushed. `GLOSSARY.md` (local, excluded from Git): five terms added. No pipdata file changed; no pipdata branch created.

## Checks run

1. Start: `git rev-parse --abbrev-ref HEAD` → `plan/m3-widen-to-all-surveys`; `git rev-parse HEAD` → `f305ff1ab0e853c7207e0749c1eadfdd9d0026d6`; `git status --porcelain` → only ` M .cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not mine, untouched).
2. pipdata worktree `~/temp/pip-release-20261207/pipdata`: `feat/process-what-we-have`, `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f`, clean. Read only.
3. `cg.py evidence` records under `.cg-docs/evidence/2026-12-14-m3-step-1-survey-means-for-test-countries/`: C1 `0002` exit 2 (before), `0003` exit 0; C3 `0005` exit 1 (dependencies not in R's default library), `0006` exit 1 with `R_LIBS` = release library then dev library (D4); C4 `0008` exit 2 (before), `0009` exit 0; ad hoc `0010` (broken copies caught), `0014` (times and conditions round trip); C5 `0012` exit 1 (before; no times file).
4. C3 failures (record `0006`, log in the session scratchpad): `test-m2-engine-authority.R` 9 errors, `stopifnot(nzchar(run))` at lines 26 and 349: needs `PDM2_RUN`, a Mac run folder with `evidence/current-parents.rds` and `phase2/`. `test-dependency-manifest.R:39`: `pd_lease_recover_offline()` aborts "The same-host lease owner process is still alive." for a process number set to `.Machine$integer.max` (test lines 36-45): looks like a macOS fault in pipdata's liveness check (inferred).
5. `cg.py guard` after S4: `FAIL no-evidence: check C5 is not verified` (expected until A1).
6. `cg.py validate` on the work report: problems 0, warnings 1 (final report section not written yet).

## Decisions (full list in the work report, D1 to D12)

- D1 "value present": CPI at base year 2021, PPP `2021_01_02`, PCE at the survey year; NA counts as missing.
- D4 C2/C3 run with `R_LIBS` pointing to the release library, then dev.
- D7 status reasons come from `process` conditions saved by `run-release.R`.
- D8 reporting level of a file = PFW `reporting_coverage`.
- D11 when S2 resumes, install pipdata from the local worktree at the pinned commit (no push needed).

### Evidence for Open items

None found.

## Update after the stop (2026-12-14, 23:15 UTC)

Andres's reply, word for word: "I agree with check and validate now; process after S2." In the same message he narrowed the goal (summary, his words in chat): focus only on downloading, formatting and saving survey data; GPWG and ALL each saved in its own folder; GROUP data turned into synthetic data; proper checks, validators and logging. No means or other estimates now. Deflation (one column per PPP year, as Decided in SYSTEM_DESIGN.md stage 4, or local currency plus metadata and deflation at load time) is to be discussed after the data are saved. He did not answer the C3 question or the BRB question. He asked for an overcomplication review.

Actions taken:

1. Overcomplication review dispatched (Opus, read only). Report: `.cg-docs/orchestration/outputs/pipsystem/process-complexity-assessment/20261214T230144Z-opus/handoff.md`.
2. A1, partial, as approved: `check`, then `validate COL JPN BGD CHN`, both with `--times=m3-step1/stage-times.csv`. BRB left out: it was chosen to test missing prices (deflation, now set aside) and its Confidential status is not confirmed. Log: `kilo_temp/m3-step1/a1-check-validate-20261214T230144Z.log` (share `wbgmsddg001.wb.ad.worldbank.org/povcalnet`, mounted at `/Volumes/povcalnet-2` on this run).
   - `check`: exit 0. Packages at the pinned commits (pipdata `5b410d2b65`, pipfun `a5b8ca60d1`, pipaux `aa712fbc13`, pipload `4ef0d90a97`, stamp `df67ba4b5a`, dlw `5315636f9a`, pipster `1a3555647f`; 10-character prefixes as printed). Release `20261207_TEST` registered: TRUE.
   - `validate`: exit 0, 23:02:14 to 23:04:32 UTC. 97 files for BGD, CHN and JPN: 97 valid, 0 invalid, 0 failed. The validation list now has 288 rows: BGD 44, CHN 23, COL 191, JPN 30, all `valid`.
   - Printed but not explained: "There were 50 or more warnings" (not shown), and "Git credentials are missing or invalid in non-interactive mode" three times.
   - `stage-times.csv` now holds two rows (`check`, `validate`), both `finished`.
3. Finding (measured counts, inferred cause): 50 of the 288 rows carry the checksum `d41d8cd98f00b204e9800998ecf8427e`, the MD5 of empty input (BGD 2, CHN 1, COL 34, JPN 13). Each survey path in `dlw_data` is a stamp folder holding the data file, a `.lock`, `stmeta/` and `versions/`; the data files are there (for example `col_2024_geih_v01_m_v01_a_gmd_gpwg.qs2/col_2024_geih_v01_m_v01_a_gmd_gpwg.qs2`, 9,919,474 bytes). ~~Inferred: the checksum is taken on the folder.~~ Corrected after the review: pipdata does not compute it. It takes `Checksum` from the datalibweb catalog and turns a missing one into `""` (pipdata `R/pipdata_dlw_compare.R:141-144` at `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f`, read). So the empty-input value most likely starts with datalibweb publishing no checksum for those files (inferred; where the MD5 of `""` is computed is not traced). Files are matched by name too, so a new DLW version is still found. Under Later. Read by the scratch scripts `empty-checksum.R` and `empty-checksum-2.R` (session scratchpad; no household row printed).

## Gaps

- S2 not done: no pipdata change, no C2 test, nothing installed.
- C5 not verified; no real-data stage run; the status tool's loaders have not read the release.
- Superseded: `validate` did not need A2 for the files already on the drive (97 files found for BGD, CHN, JPN). Whether every survey PFW lists for the four countries has a file is not checked.
- The 50 empty-input checksums: traced to the datalibweb catalog by reading pipdata; the datalibweb side not read.
- Overcomplication review done: `.cg-docs/orchestration/outputs/pipsystem/process-complexity-assessment/20261214T230144Z-opus/handoff.md`. Its 4a (a missing price stops formatting too), 4b (all modules in one folder, `pip_data/surveys`) and the checksum origin were checked at the cited lines (pipdata `R/pd_process_data.R:250,257`, `R/pd_aux_attr.R:99-102`, `R/pipeline_stage_cores.R:132-136`, `R/pipdata_dlw_compare.R:141-144`; pipfun `R/working_release.R:276,507` at `a5b8ca60d180921a373080f6a1da0299ebc2629f`). Its other claims were not re-checked.
- The "50 or more warnings" from `validate` were not shown or read.
- R3's note "no weight variable: equal weights" is not written (D9).
- `.cg-docs/verification.md` names `status-summary.csv`; the tool writes `<out>-summary.csv`. Not edited.
- The round-3 review finding that C1 checks itself (contract, plan:46) is left as a proposed amendment (D3).
- PPP table: `ppp_default` is TRUE for 2017, not 2021; not checked whether any stage uses it.
