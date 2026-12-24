---
schema: pip-handoff-v2
project: pipsystem
task: version-order
run: 20261224T052900Z-coordinator
status: completed
updated: 2026-12-24T06:01:00Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: fix/version-order
head: 615d88beed0025c971586cf08fec8d867c788627 (pushed, not merged, not installed)
plan: .cg-docs/plans/2026-12-24-stamp-version-order.md, revision 4
next: Andres runs the records test on Windows (NEXT.md, question 12); merge and install wait for Andres (question 7)
---

# stamp numbers its saves; the records test, the half on this Mac

## Summary
stamp numbers the saves of each file, so the newest version is the last one saved, also when a
clock steps back. M3 task 11, step 6: the half on this Mac passed; Andres runs the Windows half.

## Changes
- stamp, four commits on `71a137bc36d8a23080d334462b36ca66a916a7e7`: `c9235b6` (the numbers, one rule
  for reading and pruning; written by Astra), then by the coordinator after the reviews: `c06663a`
  and `98e5046` (a row without a time never counts as the newest) and `615d88b` (pruning works only
  on the versions `st_versions()` lists). Branch `fix/version-order` pushed.
- pipsystem: the plan (revision 4: three more limits, Result), this folder, NEXT.md; rows in
  `experiments/m3/steps.md` (not committed, question 3).
- Share: `m3-records` in kilo_temp, made-up files only: the test script, the package of stamp
  `71a137b` (it holds `63eb100`) and the Mac's result. Delete it after the Windows run.

## Checks run (this coordinator, on 615d88b unless said)
- Records test on this Mac, stamp `71a137b`: PASS, 4 of 4 answers.
- `suite-parallel.sh`: 509 blocks, 5,193 checks, 0 failed, 0 errors. On `71a137b`: 4,985 checks.
- New tests: 32 of the first 50 checks fail on `71a137b` (Astra's run); three broken copies of the code are caught.
- pipdata `baccc33d38f0bdbe3342afb4ee1d9a672683b0b0`, pipster `c0e404ffef9290de597081a371bf9868dfaafa2a`:
  3,831 checks, 0 failed, the same 44 old errors by name with `71a137b` and with `615d88b`.
- `simulate.R` and `simulate-prune.R` (14,000 random histories): newest version never worse than today.
- `turns.sh`: 8 cases with old and new stamps, as in the prototype.
- `real-stores.R`, read-only: same order as today in the 12 stores with versions.
- `rows-without-time.R`, read-only: 0 rows without a time in 13 stores.
- `same-file.R`, read-only: no two versions of one file within 600 seconds in the 4 batch stores.
- `git ls-remote`: `fix/version-order` = `615d88b`; `master` and `perf/batch-saves` unchanged. Diff
  read for private addresses and credentials: none.

## Helpers
- Astra (high) stopped first: after a pruning the order of what is left can change without a save.
  The coordinator's evidence (`simulate-prune.R`) showed the new order is the true one; Astra
  checked it and went on. Now a limit in the plan.
- Opus (high), fresh review of `c9235b6`: 3 findings. 1 (a corrupt row could be kept while good
  versions were deleted) and 3 (a missing test) repaired; 2 is a limit in the plan. Its two
  rechecks: one more missing test (added), then CLEAN on `615d88b` (`random.R`, `corrupt2.R`).
- A second, fresh Astra (high), check before the push: HOLD (a file whose rows all lack a time lost
  snapshots, an old fault with the same cause), then PUSH on `615d88b`.

## Gaps
- A `created_at` column stored as a factor now stops a pruning with an error; stamp writes text.
- Windows: nothing ran there. The script stops with a list if R there lacks a package it needs.
- The full repair needs this stamp on every computer that saves (plan, Limits).
- Scripts take a folder with copies of the code; `setup.R` and the others in this folder have fixed
  scratch paths. pipdata's tests ran with one long file split in parts (`split-tests.R`), same totals.
- Scratch: `/Users/acastanedaa/temp/pip-runs/version-order`; can be deleted now.
- ClickUp sync: none this session, 0 calls. Pending on 1gar0bknz25: one line each on the runner's
  repair, the plan for the order of versions, and this change; 1gar0bknz55 when task 11 ends.
  Last verified sync 2026-12-23T22:54:41Z.
