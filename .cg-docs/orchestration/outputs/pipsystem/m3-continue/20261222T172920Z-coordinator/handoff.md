---
schema: pip-handoff-v2
project: pipsystem
task: m3-continue
run: 20261222T172920Z-coordinator
status: completed
updated: 2026-12-22T18:22:00Z
owner: Claude coordinator (Opus 5.6, xhigh, T3 Code)
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: fix/plan-reads-once
head: b975f9a52c7a1bea179fd7384183f3dc4f16bce6
plan: .cg-docs/plans/2026-12-22-stamp-planner-reads-once.md rev 1 (steps 1-6 done; its stop condition was reached)
next: Andres chooses how to go on with the planning time. Recommended (coordinator): time the new stamp on the Windows computer of the worldwide run, before any more code.
---

# stamp's planner reads each thing once
## Summary
Done and pushed: within one plan stamp reads each version list once and each data file once; decisions are unchanged. On the share from this Mac the time per unchanged file fell from 5.6 to 4.1 s, so 4,150 files still need about 4.8 hours (estimate from 20 files). That is the plan's stop condition: Andres decides. No stage was switched, nothing merged or installed.
## Changes
- stamp `fix/plan-reads-once`, from df67ba4b5a8ce37990a14acd008fbdbad62e1c97: `daa687d9f2e095a33d7c68721d5657fc46d73614` (change and tests; Astra, high) and `b975f9a52c7a1bea179fd7384183f3dc4f16bce6` (one more test, coordinator). Pushed once; origin shows b975f9a. stamp's checkout is now on this branch (was feat/hash-r-version-free, unchanged at f642614).
- How: one shared context per alias lasts for one plan (`R/rebuild.R`, `R/execution_state.R`). `st_rebuild()` still decides each file again from a fresh read.
- pipsystem: result in the plan, 4 rows in experiments/m3/steps.md, this folder.
## Checks run
- Start state: pipsystem 747bf99, release library pipdata 0be39cf and stamp df67ba4 -> match.
- `run-suite.R` -> df67ba4: 414 blocks, 4,338 checks, 0 failed. b975f9a: 424 blocks, 4,540 checks, 0 failed. One test (`test-m2-rebuild.R`, "V8 actual A2 build") loads the *installed* stamp, so the final runs used a scratch library with the same stamp.
- New tests on df67ba4 -> the 3 count tests fail, the behaviour tests pass.
- `price-adjustment-trial.R`, `failure-release.R`, `stamp-planner-limits.R` with the new stamp in a scratch library -> same decisions as with df67ba4 (only the seconds differ).
- Fresh Opus review (high) of daa687d -> no error in the code; 240 random stores, old = new. Two test gaps: both closed in b975f9a and proven on weakened copies.
- `planner-timing.R` (corrected: the first save sets the time limit; deletion repeats until the folder is gone) -> share, same 20 files: 5,648 ms before, 4,134 after; `parallel.sh`: 1,420 ms with 4 processes, 739 with 10. This Mac, 160 files: 13 and 11 ms. Raw output: `share-old.txt`, `share-new.txt`, `share-parallel.txt`, `mac.txt`.
- Disk calls per unchanged file: 56 before, 34 after. `ping` to the share: 76 ms on average over the VPN.
- `git merge-tree` with feat/hash-r-version-free (f642614) -> 2 conflicts, both "keep both lines": NEWS.md, and `R/execution_state.R` (keep `.st_read_sidecar(...)` and the `hash_method` line after it). Resolved in a throwaway copy: 431 blocks, 4,589 checks, 0 failed.
- `two-addresses.R` -> the same store reached through another address: blocked, invalid_state. See Gaps.
- Syndesmos refreshed after the commit. Test folder on the share deleted (`share-delete.txt`).
- **ClickUp sync: 2026-12-22T18:19Z, verified.** Comment 1700670000061735 on 1gar0bknz55, key `[host-op:pipsystem-m3-20261222-55-reads-once]`; 4 calls this session; status not changed; pending: the address finding below, for the next comment on task 11.
## Gaps
- **Open, blocks switching a stage:** stamp's execution records hold the full address of the store (`R/execution_state.R:51`, compared at `:594` at b975f9a), so records saved from Windows are refused from the Mac and the reverse. A text search of plans and notes found no earlier record of this. Needs its own plan.
- `st_rebuild()` looks at every planned file again, also the current ones, and pipdata passes it the whole plan (`pipdata/R/dependency_execution.R:145-149`, 0be39cf). A full cycle therefore costs about twice the planning time.
- Putting 4,150 files in order takes 71 s by itself and grows fast with the number of files (`.st_rebuild_graph()`, 500 files: 0.5 s).
- If a parent file is damaged while a plan is running, the plan can still say "skip" for its child; `st_rebuild()` then blocks it, as before.
- Share figures rest on 20 small files; a full-size plan also reads the bytes of the saved and the current file. Not timed on Windows.
- Saving on the share is unchanged: 34.5 s per small file.
- experiments/m3/steps.md, AGENTS.md and other files hold uncommitted edits from December 18-22 sessions; not swept into a commit.
