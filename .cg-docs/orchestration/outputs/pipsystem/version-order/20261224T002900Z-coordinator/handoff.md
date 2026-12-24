---
schema: pip-handoff-v2
project: pipsystem
task: version-order
run: 20261224T002900Z-coordinator
status: completed
updated: 2026-12-24T00:46:48Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
plan: .cg-docs/plans/2026-12-24-stamp-version-order.md, revision 3
next: a later session makes the change in stamp on a new branch fix/version-order from 71a137b (plan, steps 1 to 5)
---

# Plan for the order of versions in stamp

## Summary
The plan is written and checked twice by fresh Astra helpers. No package was changed.
stamp will number the saves of each file; numbers count from the last version without one, and
what stands before keeps the order by time.

## Read at
stamp 71a137bc36d8a23080d334462b36ca66a916a7e7 (untracked AGENTS.md, CLAUDE.md only);
pipdata db06e93dbdd015c859f2e3cf4da17b800449346c; pipload
83a187acb402477faa97f574aef5907bf6262f67. Release library: stamp
748bec3fb19c7352479061b2d395cb6c1ca41364.

## Checks run (this coordinator)
- `row-order-2.R`, read-only counts: 1,668 pairs of neighbouring versions in 10 stores
  without a rebuild and 4,894 later pairs in `pip` and `pip_master`: 0 back in time. Its
  first form, `row-order.R`, was circular for those two stores (first checker): do not use it.
- `simulate.R`: 6,000 random histories; newest version never worse than by time (better in
  1,375), whole order right in every history with new stamps only.
- `turns.sh`: 8 cases with real saves by the prototype, `748bec3` and `71a137b`: right, or
  today's answer where an older stamp wrote.
- `real-stores.R`: the same order as today in the 12 stores with versions.
- `suite.R` on the prototype, in 6 parts: 497 blocks, 4,985 checks, 4 failed, all in
  "pruning honors timestamp ties and minimum preservation" (plan, step 2).

## Checks by helpers (Astra, high, read-only)
- Revision 1: AGREE WITH CHANGES. It showed that guessing the order of an older stamp's rows
  from their place can be worse than today. The guess was taken out.
- Revision 2: AGREE WITH CHANGES. Narrower claims, one test case more, limits of mixed
  stamps and of the lock; all taken. Its two changes on the rebuild script became a separate
  task. Revision 3 was not checked again: it only takes these changes and removes a step.

## Decisions of this coordinator
- `st_catalog_query()` stays as it is (revision 1 changed it): it could lose a right answer.
- An older stamp's write sends a file back to today's order, not to a guess.

## Gaps
- **pipdata's `data-raw/rebuild_stamp_catalog.R` is not safe with the present stamp**
  (second checker; made-up files): it asks for a file's identifier without naming the
  store (`:120`); naming it alone stops with "Unknown file format detected", because
  stamp then reads the damaged catalog; and the new catalog has no store ID, so execution
  records become invalid. Do not run it until it is repaired (NEXT.md).
- That this script wrote the old rows of `pip` and `pip_master` is probable, not proven.
- Why 1,378 of the 28,355 pairs before the backup's date are in time order is UNKNOWN (the
  time zone in the name of the backup is assumed to be New York).
- How far the clocks of the two computers can differ is UNKNOWN. The stamp on the Windows
  computer is UNKNOWN. The May stamp `5c80ccf` stops on a store written by `748bec3`.
- The proof scripts take a folder with copies of the code: `git archive <sha>` per version,
  and `v2` = `71a137b` with `proofs/prototype.patch`.
- `experiments/m3/steps.md` has this session's rows but is not committed (question 3).
- ClickUp sync: none this session, 0 calls. Pending on 1gar0bknz25: one line each on the
  runner's repair and on this plan; 1gar0bknz55 when task 11 ends. Last verified sync
  2026-12-23T22:54:41Z.
