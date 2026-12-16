---
type: plan
title: "M3: format and save every survey module by purpose"
date: 2026-12-15
status: completed  # 2026-12-16 process-reset: all steps done (handoff m3-save-by-purpose-work/20261215T192218Z-code); the GROUP mean gap continues as its own task
supersedes: .cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md
---

# M3: format and save every survey module by purpose

Approved by Andres in chat, 2026-12-15, word for word: "Plan approved. Q1: A. Q2: A." It replaces the means plan of 2026-12-14; the means work and Barbados (BRB) wait. Rules (AGENTS.md, "Minimal first"): smallest version that works end to end; a safeguard only against an almost irreversible failure; one check per change; tools already installed. Code facts: pipdata `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f` unless another package is named. Background: the [step 1 handoff](../orchestration/outputs/pipsystem/m3-step1-work/20261214T213940Z-code/handoff.md) ("pipdata review") and the [complexity review](../orchestration/outputs/pipsystem/process-complexity-assessment/20261214T230144Z-opus/handoff.md) (facts 4a-4d).

## Contract

### Goal

For COL, JPN, BGD and CHN, pipdata formats every validated survey file and saves it by purpose, with no CPI, PPP or PCE value. GPWG, HIST, BIN and GROUP (turned into synthetic data) go to one folder for the poverty calculator (PC); ALL goes to one folder for Table Maker (TM). Each file in scope ends with a saved version in the right folder or a recorded reason, and the log says which.

### Out of scope

Means and other estimates; deflation and `welfare_YYYY`; Rossana's TM branch (after the deflation talk); BRB; choosing between modules (HIST or BIN); the stage 8 release folder and trimming PC files to the columns they need; moving or deleting files already in `pip_data/surveys`; other countries; the Windows server.

### Requirements

| ID | Requirement |
|---|---|
| R1 | Formatting needs PFW, and the `gdm` mean for GROUP files, and nothing else. A clean-only run asks the planner for `pfw` and `gdm` only (`R/dependency_execution.R:324`; today all six, `R/pd_run_pipeline.R:1,617`) and stops after the clean stage. With no price table loaded, the clean step's lookup (`R/pd_process_data.R:250`) keeps only the file's own attributes (`R/pd_aux_attr.R:30-32`), so the clean step does not change. Two planner fixes: (a) on a rerun, planning computes price inputs for every survey already cleaned and crashes with no price table (`R/dependency_execution.R:766-772` → `R/dependency_inputs.R:453`, "attempt to set an attribute on NULL"); clean-only skips that loop. (b) The planner accepts six tables only (`R/dependency_inputs.R:18-28`) and the clean input is PFW only (`R/dependency_execution.R:714`); `gdm` becomes a clean input of GROUP surveys, so a `gdm` change reruns them. |
| R2 | One helper maps a module to its store by the label's rule (`R/inv_dlw_load.R:168`: ALL is "TB", other modules "PC"): `pip_tm` or `pip_pc` (Q1). Every line that names the store `"pip"` uses it: `R/pd_process_data.R:257`, `R/dependency_execution.R:327,717,719`, `R/dependency_contract.R:298`, `R/pipeline_context.R:111`, `R/build_pip_inventory.R:154` (reads both), `R/pd_metadata_refresh.R:68`, `R/pd_deflation.R:445,522,550`, `R/pd_release_record.R:98`. pipdata registers both stores, as it does `pip_deflated` (`R/pipeline_context.R:150-168`). Tests that name `"pip"` (about 21 files) are updated, not loosened. New roots change the planner's scope ID (`R/dependency_contract.R:298-309`): a fresh record, every survey planned anew, and the first run may need `--bootstrap` (`run-release.R:10-12`). |
| R3 | After today's cleaning of its points (`R/pd_wbpip_clean.R:60-75`), each GROUP file becomes synthetic data, one set per area, through one new pipdata function that calls wbpip's internal `sd_create_synth_vector()` (wbpip `R/sd_create_synth_vector.R:26`, `fd2c687ed527ebe33d0a7addf9859f72f71ff39f`; pipfaker calls it the same way, `R/fk_cache_group_gen.R:48`, `5070978187e569bf8815e6514657d9ac57145942`). Inputs: the `gdm` mean, which is monthly (the daily conversion is commented out, pipaux `R/aux_gdm.R:230-231` at `aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4`), times 12/365; 100,000 rows; weight 1 (Q2). The function puts back the area and the file's attributes (wbpip returns welfare and weight only). Only the mean comes from `gdm`; `gd_type`, welfare type and reporting level stay from PFW. The new functions and `sd_create_synth_vector` join the clean fingerprint lists (`R/code_fingerprint.R:1-17,35-37`). Saved under its GROUP ID in `pip_pc`. |
| R4 | Every file passes the existing check before saving (`pd_validate_clean_output()`, `R/pd_dlw_clean.R:667-769`). A synthetic file also needs welfare above zero and a weighted mean within 0.1% of the daily `gdm` mean. Each new failure (no `gdm` row, a wbpip fit error, a failed check) is raised as `pipdata_clean_validation_error`, which the clean step records before going on (`R/pipeline_stage_cores.R:132-136`); other errors stop the stage (`R/pd_process_data.R:293`). |
| R5 | Each save writes one log line (pipfun `log_add`): ID, module, store, version. `survey-status.R` lists each survey and module in scope as saved (store, version) or with a reason, counting cleaned files, not price-adjusted ones (`:339-350`), and every module (`pick_modules()`, `:57-67`, keeps only GPWG, or HIST and BIN). It exits with an error when a line has neither. |

### Checks

| ID | Check | Covers |
|---|---|---|
| C1 | pipdata test on made-up data: a survey with no CPI, PPP or PCE row is cleaned and saved by a clean-only run, on a first run and on a rerun after it was cleaned. | R1 |
| C2 | pipdata test: the GPWG and ALL files of one survey land in `pip_pc` and `pip_tm`; the metadata, deflation and inventory readers find both. | R2 |
| C3 | pipdata test on wbpip's example points, national and urban/rural: synthetic files pass R4; one that fails R4 gets a reason and the run goes on; a new `gdm` mean replans that GROUP survey only. | R1(b), R3, R4 |
| C4 | Full pipdata suite: no test that passed at `5b410d2` fails. Starting point: the 10 known failures on this Mac, 9 in `test-m2-engine-authority.R` (needs `PDM2_RUN`) and 1 at `test-dependency-manifest.R:39` (lease check) (step 1 handoff, "Checks run" 4). | all |
| C5 | Real run, clean-only, four countries: `survey-status.R` exits 0; each survey and module in scope has a file in the right store or a reason; one log line per save. Result recorded in `experiments/m3/save-by-purpose.qmd`. | R1-R5 |

### Boundaries

- pipdata: new branch `feat/m3-save-by-purpose` from `5b410d2`, in a new worktree under `/Users/acastanedaa/temp/`, installed in the release library from a local commit (step 1 decision D11). pipsystem: `run-release.R` (`--clean-only`), `survey-status.R`, the experiments document.
- Andres approves each commit, push and merge; each real run that writes the shared stores (the standing "rerun after a plain fix" approval applies); any change to a Decided item. None of the four countries is Confidential (old plan, Q2). Files already in `pip_data/surveys` stay as they are.

## Design items this touches (SYSTEM_DESIGN.md)

| Item | Kind | Effect |
|---|---|---|
| Two products, two modules (:133); stage 9, ALL saved separately for TM (:198) | Decided | Carried out by the two folders. Wording unchanged. |
| GROUP builds a synthetic distribution (:65) | Decided | Carried out at formatting (R3). |
| PFW is the source of truth (:127) | Decided | Kept: `gdm` gives the mean only. |
| Module-bearing artifact identity (:151) | Decided | Kept: IDs keep the module; only the folder changes. |
| Stage 3, formatting in local currency per day (:178) | Decided | Kept; prices no longer needed. |
| stamp tracks artifacts; rebuild policy; calculation fingerprints (:204, :208, :221) | Decided | `gdm` becomes a GROUP clean input; new functions join the fingerprints (R1, R3). |
| Checks before saving; one failure never stops the run; failed data not saved (:227, :229, :231) | Decided | R4. Today a missing price stops the clean loop (fact 4a); R1 fixes it for formatting. |
| End-of-run feedback; the log records, never decides; logging in pipfun (:233, :235, :237) | Decided | R5 uses pipfun's log; the status table only reports. |
| pipdata formats, pipster calculates (:326-327); wbpip "likely retired" (:331) | Decided; Open | No item says which package builds synthetic data. R3 puts it in pipdata, behind one function. |
| pipdata's planner decides work, against stamp (gap, :416) | Gap | The new stores join that planner; the conflict stays. |
| Not touched: Open :91, :135, :137 (no PFW row, module selection, HIST or BIN); Decided :180, :196, :219, :349 (deflation, stage 8, PPP columns, pipapi) | Both | None. |

## Data register

| Data | Level | Use |
|---|---|---|
| PFW and auxiliary tables, `gdm` included | Public | Read by code |
| `pip_repository` (survey files, stores) | Official Use Only | Read and written by code; no survey rows in Git, handoffs or tests |
| `kilo_temp` task folder | Official Use Only | Logs and scratch files |

## Slices

| Step | What | Check |
|---|---|---|
| 0 | Read only: `gdm` is in the release's auxiliary catalog and covers the CHN GROUP surveys and areas. If not, step 3 stops and Andres decides. | Result in the handoff |
| 1 | R1: clean-only option and the two planner fixes; `--clean-only` in `run-release.R`. | C1, C4 |
| 2 | R2: two stores and the helper. | C2, C4 |
| 3 | R3, R4: synthetic GROUP data. | C3, C4 |
| 4 | R5: log line and `survey-status.R`. | `tests/release-run/test-survey-status.R` |
| 5 | Commit (approval), install, clean-only run of the four countries (approval). | C5 |
| 6 | Handoff, one ClickUp comment; push and merge on Andres's word. | None |

## Open questions

| ID | Question | Option | Pros | Cons | Andres |
|---|---|---|---|---|---|
| Q1 | Where do the two folders go? | **A (recommended):** `pip_pc` at `pip_repository/pc_data/surveys`, `pip_tm` at `pip_repository/tm_data/surveys`, next to the TM branch's `tm_data/arrow` (branch `R/zzz.R:4`) | Each folder holds one purpose from its first file; old files are no longer read | About 21 test files change; COL files are cleaned again | "Q1: A." |
| | | B: keep `pip_data/surveys` for PC, add `pip_tm` for ALL | Fewer test changes | The PC folder and the inventory keep the ALL files cleaned before; removing them means deleting shared files | |
| Q2 | Weights of synthetic data | **A (recommended):** weight 1 within each area now; area population applied at deflation | Formatting needs no population table | Group deflation never reweights (`R/pd_deflation.R:704-707`), only the micro path does (`:653-663`): synthetic files must take the micro path, to settle in the deflation talk | "Q2: A." |
| | | B: weights from area population now | Ready for any later step | Population table needed at formatting | |

## Later

- The old route `process_data()` still saves to `"pip"` (`R/pd_process_data.R:373-374`).
- Trim PC files to the columns they need (stage 8); remove old files in `pip_data/surveys` (approval).
- Deflation: read both stores; deflate synthetic area files on the micro path (Q2); then bring in the TM branch.
- The 50 empty-input checksums from the datalibweb catalog.
