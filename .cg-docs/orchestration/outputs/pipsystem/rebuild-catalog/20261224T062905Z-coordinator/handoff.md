---
schema: pip-handoff-v2
project: pipsystem
task: rebuild-catalog
run: 20261224T062905Z-coordinator
status: partial
updated: 2026-12-24T09:46:38Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b (sessions of 06:29Z to 09:30Z)
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: feat/rebuild-catalog (local, not pushed)
head: 62628550db1cc70bcc991709fc9d941eaa7f909d
plan: .cg-docs/plans/2026-12-24-stamp-rebuild-catalog.md, revision 3
next: repair the common cause of the tenth check ("Open: the tenth check" below) on 6262855, run all checks, then a fresh Astra with a new brief; push the stamp branch only on PUSH
---

# stamp rebuilds its own damaged catalog

## Summary
stamp can write a damaged or missing catalog (a store's list of files and versions) again from its
version folders, with the store's ID. pipdata's script, a copy of stamp's private rules that had
gone out of date, now only calls it. No real store was rebuilt.

## Changes
- stamp `feat/rebuild-catalog`, on `615d88beed0025c971586cf08fec8d867c788627`: `780b6bc`
  (`st_rebuild_catalog()`), `5d88123` (repairs after the first review), `d011c19`
  (repairs after the check before the push), `e8c4862` (after the second check), `87e0e76` (after the third), `73e7a6a` (after the fourth), `610a2ce` (after the fifth), `f185cdf` (after the sixth), `a0aa9fe` (after the seventh), `cba8dbc` (after the eighth), `6262855` (after the ninth).
- pipdata `feat/m3-working-version`: `965511cb1bcc245353348bec1d403b7816eeaba2` (the script calls stamp),
  local. The installed stamp lacks the function, so the script stops with a message until stamp is installed.
- pipsystem: the plan, this folder, NEXT.md; rows in `experiments/m3/steps.md` (not committed, question 3).

## Checks run (on 6262855, session of 08:29Z; suite and real stores also on each commit from e8c4862)
- `seal-real.R`, read-only, all versions of the 12 real lists: 58,650 of 58,650 fit their own ID (hash of file, content,
  code and time). So the ID can confirm a note, also for versions saved by older releases.
- `damage-sweep.R`: 4,332 damages, one at a time, in a made-up store, three note formats and a moved store: 1,159
  same, 3,014 reported, 112 stopped, 47 silent. Silent: 38 deletions (a whole file or older version; one of two copies
  of a note) and 9 changes of the size to another possible size. Both are in the help. Its totals on `73e7a6a` and
  `610a2ce` (482, 847) are not exact: its parallel parts overlapped and left gaps then.
- Full suite in parallel: 46 files, 564 blocks, 5,461 checks, 0 failed, 0 errors, 0 skipped. The new tests failed on
  the commit before.
- The same comparison with the 12 real stores, read-only: 0 differences in hash, code, size, time, notes and
  newest version; the same 3 interrupted saves only in the rebuilt list. No real version has two copies of its note.
- `pip_master` now stops first: an old test store lies inside it (`old_files/stamp_tst`, with its own list).
  Registered (in memory only), its rebuild equals the real list, 586 of 586 versions. 13 folders are left out as
  "wrong location"; none is in the real list.
- Added lines of `d011c19..e8c4862` and the message searched for private addresses, names, credentials: none.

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
- Second fresh Astra (high), on `d011c19` (`astra-brief-2.md`): HOLD, 2 blocking findings, reproduced and repaired
  in `e8c4862`: a store with a deeper state folder entered the list (the plan guessed its root); a damaged JSON note
  silently overrode its intact qs2 copy. Writing the tests showed a third fault of the same guess: an ordinary folder
  with the name of the state folder lost its versions.
- Third fresh Astra (high), on `e8c4862` (`astra-brief-3.md`): HOLD, 3 blocking findings and 3 small ones, all reproduced
  and repaired in `87e0e76`. Two common causes: a version could be dropped without a report (now each version folder
  ends in the list or in `left_out`), and clues were used only in part (lock file, both current notes).
- Fourth fresh Astra (high), on `87e0e76` (`astra-brief-4.md`): HOLD, 2 blocking findings and 2 small ones, all repaired in
  `73e7a6a`: the check that everything is listed or named did not cover files without versions, nor records.
- Fifth fresh Astra (high), on `73e7a6a` (`astra-brief-5.md`): HOLD, 2 blocking findings and 1 small one, all reproduced
  and repaired in `610a2ce`: a lost newest record lost the store ID; a field lost by the only note became empty.
- Sixth fresh Astra (high), on `610a2ce` (`astra-brief-6.md`): HOLD, 1 blocking finding, reproduced: a damaged save time
  was accepted and a policy by days then deleted the version. Repaired in `f185cdf` for every fact of a note.
- Seventh fresh Astra (high), on `f185cdf` (`astra-brief-7.md`): HOLD, 2 blocking findings, both reproduced: a time with 60
  seconds; two files with the same version IDs after a copy by hand. Repaired in `a0aa9fe` at the common cause: the
  rebuild now uses the version ID, which confirms file, content, code and time.
- Eighth fresh Astra (high), on `a0aa9fe` (`astra-brief-8.md`): HOLD, 1 blocking finding, reproduced by the wider sweep:
  in a moved store a damaged address in a note lost the parent links. Repaired in `cba8dbc`: the parent's version says
  which file it is.
- Ninth fresh Astra (high), on `cba8dbc` (`astra-brief-9.md`): HOLD, 1 blocking finding (the same loss when the parent's
  version was pruned) and 1 small one, both reproduced. Repaired in `6262855`: only an address that other notes confirm
  places a parent.
- Tenth fresh Astra (high), on `6262855` (`astra-brief-10.md`): HOLD, 2 blocking findings, both reproduced by the
  coordinator. NOT repaired: the conversation had been compacted, so the session stopped here.

## Open: the tenth check
Common cause: the rebuild works out a parent's file from an address, and stays silent when nothing confirms that address.
Rule for the repair: a parent link is confirmed by evidence, or it is named in `parents_differ`.
All three are in `R/rebuild_catalog.R`, about lines 600 and 658 to 676.
1. Undamaged store. A parent saved with a short name (`a.rds`) is looked up from R's working folder. A rebuild from
   `sub/` linked the child to `sub/a.rds`, no report (`round-10-wrong-parent.R`).
2. Moved store, one damaged address, the parent's version pruned, and too few notes to confirm the old address: the link
   is lost, no report (`round-10-move-prune.R`, cases `onechild` and `newchild`).
3. Found by the coordinator while repeating 2. The same script with the Mac's default temporary folder (`/var` is a
   shortcut to `/private/var`) stops at the case `clean`: undamaged, moved, the parent's version pruned, and the rebuild
   gives another parent, no report. Probably the old address is written in two ways; not studied further.

Run the scripts from pipsystem with `STAMP=<stamp folder>` and `R_KEYRING_BACKEND=env`. For 1 and 2, `TMPDIR` must be a
folder without a shortcut in its path; for 3 leave the default.

`tests-round-10.patch` (draft tests, not in stamp; `git apply` it there). "the working folder does not decide who a
parent is" fails on `6262855`, 3 checks, as it should. "a parent that nothing can place is named" PASSES on `6262855`,
so it does not show finding 2: rewrite it after `round-10-move-prune.R`, and add a test for 3.

Design proposed, not tried:
- Check a parent when the child's address is not confirmed, the two lists differ, or the parent's name is relative.
- First evidence: the parent's version in the store. Next: an address that other notes confirm, or the one in the
  child's own current note.
- A relative name whose version is gone counts from the store's folder, and is named.
- Still nothing: keep the link and name the child in `parents_differ`. Correct the help (`man/st_rebuild_catalog.Rd`).
- An undamaged real store must still give 0 names in `parents_differ`.

## Gaps
- stamp, apart from this change (`copied-folder.R`): when a file's folder is copied by hand to another place in the
  store, a save at the copy is added to the versions of the original, also with an undamaged list. Cause:
  `.st_artifact_id_legacy()` takes the copy for the original. Whether it happened in a real store: no registered store has a file in a subfolder, so it did not
  happen (`unrecorded-files/20261224T093049Z-coordinator`). NEXT.md, ready list.
- Later: `st_save()` accepts a file inside the store's own state folder; it should refuse. The rebuild names such files.
- To repair `pip_master` for real, first register the old test store (`st_init()` with root `old_files/stamp_tst`)
  or move that folder out. Moving it needs Andres.
- `pip_deflated`: 17 of 2,964 current files, all saved on 2026-12-23 in the hour 04 UTC, have no recorded
  version and hold other data than the recorded one; 0 in pip_pc and pip_meta (`live-unrecorded.R`,
  read-only). Explained: a trial run stopped halfway; nothing reads them
  (`unrecorded-files/20261224T093049Z-coordinator`).
- pipdata's suite was not run: only the script in `data-raw` changed.
- A rebuild over the network is slow: about 1.5 hours for the largest store (an estimate).
- From the first review: the lock, the read-back after writing and "Backup already exists" have no test.
- Nothing ran on Windows.
- ClickUp sync: none, 0 calls. Pending on 1gar0bknz25: one line on this change, with those of handoff
  `version-order/20261224T052900Z-coordinator`. Last verified sync 2026-12-23T22:54:41Z.
- Scratch: `/Users/acastanedaa/temp/pip-runs/rebuild-catalog`; keep until the last check has ended.
