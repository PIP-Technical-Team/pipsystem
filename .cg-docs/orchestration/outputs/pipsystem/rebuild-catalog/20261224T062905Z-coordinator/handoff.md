---
schema: pip-handoff-v2
project: pipsystem
task: rebuild-catalog
run: 20261224T062905Z-coordinator
status: partial
updated: 2026-12-24T07:44:00Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b (sessions of 06:29Z and 07:29Z)
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: feat/rebuild-catalog (local, not pushed)
head: d011c19931ffd5a2795e5d9c91c2f692d59647d0
plan: .cg-docs/plans/2026-12-24-stamp-rebuild-catalog.md, revision 3
next: start a second fresh Astra (codex, gpt-6.3-astra, high) with astra-brief-2.md on d011c19; if PUSH, push the stamp branch
---

# stamp rebuilds its own damaged catalog

## Summary
stamp can write a damaged or missing catalog (a store's list of files and versions) again from its
version folders, with the store's ID. pipdata's script, a copy of stamp's private rules that had
gone out of date, now only calls it. No real store was rebuilt.

## Changes
- stamp `feat/rebuild-catalog`, on `615d88beed0025c971586cf08fec8d867c788627`: `780b6bc`
  (`st_rebuild_catalog()`), `5d88123` (repairs after the first review), `d011c19`
  (repairs after the check before the push).
- pipdata `feat/m3-working-version`: `965511cb1bcc245353348bec1d403b7816eeaba2` (the script calls stamp),
  local. The installed stamp lacks the function, so the script stops with a message until stamp is installed.
- pipsystem: the plan, this folder, NEXT.md; rows in `experiments/m3/steps.md` (not committed, question 3).

## Checks run (on d011c19, session of 07:29Z)
- `suite-parallel.sh`: 46 files, 543 blocks, 5,348 checks, 0 failed, 0 errors, 0 skipped. The new tests for
  Astra's findings failed on `5d88123`.
- `compare-real.R`, `compare-sample.R`, read-only, against the real catalogs of `20261207_TEST`: 12
  stores, 231 files in all (30 sampled in each of the five large stores). Hash, size, time, notes and
  newest version: 0 differences. Only in the rebuilt list: 3 version folders (pip_meta 1, pip_pc 2) of
  saves that were interrupted (plan, Limits).
- pipdata's script, tried by the session of 06:29Z: stops with a clear message with the release stamp, works with the new one.
- Added lines of the diff searched for private addresses, names and credentials: none (07:29Z).

## Helpers
- Astra (high): checked the plan twice, wrote the stamp part.
- Opus (high), fresh review of `780b6bc`: 10 findings, 3 to fix before the push. 1 to 6, 9 and 10
  repaired in `5d88123`; 7 and 8 are limits in the plan. Recheck of
  `5d88123`: CLEAN, 5 small points, none blocking. Two taken with a test, the rest are limits.
- Fresh Astra (high), check before the push of `5d88123`: HOLD, 4 blocking findings, all reproduced by the
  coordinator and repaired in `d011c19`: files of an unknown store inside this one entered the list; capital
  letters in stamp's folder names hid versions; a missing store became an empty one; a parent list that
  lost a field lost a dependency. The two reviews by Opus had not found them.
- Second fresh Astra (high), on `d011c19`: NOT STARTED. T3 Code refused it ("parent_not_active"): the last turn
  of the 07:29Z session was started by a message of another session, not by T3 Code, so it had no active
  run and could start no helper. A session started by the timer can. The brief is `astra-brief-2.md`.

## Gaps
- `pip_deflated`: 17 of 2,964 current files, all saved on 2026-12-23 in the hour 04 UTC, have no recorded
  version and hold other data than the recorded one; 0 in pip_pc and pip_meta (`live-unrecorded.R`,
  read-only). Cause and effect downstream: UNKNOWN. NEXT.md, ready list.
- pipdata's suite was not run: only the script in `data-raw` changed.
- A rebuild over the network is slow: about 1.5 hours for the largest store (an estimate).
- From the first review: the lock, the read-back after writing and "Backup already exists" have no test.
- Nothing ran on Windows.
- ClickUp sync: none, 0 calls. Pending on 1gar0bknz25: one line on this change, with those of handoff
  `version-order/20261224T052900Z-coordinator`. Last verified sync 2026-12-23T22:54:41Z.
- Scratch: `/Users/acastanedaa/temp/pip-runs/rebuild-catalog`; keep until the last check has ended.
