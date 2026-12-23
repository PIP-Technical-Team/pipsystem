---
schema: pip-handoff-v2
project: pipsystem
task: m3-continue
run: 20261223T013443Z-coordinator
status: partial
updated: 2026-12-23T01:56:00Z
owner: Claude coordinator (Opus 5.6, T3 Code)
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: fix/portable-records
head: 9f2e04b8e84615b11044e7d2c25e6554e5640320 (local commit, not pushed)
plan: .cg-docs/plans/2026-12-22-stamp-records-any-address.md rev 1 (approved by Andres for steps 1-6, one push included)
next: A new coordinator session settles the open point below, then does step 5 (fresh Opus review at high, one push) and step 6.
---

# stamp accepts its own records from any address: steps 1 to 4 done
## Summary
The change is written, tested and committed on this Mac only. Same decisions as before on every old case; new records work from another address, in other capitals and from another R version. Stopped here because the conversation was compacted (AGENTS.md, "Short sessions"). Nothing is running.
## Changes
- stamp `9f2e04b` on `b975f9a52c7a1bea179fd7384183f3dc4f16bce6`: R/execution_state.R, R/IO_core.R, R/retention.R, NEWS.md, man/st_execution_info.Rd, test-m2-state.R (new root argument only), new test-portable-records.R. Written by Astra (high). The coordinator undid one part outside the brief: Astra had changed `.st_write_atomic()`, used by every save, so that saves no longer move R's random seed; now only the write of the store ID leaves the seed alone. Untracked AGENTS.md and CLAUDE.md there are older; not ours to commit.
- pipsystem: the approved sentence in SYSTEM_DESIGN.md, section 6; the plan's status and Result; rows in experiments/m3/steps.md (left uncommitted, the file holds edits of other sessions); this folder. `records-test.R` is NOT committed: it holds the server's address.
- Scratch, outside Git: `/Users/acastanedaa/temp/pip-runs/m3-portable-records/` ($W below). Needed until step 5 ends.
## Checks run (exit 0 unless said)
- Start state: pipsystem 0e0a3c8acb74a7d8fe217445b39f30e011d440b1; stamp origin/fix/plan-reads-once b975f9a; release library pipdata 0be39cf216b97c78e4883725d343744f8e749298, stamp df67ba4b5a8ce37990a14acd008fbdbad62e1c97 -> match.
- Step 2, new tests on b975f9a -> 35 of 110 checks fail, no test errors, as intended (Astra's run, `$W/tests-on-b975f9a.txt`; not repeated on the final file by the coordinator).
- Step 3, `suite-parallel.sh` -> 440 blocks, 4,650 checks, 0 failed, 0 errors, 0 warnings, 0 skipped (`$W/suite-new.txt`). Before: 424 and 4,540. The code tested equals the commit (`diff -rq` on R, man, tests, NAMESPACE).
- Step 4, `old-store.R read` and `compare` on a store saved by df67ba4 -> 7 of 7 answers the same, protection from deletion and a real deletion included; reading left the store unchanged on disk.
- Step 4, `failure-release.R`, `stamp-planner-limits.R`, `price-adjustment-trial.R` (installed pipdata and its source) -> same as with df67ba4, except the SHA line, seconds and the emoji (`$W/*-before.txt`, `*-after.txt`).
- `$W/golden.R` -> real R 4.5.3 and R 4.6.2 give the same check code, `fb472ee2a2e16b20`, the one in the new test.
- Syndesmos `refresh --workspace pip` after the commit -> 2 files updated; `callers .st_fold_path` answers.
- NOT RUN: step 5 (review, push), step 6 (`records-test.R` was only parsed, never run).
- **ClickUp sync: none this session, 0 calls.** Pending: one comment on 1gar0bknz55 when step 6 ends.
## Gaps
- **Open point, settle before the review:** when request and output are the same as in an old record, `.st_execution_success()` returns that old record. `st_rebuild()` then reports a new `request_id` while the record holds the old one; pipdata compares the two (`pipdata/R/dependency_execution.R:181`) and would call it inconsistent. Read in the code, not run. Old records only; none found in PIP.
- Step 5: brief ready at `$W/review-brief.md`, scratch folder `$W/review/`, clean b975f9a at `$W/old/`.
- Step 6: `make-package.sh 9f2e04b $W`, or the later SHA; put the full SHA in `STAMP_SHA` of `records-test.R`; script and package go to `m3-records` in kilo_temp (address in `.pip-storage-map.md`); run `records_test()` on this Mac, then Andres on Windows, then this Mac again; delete that folder.
- Accepted in the plan: a full copy of a store counts as the same store. Not covered: `st_is_stale()` without a request and lineage still use the full address; a chain that starts with an old record is refused at another address.
- `20261222T211450Z-coordinator/planner-windows.R`, committed by an earlier run, also holds the server's address. That commit is not on origin yet; 9 older files that hold it already are (`git grep -l wbgms origin/plan/m3-widen-to-all-surveys`). Not changed; Andres decides before the next push of this branch.
- Files with uncommitted edits of December 18-22 sessions are not swept into a commit.
