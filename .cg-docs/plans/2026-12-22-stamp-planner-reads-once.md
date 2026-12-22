---
type: plan
title: "stamp's planner reads each thing once"
date: 2026-12-22
status: active
---

# stamp's planner reads each thing once

Revision 1 · December 22, 2026 · M3 task 11, before any stage is switched ·
**Approved by Andres on December 22, 2026** ("option 1, go"): the change, its
tests, both helpers, a new timing with made-up files in `kilo_temp`, and one
push of the new stamp branch. Not approved: merge, pull request, release,
install in the release library, switching a stage.

**Problem.** On the shared drive stamp needs about 4.8 seconds to decide that
one file needs nothing; pipdata's planner needs 0.035 to 0.081
([brief](../brainstorms/2026-12-22-m3-which-engine-decides-reruns.md), "Planning time").

**Root (read at stamp `df67ba4b5a8ce37990a14acd008fbdbad62e1c97`).**
`.st_execution_decide()` in `stamp/R/execution_state.R` makes a new, empty
`.st_execution_context()` for every file, so nothing read for one file helps the
next. Inside one file, `.st_execution_validate_pin()` reuses an earlier check
only when `require_checksum` is TRUE, and the call for the file's own output does
not set it. Each check reads the whole version list again (`.st_catalog_read()`).
Count per unchanged file: about 60 disk calls, 5 reads of the version list, the
data file read about 3 times.

**Must stay.** A missing, damaged or edited file is never taken as current. That
is why stamp reads the bytes. `st_rebuild()` decides again just before it builds
each file (`stamp/R/rebuild.R`); that second look must see the disk as it is then, not
what the plan remembered.

**Goal.** Within one plan, each version list is read once and each data file at
most once. Every decision and reason stays the same.

**Steps** (one writer; one check each)

1. Branch `fix/plan-reads-once` from `df67ba4…` (the installed commit, so the new
   hash method is not mixed in), in stamp's main checkout. Check: branch and SHA.
2. Write the failing tests first: count the reads of the version list and of the
   data file in a plan of several unchanged files; also a file changed on disk
   between the plan and the rebuild must still be noticed. Check: the count tests
   fail on `df67ba4…`.
3. Make one plan share what it reads. Check: the new tests pass; the full stamp
   suite has no new failure against `df67ba4…`.
4. Same decisions: run `price-adjustment-trial.R`, `failure-release.R` and
   `stamp-planner-limits.R` against a scratch library that holds the new stamp.
   Check: same results as on December 22. Never touch the release library.
5. Time it: `planner-trips.R`, `planner-file-size.R`, and `planner-timing.R` on
   this Mac and in `kilo_temp`. First correct the script: its time limit ignores
   the first 10 files, and it leaves empty folders on the share. Check: time per
   file reported beside December 22's; the test folder is gone.
6. Fresh review of the diff (Opus, high), then the push, and `git merge-tree`
   against `feat/hash-r-version-free`. Check: origin shows the SHA.

Helpers: Astra (`codex:astra`) at high writes steps 2 and 3; a fresh Opus at
high reviews in step 6, because a mistake could make stamp skip work it should
redo. The coordinator runs steps 1, 4, 5 and the push.

**Stop and ask Andres** if the goal needs a weaker check of the files, or if the
new time is still too long to plan 4,150 files. One protected read per file has a
cost that this plan does not remove: opening a small file on the share took 0.3
to 0.5 seconds from this Mac.

## Result (December 22, 2026)

All six steps are done. stamp `fix/plan-reads-once` at
`b975f9a52c7a1bea179fd7384183f3dc4f16bce6`, reviewed and pushed; not merged and
not installed. Decisions are the same as before the change.

| Planning one unchanged file | Before (`df67ba4`) | After |
|---|---|---|
| Reads of the version list, whole plan | 5 per file | 1 |
| Reads of the data (saved version + current file) | 3 | 2, one each |
| Disk calls | 56 | 34 |
| This Mac's disk, 160 files | 13 ms | 11 ms |
| Shared drive from this Mac, same 20 files | 5,648 ms | 4,134 ms |
| Same, 4 R processes at once | not timed | 1,420 ms |
| Same, 10 R processes at once | not timed | 739 ms |

**The goal is met, but the share is still too slow from this Mac:** 4,150 files
would need about 4.8 hours in one process (estimate from 20 files). The rest is
network waiting: one round trip takes about 76 ms and each file needs 34 calls.
This is the stop condition above; Andres decides how to go on.

### On the Windows computer (December 22, 2026, 20 made-up files)

| Planning one unchanged file | `df67ba4` | `b975f9a` | 4,150 files with `b975f9a` |
|---|---|---|---|
| Shared drive from this Mac (`kilo_temp`) | 5,648 ms | 4,134 ms | 4.8 hours |
| Windows, `kilo_temp` (that computer's own disk) | 242 ms | 188 ms | 13 minutes |
| Windows, release share | 271 ms | 218 ms | 15 minutes |

Ordering the files adds about 1 minute (measured on the Mac). Reading the bytes
of full-size files comes on top and is not timed on Windows. **Recommendation
(coordinator): no more changes to stamp for speed; plan and save on Windows,
not on the Mac.** Evidence:
`m3-continue/20261222T211450Z-coordinator`.

**Later, only if 15 minutes becomes a problem:** on Windows stamp looks up the
same folder addresses 68 times per file (`.st_normalize_path()`,
`stamp/R/aaa.R:156`), 120 of the 218 ms. Remembering them within one plan would
save up to about 8 minutes per 4,150 files.

## Gaps

Saving with stamp on the share took about 33 seconds per small file
(about 176 disk calls) from this Mac, 0.7 on Windows; this plan does not change it. The
call counts are upper counts, because some calls are nested.
