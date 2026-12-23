---
type: plan
title: "Repair what the review found, then push the package branches"
date: 2026-12-23
status: active
---

# Repair what the review found, then push the package branches

Revision 2 · December 23, 2026. Checked by a fresh Astra helper ("agree with
changes"; all its changes are in this revision). Everything here is a commit on a
task branch and can be undone. Not included: push before the review passes, merge,
install in the release library, any real-data run, any change of a method that
moves numbers. Evidence: handoff `package-push/20261223T192900Z-coordinator`, with
the scripts that show the faults (`proofs/`). Lines: stamp `748bec3`, pipdata `593173c`.

**Why.** Three fresh reviews held the push. The checks of the saved world numbers
found no damage (same handoff), but the code can record an incomplete or old
result as good.

**Root causes and changes**

| | Root cause | Change | Finding |
|---|---|---|---|
| S1 | stamp judges a copy by the bytes it read, not by the size of the source (`R/utils.R:64`) | Compare the closed copy with the source's size, taken before the copy; an unknown size is a failure. For the data file and both metadata files | stamp 1 |
| S2 | In a batch a new file has its final name before it is complete, on the belief that nobody reads a file the catalog does not name. `st_load()` does (`R/IO_core.R:1536`, `:707`) | Always write under a temporary name, then rename: take back `748bec3`. The help says that the live file can be newer than the last recorded version | stamp 2, 3, 9 |
| S3 | "The catalog is not there" is read as "this store is new" (`R/version_store.R:290`), and the batch forgets its notes before it has checked anything (`R/batch.R:110`) | Keep an untouched copy of each catalog from the start of the batch. At the end, check every store before writing any: all versions known at the start must be there. If not, write nothing, keep the notes, allow a second try, also after a partial write | stamp 4 |
| S4 | To give a new store its identity, recording a result writes the process's private catalog to disk (`R/execution_state.R:820`) | Write the identity apart from the pending versions. An ordinary save still gives no identity (`test-portable-records.R:466`). Count each note once, also among the incoming ones | stamp 6, 7 |
| P1 | pipdata reads "stamp skipped it" and "stamp failed" as the same thing (`R/save_pip.R:60`, `:181`) | A save that returns an error is a failure, before any look at older versions; in both save functions | stamp 8 |
| P2 | Two lists are paired by position, not by name (`R/pd_cpfw_merge.R:43`) | Pair each welfare type with its own PFW row by `cache_id`; names must be unique; test both orders | pipdata 1 |
| P3 | Reuse and the release record each have their own, incomplete idea of a valid estimate (`R/pd_survey_estimates.R:352`, `R/pd_release_record.R:410`) | One shared check: price-adjusted version, method (with `pipmd_finite`), coverage, complete rows. An estimate that failed is reported missing, also when all fail or none is selected; the other surveys stay valid. Reading a record returns only its own files, old records too | pipdata 2, 3, 4, 10, 15 |
| P4 | A failed file is taken out by its versioned name, so its older version stays in the release (`R/pd_process_data.R:197`) | Take it out by survey and module, both welfare types; other modules stay. Test the two real list writes and a stop between them | pipdata 5 |
| P5 | Missing or double inputs pass in silence | An area without population, or two default PPP versions of one year (not: several areas), stops the survey's adjustment, in both population paths. A PPP year without poverty lines fails only the poverty estimate | pipdata 7, 8, 12 |
| P6 | The mean of a fitted curve is checked before its negative incomes become zero (`R/pd_group_synth.R:117`) | Check it after | pipdata 9 |

**No saved number should move.** P2: in the 15 surveys with two welfare types, both
PFW rows hold the same values. P6: the six surveys stay within the approved 0.1%
(largest gap 0.06%). If a test shows that a number would move, stop and ask Andres.

**Steps.** One session for stamp (1 to 3), one for pipdata (4 to 6).

| | Step | Who | Check |
|---|---|---|---|
| 1 | stamp: tests first, from `proofs/stamp-*.R`; also a stop during a save and a second try, for ordinary and request-based saves | Astra, high | Each new test fails on `748bec3` |
| 2 | S1 to S4 | Astra, high | New tests pass; full suite: 0 failed, 0 errors |
| 3 | Time per save in a batch before and after, made-up files in `kilo_temp`; fresh review; push | Coordinator; reviewer | Time written down; no open finding |
| 4 | pipdata: tests first, from `proofs/pipdata-*.R`, `stamp-downstream.R`; also partial-country runs | Astra, high | Each new test fails on `593173c` |
| 5 | P1 to P6; new stamp commit in `DESCRIPTION` | Astra, high | New tests pass; the only errors are the same 44 tests as before, by name |
| 6 | Fresh review; push, once pipster is on GitHub | Reviewer; coordinator | No open finding |

**Waits for Andres** (`NEXT.md`): the decile method (9), imputations (5), two files
per survey in the estimates (10), who decides when an estimate is repeated (8). P3
is right with either answer to 8.

**Later, before a release uses this code:** damage to a file after its save (stamp
5); old records that name `pip_means` (pipdata 13); a damaged newest run record
stops the next write (pipdata 14).
