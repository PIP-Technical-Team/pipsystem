---
type: plan
title: "Repair what the review found, then push the package branches"
date: 2026-12-23
status: active
---

# Repair what the review found, then push the package branches

Revision 3 · December 23, 2026 (stamp part: see "Revision 3" below; the pipdata part is as in
revision 2). Revision 2 was checked by a fresh Astra helper ("agree with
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

**State, December 23:** steps 1 to 5 done; the fresh review of step 6 is clean (pipdata
`db06e93`, handoff `package-push/20261223T223000Z-coordinator`). The push is open.

**Waits for Andres** (`NEXT.md`): the decile method (9), imputations (5), two files
per survey in the estimates (10), who decides when an estimate is repeated (8). P3
is right with either answer to 8.

**Later, before a release uses this code:** damage to a file after its save (stamp
5); old records that name `pip_means` (pipdata 13); a damaged newest run record
stops the next write (pipdata 14).

## Revision 3: the stamp part after the second review

Checked by a fresh Astra helper ("agree with changes"; all its changes are below).

S1 to S4 were made (stamp `f31789d`, local commit). Two fresh reviews (Astra and Opus)
held it again, with scripts that show each fault. Together they show two deeper roots.

- **Root A.** stamp reads "I do not see the file" as "the file does not exist":
  for the catalog, at the start and at the end of a batch and in an ordinary save
  (`R/version_store.R:295`), and for the metadata of a version (`:949`).
- **Root B.** An execution record is final at once; a version saved in a batch is
  pending until the end. The two were never made for each other. A worker that stops,
  or a store ID that is lost, makes records invalid for good. PIP does not combine
  them: `st_rebuild()` is called only in pipdata `R/dependency_execution.R:149`, a
  route that opens no batch, and `st_record_outcome()` nowhere.

| | Change | Root | Finding |
|---|---|---|---|
| T1 | One reader decides whether a catalog exists. An error of the drive is an error, not an absence (`fs::file_info()` stops on any error but "not found"; `fs::file_exists()` says FALSE). An absence must also agree with the list of files in the state folder, which `st_init()` always makes; if not, stop. Hidden files count, and Windows ignores capitals. Without a state folder a question answers "no versions", as today; a write makes the folder first or fails. It costs nothing when the catalog is there, and it protects ordinary saves too | A | Astra 3; the older fault of ordinary saves |
| T2 | The batch remembers whether each catalog was there at the start. If it was, or if an earlier try of the finish wrote it, a missing catalog is an error, also for a store without versions; if not, T1 decides. The start writes nothing. The check of known versions and ID stays, in both looks | A | Astra 3, 4; Opus 2 |
| T3 | One decision, made once per save (option `meta_format`), says which metadata files are written, copied to the version and named in the catalog: exactly those. One that is missing stops the save. When the option changed, the old file of the other kind must really be gone, or the save stops | A | Astra 1; Opus 5 |
| T4 | In a version folder the data file gets its final name last, by a rename inside the folder. A folder with a data file is complete | S2 | Astra 2 |
| T5 | In a batch, `st_rebuild()`, `st_record_outcome()` and a real `st_prune_versions()` on its stores are refused before they do anything (the whole plan is checked first; dry runs and other stores work). The S4 code for IDs in a batch goes away. Saves with a request stay. Automatic pruning after a save does not run in a batch | B | Astra 4, 5; Opus 2, 4, 6 |
| T6 | A note keeps the address of its catalog, taken when the file is saved; the end of the batch groups, reads, locks and writes by that, not by the alias | alias looked up twice | Opus 1 |
| T7 | `st_save()` alone decides to go without a lock, when the store it saves to is in the batch. The lock helper has no exception | path used instead of store | Opus 3 |

T5 replaces S4: refusing an unused combination removes code; supporting it would add a
pending state to every record. If Andres chooses 8 A (stamp decides, one result per
survey and estimate), records in batches must be designed then, with their own test.

Not covered: a drive that hides a file from two different questions, at the start of a
batch or in an ordinary save. Nothing in stamp can tell that store from a new one.

**Steps 1 to 3 again:** tests first from the reviewers' scripts (handoff
`package-push`, second session, `proofs/`), each failing on `f31789d`; then T1 to T7;
full suite; time per save; the same two reviewers' questions, fresh; then push.

**Taken out of this plan (session of 21:28Z): which version is the newest.** stamp
decides it by the time of the save, on GitHub too. `0cbca28` corrected the time, which
is the symptom, and left cases open; `e4fbf76` takes it out. Root repair, with its own
plan: the catalog gives each version a sequence number under its lock; rows without one
keep the time order. Rows alone do not show the order in some old catalogs
(`proofs/saved-order.R`: 49 files of the store `pip`).

**Also taken out: going on with a batch after a failed finish** (stamp `b11121a`).
Reviews 6, 7 and 8 each found an old value there without an error. Root: the memory of
the batch and the drive can disagree. PIP never uses the route. After a failed finish the
stores are not read or changed; finishing again or closing the batch are the two ways out.
