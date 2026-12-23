---
schema: pip-handoff-v2
project: pipsystem
task: m3-continue
run: 20261223T025500Z-coordinator
status: partial
updated: 2026-12-23T02:58:00Z
owner: Claude coordinator (Opus 5.6, T3 Code, timer thread)
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: fix/portable-records
head: 63eb100d07edeb9754903b756d3f43f6e50f93fd (pushed, not merged, not installed)
plan: .cg-docs/plans/2026-12-22-stamp-records-any-address.md rev 1 (approved by Andres for steps 1-6; the one push is used)
next: Step 6 waits. Andres's goal of 2026-12-23T02:38Z (a working version from download to estimates first) is coordinated in thread 3ba72946-0cd9-40f8-aa38-8b669f715861.
---

# stamp accepts its own records from any address: step 5 done
## Summary
The fresh review found three ways a file could keep old numbers; all are fixed, tested and pushed. Step 6 (Windows and Mac on the share) has not run. Nothing is running.
## Changes
- stamp, three commits on `9f2e04b8e84615b11044e7d2c25e6554e5640320`:
  - `f78e1e0`: the open point of handoff `20261223T013443Z-coordinator`. `st_rebuild()` paired the plan's request ID with an old record. Real only when a builder puts the old file back; a file made again is always a new version. It now reports the ID the record holds.
  - `bd45f71`: records ignore capitals but a plan did not, so a child naming its parent in other capitals was skipped while the parent was rebuilt. The plan now follows the same rule. A check of one file is again kept under its exact address (this replaces decision D12 of the brief).
  - `63eb100`: a plan that reaches one store at two addresses is refused.
- pipsystem: this folder, the plan's Result, NEXT.md; rows in experiments/m3/steps.md (uncommitted, the file holds edits of other sessions).
## Checks run (exit 0 unless said)
- Every new test failed before its fix and passes after (`test-portable-records.R`: 20 blocks, 135 checks).
- `suite-parallel.sh` on the code of `63eb100` -> 444 blocks, 4,675 checks, 0 failed, 0 errors, 0 warnings, 0 skipped.
- `old-store.R` -> 7 of 7 answers the same as df67ba4; store unchanged on disk. `failure-release.R`, `stamp-planner-limits.R`, `price-adjustment-trial.R` (installed pipdata 0be39cf216b97c78e4883725d343744f8e749298 and its source) -> same results as df67ba4, except SHA lines, seconds and the emoji.
- Fresh Opus review at high, two rounds. Round 1: 2 findings. Round 2: both fixed, 1 new finding. The coordinator fixed the third with the reviewer's own tried fix, plus one change (an unreadable catalog still blocks only its own files), and reran the reviewer's script: refused in all four cases. No third round.
- Reviewer: 32 kinds of damage give the same answer as on `b975f9a`; deletion still protects every needed version; 210 random graphs in one spelling keep the same decisions.
- Diff scanned for private addresses and credentials -> none. `git ls-remote origin` -> `63eb100d07edeb9754903b756d3f43f6e50f93fd`.
- NOT RUN: step 6.
- **ClickUp sync: none this session, 0 calls.** Pending: one comment on 1gar0bknz55 when step 6 ends.
## Gaps
- Step 6: package ready at `/Users/acastanedaa/temp/pip-runs/m3-portable-records/stamp-63eb100.tar.gz`; put the full SHA in `STAMP_SHA` of `20261223T013443Z-coordinator/records-test.R` (not committed: it holds the server's address), then follow that handoff's Gaps.
- Planning speed could not be compared well: the Mac was busy. Best of 4, 60 files: 1.14 s on `b975f9a`, 1.12 s on `bd45f71`; other runs up to 2.0 s.
- A builder now receives parents sorted without capitals (`a.rds` before `B.rds`). One that reads them by position would notice; `grep "parents\[\[[0-9i]" pipdata/R` finds none. Other packages not checked.
- Known, not changed: if a store loses its ID and any file is then recorded, a second ID is made and the older records are refused. It blocks work, never gives a wrong number.
- Later: the reviewer weakened the code on purpose and some checks have no test that notices (`IO_core.R:1379`, `:1383`, `:1484`; the old-record form in `.st_execution_records()`; a parent of a plain save recorded under another store's address).
