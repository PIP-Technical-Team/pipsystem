---
schema: pip-handoff-v2
project: pipsystem
task: m3-methods-harvest
run: 20261217T183550Z-code
status: completed
updated: 2026-12-17T18:36:00Z
owner: Claude Code (planner and reviewer; an executor session did the harvest from a raca-handoff brief; merge and worktree removal approved by Andres 2026-12-17)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: e3e4c81 (merge commit; full SHA in Changes)
plan: NONE
next: Andres marks keep or drop in notes/old-pipeline-methods.md; then each kept rule is checked once against old outputs, and the floor by PPP round follows
---

# Old pipeline methods harvest: 245 rules in notes/old-pipeline-methods.md

## Summary

`notes/old-pipeline-methods.md` lists every rule in `pip_ingestion_pipeline`'s own code (`master`, `38d066e42b5b913b520c7d533d10ff63006030b6`, clean) that changes numbers: 88 filters, 8 floors, 129 adjustments, 18 defaults, 2 exceptions. Each row has file:line, proposed owner and an empty mark; the 2 exceptions start at drop. 57 of 70 R files run (`_targets.R:65-68` sources every top-level `R/*.R`). Package internals are out of scope; 46 calls are listed under "Calls to check later". The old pipeline was read only, never run.

Findings for M3:
- Floor by PPP round (R032-R035): 0.28 (2021 PPP), 0.25 (2017), 0.22 (2011), 0 otherwise, at `R/process_svy_data_to_cache.R:173-180`, repeated in `R/from_gd_2_synth.R:264-271`, `R/cmd_estimate_dist.R:146-149`, `R/lineup_estimate.R:142-145`. Evidence for the next M3 item; a method constant, allowed by `SYSTEM_DESIGN.md:131`.
- Exceptions: R157 ARG and CHN use urban/rural instead of national population in coverage (`_targets.R:304`); R226 ARG weights rescaled in lineups (`R/lineup_estimate.R:39`).
- R003: the old run used the DEV auxiliary series even under the production label (`_targets.R:39`).

## Changes

- `notes/old-pipeline-methods.md` (new): executor commits `49095355971410ca335ef4869aa96885168be729`, `65b98ea9e5e462954adb7406d1428dc4d688370d` on `handoff/methods-harvest` (from `d925057`), merged with `e3e4c81396b89f83a3cbc6fa1efd838e998487ba` into `plan/m3-widen-to-all-surveys`. Branch and worktree `/Users/acastanedaa/temp/methods-harvest/pipsystem` removed after the merge (Andres's word).
- `experiments/m3/steps.md`: one row. Not pushed.

## Checks run

- `git -C pip_ingestion_pipeline rev-parse HEAD; status --short` → `38d066e…`, 0 lines.
- `.handoff/done/2026-12-17-methods-harvest/check-lines` (each row's code text found on its cited line at `38d066e`) → exit 0, "245 rows checked, 0 mismatches".
- `git diff --stat d925057..handoff/methods-harvest` → 1 file, `notes/old-pipeline-methods.md`, 313 lines.
- Manual comparison of 9 rows (R022, R032, R059, R083, R101, R139, R167, R199, R222) with the source lines → all match.
- Search of the note for share paths, user names, addresses → 0 hits.

## Gaps

- No effect on numbers measured; kept rules still need one check against old outputs (aggregates only).
- Floor rows cite the `if` line; the value is on the next line (checked by hand, not by the script).
- "Calls to check later" includes general tools (data.table, collapse, tidyr); the later pass should start with wbpip, pipload, pipfun.
- `R/from_gd_2_synth.R:317-322`: which fields overwrite synthetic survey fields is UNKNOWN (note, Gaps).
- 243 marks open. Uncommitted edits by another worker left untouched: `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md`, `tools/release-run/install-main.R`.
