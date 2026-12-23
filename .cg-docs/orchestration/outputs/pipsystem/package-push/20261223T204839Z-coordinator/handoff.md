---
schema: pip-handoff-v2
project: pipsystem
task: package-push
run: 20261223T204839Z-coordinator
status: running
updated: 2026-12-23T21:55:00Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b, sessions of 20:29Z and 21:28Z
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: perf/batch-saves
head: e4fbf76ccfbf06b5ac3be06c6e2c50e5ad50dce2
plan: .cg-docs/plans/2026-12-23-repair-before-push.md, revision 3, steps 1 to 3
next: coordinator, act on the verdict of "stamp push check 6": PUSH, push the task branch; HOLD, see Gaps
---

# stamp repaired; last check before its push

## Summary
S1 to S4 and T1 to T7 of the plan are made, with the findings of five review rounds.
One subject stays open on purpose: stamp chooses the newest version by the clock. A
repair of that (`0cbca28`) treated the symptom and was taken out again (`e4fbf76`).

## Changes
- stamp, on this Mac only, after `748bec3`: `f31789d` S1 to S4; `09f5e93` T1 to T7;
  `5313041` and `1dd2695` findings of reviews 2 and 3; `0cbca28` and its revert
  `e4fbf76` (same files as `1dd2695`).
- Here: plan revision 3; `proofs/` (each reviewer's scripts; `timing.R`,
  `order-compare.R` and `saved-order.R` of this coordinator).

## Checks run
- Full suite on `e4fbf76`: 488 blocks, 4,932 checks, 0 failed, 0 errors.
- `timing.R`, made-up files on kilo_temp, seconds per save in a batch: new file 2.60,
  new version 2.10 on `1dd2695` (same files as `e4fbf76`). Before the repairs 2.1 and
  2.0 (figures of the session of 20:29Z, from its thread).
- `order-compare.R` on `63eb100` and `e4fbf76`: clock normal, equal times, clock back,
  whole seconds. Both choose the same version each time; right only with a normal clock.
- `saved-order.R`, read-only, 13 stores of the test release: 0 times in whole seconds.
  Row order and time order name another newest version for 49 of 4,150 files of `pip`,
  0 elsewhere. `latest_version_id` differs from the newest in 45 files of `dlw`, 1 of
  `dlw_inv`.
- Search of the diff for addresses and credentials: none.

## Gaps
- **Root left open: the order of versions.** `R/version_store.R:445` and
  `R/retention.R:194,403` sort by `created_at` as text. Row order cannot replace it:
  stamp sorted old catalogs in place until `daa687d`, so in `pip` the first 32,503 rows
  are not in the order of the saves. Root repair: a sequence number in the catalog,
  given under its lock, and time order for older rows. It changes the file format that
  the Windows computer shares, so it needs a plan and a check first.
- The catalog's own pointer to the latest version names the first version in those 46
  files, all last saved April 3 to 6. `st_catalog_query()` reads that pointer
  (`R/version_store.R:1760`), `st_latest()` does not. No survey uses it
  (`stale-pointer.R`: none of the 45 is among the 6,848 validated files). The likely
  cause is a fault of stamp repaired in `4e809da`; not proven.
- 4 validated files name a raw version that is not the newest. Expected if a file was
  downloaded again and not validated again; not checked.
- How often a clock steps back between two saves of one file is UNKNOWN.
- Not covered by the repairs: plan, end of revision 3; damage to a file after its save.
- ClickUp sync: no call. Pending, one comment on 1gar0bknz25 (M3).
