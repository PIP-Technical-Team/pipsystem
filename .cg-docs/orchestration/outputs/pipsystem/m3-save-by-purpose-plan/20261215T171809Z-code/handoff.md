---
schema: pip-handoff-v2
project: pipsystem
task: m3-save-by-purpose-plan
run: 20261215T171809Z-code
status: completed
updated: 2026-12-15T18:50:00Z
owner: Claude Code (plan writing, no code)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: d695f749b2c861ee05c317a9782e745011ad321e
plan: .cg-docs/plans/2026-12-15-m3-save-by-purpose.md (approved 2026-12-15)
next: a new session executes steps 0 to 6 of the plan with the prompt given to Andres on 2026-12-15; push needs Andres's word.
---

# M3 plan: format and save every survey module by purpose

## Summary

One-page plan written for Andres's goal and his six decisions of 2026-12-15. One independent review (Opus, read only; correctness and simplicity) said "ready with fixes"; the fixes are in. Two would have blocked step 1: a clean-only rerun crashes in planning when no price table is loaded (pipdata `R/dependency_execution.R:766-772` → `R/dependency_inputs.R:453`), and the planner refuses `gdm` (`R/dependency_inputs.R:18-28`). No code, no runs.

Approved by Andres in chat, 2026-12-15, word for word: "Plan approved. Q1: A. Q2: A." Q1 A: stores `pip_pc` at `pip_repository/pc_data/surveys` and `pip_tm` at `pip_repository/tm_data/surveys`. Q2 A: synthetic weight 1 within each area; area population at deflation. Plan status set to `approved`, answers written in its Open questions table.

## Changes

- New: `.cg-docs/plans/2026-12-15-m3-save-by-purpose.md` (98 lines; no cg schema marker, since cg runs only when Andres types `/cg`).
- `.cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md`: `status: superseded`, one line naming the replacement. Text otherwise unchanged.
- This handoff. `GLOSSARY.md` (local, excluded from Git): 5 terms.
- Committed locally on Andres's word (2026-12-15): `4c063daf21788e6db758d42b3d85e1e87367a946` (plan, old plan status, this handoff); this line was added in a second small commit. Not pushed. ` M .cg-docs/plans/2026-12-02-m2-colombia-test-release.md` is not mine and was left as is.

## Checks run

1. `git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git status --porcelain` → exit 0: `plan/m3-widen-to-all-surveys`, `d695f749b2c861ee05c317a9782e745011ad321e`, only the M2 plan modified. Matches the request.
2. `cg.py status` → exit 0; phase ready; active work report still `2026-12-14-m3-step-1-…` (see Gaps).
3. `pkgmap.R check` → exit 0, OK for all 12 sources. `fun`/`callers` queries on `pd_execute_clean`, `pd_aux_attr`, `pd_save_receipt`, `pd_run_pipeline`, `sd_create_synth_vector`, `pd_wbpip_clean` → exit 0.
4. Package copies read (all clean): pipdata running copy `/Users/acastanedaa/temp/pip-release-20261207/pipdata` `feat/process-what-we-have` `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f`; pipdata main checkout `fix/m2-cpi-admission-checkpoint` `be161e51230ad4e5baee453da46c2a17273a3cba` (only for `git show` of Rossana's branch `24067c224c9280195d7fd3177dbb2fc2b7c91ee4`); wbpip `PROD` `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` (`git diff --stat fd2c687 ae0d393 -- R/sd_create_synth_vector.R` empty); pipfun `PROD` `a5b8ca60d180921a373080f6a1da0299ebc2629f`; pipaux `456cdd4bbb038f5df342754db1118b0d6c6ff3ee` plus `git show aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4:R/aux_gdm.R` (lines 230-231 same); pipfaker `main` `5070978187e569bf8815e6514657d9ac57145942`; pipload `83a187acb402477faa97f574aef5907bf6262f67` (grep only).
5. Review sub-agent → 14 findings. Checked in code by me before applying: 1 (empty measure loop, `R/dependency_execution.R:766-772`), 2 (`R/dependency_inputs.R:18-28`), 4 (`:717`), 5 (`R/dependency_contract.R:298-309`), 6 (`R/code_fingerprint.R:1-17,35-37`), 7 (`R/pd_deflation.R:653-663,704-707`), 9 (pipaux `R/aux_gdm.R:230-231`), 10 (`R/pd_aux_attr.R:30-32`). The reviewer's "R/zzz.R:3" is wrong: the TM path is line 4. Its R check of `setNames(NULL, character())` was not rerun here.
6. `cg.py validate` on the plan → exit 0, problems 0, warnings 0 (with `schema: 2` it failed cg's check-format rules).
7. ClickUp: `get_task 1gar0bknz5a` (list `901102966270`, parent `1gar0bknz25` → root `1gar0bknz10`); comment `1700670000048890` posted with marker `[host-op:m3-save-by-purpose-plan-20261215]`, read back. Status left at "to do".

### Evidence for Open items (proposals, not applied)

- `SYSTEM_DESIGN.md:331` (wbpip "Open: likely retired") and section 10: no item says which package builds synthetic data for GROUP files. The plan uses wbpip `sd_create_synth_vector()` from pipdata behind one function (pipfaker does the same, `R/fk_cache_group_gen.R:48`). Proposal: name the owner in section 10 when wbpip's status is decided.
- `SYSTEM_DESIGN.md` section 14 Gaps says the clean path has no post-format validation gate (old SHA `84442e9…`). At `5b410d2`, `pd_validate_clean_output()` runs before saving (`R/pd_process_data.R:249`). Proposal: update that gap line.

## Gaps

- Not pushed (needs Andres's word).
- Whether `gdm` is in the `20261207_TEST` auxiliary catalog and covers the CHN GROUP surveys and areas: UNKNOWN (step 0).
- `gdm` monthly is inferred from the commented line (pipaux `R/aux_gdm.R:231`), not from data.
- The 0.1% tolerance for the synthetic mean is a proposal; wbpip's own test checks only size and weight (`tests/testthat/test-sd_create_synth_vector.R:12-13`).
- How deflation treats synthetic area files (Q2) is left to the deflation talk.
- Count of ALL files already in `pip_data/surveys`: UNKNOWN (not read).
- `cg.py status` still lists the 2026-12-14 work report as active, and `compound-gpid.md` Current Focus still describes M2; both out of date, not edited.
