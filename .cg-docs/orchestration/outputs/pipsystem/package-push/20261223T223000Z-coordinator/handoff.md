---
schema: pip-handoff-v2
project: pipsystem
task: package-push
run: 20261223T223000Z-coordinator
status: completed
updated: 2026-12-23T22:54:33Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b, session of 22:29Z
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipdata
branch: feat/m3-working-version
head: db06e93dbdd015c859f2e3cf4da17b800449346c
plan: .cg-docs/plans/2026-12-23-repair-before-push.md, steps 4 and 5 done, review of step 6 done
next: Andres, questions 5, 9 and 10 in NEXT.md; then the push of pipster and pipdata (step 6)
---

# pipdata repaired on its task branch

## Summary
P1 to P6 are made in seven commits after `593173c`, local only. The fresh review is
clean. Not pushed, not installed, no real-data run.

## Changes
- pipdata: `8d8851b` failed saves (P1); `0257f40` PFW pairing (P2); `63913a5` failed
  files (P4); `7094285` population and prices (P5); `a3b025c` synthetic mean (P6);
  `d42e3d8` stamp `71a137bc36d8a23080d334462b36ca66a916a7e7` in `DESCRIPTION`;
  `db06e93` one check of saved estimates (P3, poverty lines).
- Made by two Astra helpers (high), tests first (12 and 9 new tests, each failed on
  `593173c`). This coordinator changed one thing: `adjust_population()` checks the total
  weight of an area, not each person's, because a weight of zero is allowed
  (`R/pd_dlw_clean.R:694`); and took out two help pages nobody needs.
- One test fixture changed: the PPP year 2005, which has no poverty lines, became 2017;
  a new test keeps 2005, which now fails the poverty estimate instead of passing.
- Here: `proofs/` (briefs, test runner, read-only checks, the reviewer's scripts).

## Checks run
- Suite of `db06e93` with the repaired stamp (temporary library): 824 blocks, 3,829
  checks, 0 failed, 44 errors, the same 44 tests by name as `593173c`.
- `saved-valid.R`, read-only: the new check accepts all 2,910 files in each of the 7
  saved tables (with their own method, coverage from PFW); 0 repeated rows, so the 63
  surveys with rural or urban coverage are not affected by the change in area rows.
- `saved-years.R`, read-only: 0 of 8,868 rows without poverty; 0 double default prices.
- Fresh review (Opus, high) of `593173c..db06e93`: CLEAN; its scripts are in `proofs/review/`.
- The seven commits searched for addresses and credentials: only the usual author line.
- Syndesmos map refreshed.

## Gaps
- **Runner:** `tools/release-run/run-release.R:724` reports failures only for `process`;
  failed estimates end as a success and `all` goes on to `record`. Ready item 1.
- A saved estimate that lacks a whole price year or area passes the check: the table does
  not say what the price-adjusted file holds. No route in pipdata writes one (review,
  finding 1). Later, if ever.
- The next full `process` calculates every survey again once, and all estimates, because
  the code changed. That no number moves is shown with made-up data only.
- Not covered: Windows, the network drive, the real clean step from start to end.
- Before the push, `AGENTS.md` asks for a fresh Astra check of the diff; not run, because
  the push waits for Andres. Answers 5 and 10 will add code, which needs its own review.
- Work folder `/Users/acastanedaa/temp/pip-runs/pipdata-repair` (54 MB) can be deleted
  after the push; its temporary library is useful until then.
- ClickUp sync: 2026-12-23T22:54:41Z, verified by read-back: comment 1700670000066091 on 1gar0bknz25, key `[host-op:pipsystem-m3-pipdata-repair-20261223-v1]`; 4 calls. Pending: 1gar0bknz55 when task 11 ends.
