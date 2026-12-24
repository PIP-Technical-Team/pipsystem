---
schema: pip-handoff-v2
project: pipsystem
task: rebuild-catalog
run: 20261224T062905Z-coordinator
status: partial
updated: 2026-12-24T11:35:00Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b (sessions of 06:29Z to 10:29Z)
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: feat/rebuild-catalog (local, not pushed)
head: 1be54124c0de00447bb716de898168c3c12f9832
plan: .cg-docs/plans/2026-12-24-stamp-rebuild-catalog.md, revision 3
next: push stamp feat/rebuild-catalog at 1be54124c0de00447bb716de898168c3c12f9832 (check 17 said PUSH), after confirming the head is still that commit; then close this handoff
---

# stamp rebuilds its own damaged catalog

## Summary
stamp can write a damaged or missing catalog (a store's list of files and versions) again from its
version folders, with the store's ID. pipdata's script, a copy of stamp's private rules that had
gone out of date, now only calls it. No real store was rebuilt.

## Changes
- stamp `feat/rebuild-catalog`, on `615d88beed0025c971586cf08fec8d867c788627`: `780b6bc`
  (`st_rebuild_catalog()`), `5d88123` (repairs after the first review), `d011c19`
  (repairs after the check before the push), `e8c4862` (after the second check), `87e0e76` (after the third), `73e7a6a` (after the fourth), `610a2ce` (after the fifth), `f185cdf` (after the sixth), `a0aa9fe` (after the seventh), `cba8dbc` (after the eighth), `6262855` (after the ninth), `1dc4fe2` and `2d69189` (after the tenth), `14aa55d` (after the eleventh), `a142a6b` (after the twelfth), `a462ab1` (after the thirteenth; it takes
  the change of `st_save()` out again), `8f89431` (after the fourteenth), `2d398c6` (after the fifteenth), `1be5412` (after the sixteenth).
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
  coordinator, repaired in the rebuild (next section).

## The tenth check: cause and repair (session of 10:29Z)
- **Root cause.** stamp cleaned the address of a saved file, but wrote the address of a parent as the caller typed it. A
  short name then depended on R's working folder (fault 1), although `file`, requests and `st_is_stale()` count it from
  the root of the store. The rebuild added the second half: it trusted an address in silence (fault 2).
- **Correction.** The guess recorded here for fault 3 (`/var` is a shortcut) was wrong. The Mac's temporary folder ends in
  `/`, so the typed address had `//` and did not match the root (`~/temp/pip-runs/rebuild-catalog/r11/third.R`).
- **Weight.** The 13 real stores hold 0 parent links in about 58,650 versions (`r11/real-parents.R`, read-only, totals).
  Checks 8, 9 and 10 were about a part that PIP does not use yet. So the repair is one simple rule, not more guesses.
- **Repair of the rebuild:** `.st_place_parents()` alone decides who a parent is. Evidence confirms it, or `parents_differ`
  names the version. The help has a section on parents.
- **The save, tried and taken out:** `1dc4fe2` made `st_save()` write the full address of a parent. That is the root of these
  spellings, but checks 12 and 13 each found that it broke links (stores registered with `~`; a store inside another). It
  needs a plan of its own, and the rebuild does not need it. The patch: `git diff 62628550 a142a6b -- R/version_store.R R/IO_core.R`.
- **Eleventh fresh Astra (high), on `2d69189` (`astra-brief-11.md`): HOLD,** 2 blocking findings, taken and repaired in `14aa55d`.
  A list of parents with names was not written in full. A note damaged into the present address made a parent look external in
  silence: the one place where the new rule still trusted without evidence. It agreed with the root cause. Its third point is in Gaps.

- **Twelfth fresh Astra (high), on `14aa55d` (`astra-brief-12.md`): HOLD,** 1 blocking finding, a fault that `1dc4fe2` brought in: in a
  store registered with `~` the saved address of a parent lost the `~`, and the child was no longer found. Repaired in `a142a6b`,
  with a test that crosses the ways to write an address. The coordinator found the same fault for a parent in another
  store before the next check, and repaired it there too.

- **Thirteenth fresh Astra (high), on `a142a6b` (`astra-brief-13.md`): HOLD,** 3 blocking findings: a nested store (by the
  save change, taken out); `~` of another home folder; a lost `parents.json` that was not named. All answered in `a462ab1`.

- **Fourteenth fresh Astra (high), on `a462ab1` (`astra-brief-14.md`): HOLD,** 1 blocking finding: a test store moved into the place
  of the current one took that store's file as a parent, for the present address counted as proof. Repaired in `8f89431`. The
  matrix lacked that move; it has it now.

- **Fifteenth fresh Astra (high), on `8f89431` (`astra-brief-15.md`): HOLD,** 1 blocking finding: with `~`, the present address could
  still count as proof. Repaired in `2d398c6` by taking that exception out: only the root in the same note proves an address.

- **Sixteenth fresh Astra (high), on `2d398c6` (`astra-brief-16.md`): HOLD,** 1 blocking finding: a copy of a store has the same
  version IDs, so a version ID made a parent in the original a file of the copy, in silence. Repaired in `1be5412`: a version ID
  only improves a guess, and a guess is always named. Price: an undamaged store whose parents were typed as short names, or
  with `~` on one side only, gets those versions named. No real store has parents.

## Checks run (on 1be5412, session of 10:29Z)
- Full suite: 46 files, 572 blocks, 5,499 checks, 0 failed, 0 errors, 0 skipped.
- `parent-matrix.R` (new): the ways to write a parent's address x form of the root x moves x damages x pruning, and copies of a store. 7,872
  cases: 804 right, 7,020 named, 48 silent. The 48 need three accidents at once (in the help). The code of
  `6262855` stops with an error in this test, so it gives no total to compare.
- `damage-sweep.R`, now also with a moved store where only the child's notes record the old address, with odd spellings, and with
  notes that name the present address: 5,690 damages, 1,376 same, 4,149 reported, 112 stopped, 53 silent: 42 deletions and 11
  changes of the size to another possible one (both in the help).
- The 12 real stores, read-only (30 files sampled in each of the five large ones): 0 differences in hash, code, size, time,
  notes and newest version; 0 names in `parents_differ`; the same 3 interrupted saves only in the rebuilt list.
- **Seventeenth fresh Astra (high), on `1be5412` (`astra-brief-17.md`): PUSH,** no blocking finding. It read all 19 commits; the 306
  checks in 63 catalog tests passed; it did not rerun the full suite or use Windows. It found no private address or
  credential. Four small points: Gaps, "From check 17". Result received at 11:29Z, after the sixth session of the New York day,
  so the branch was not pushed.

## Gaps
- stamp, apart from this change (`copied-folder.R`): when a file's folder is copied by hand to another place in the
  store, a save at the copy is added to the versions of the original, also with an undamaged list. Cause:
  `.st_artifact_id_legacy()` takes the copy for the original. Whether it happened in a real store: no registered store has a file in a subfolder, so it did not
  happen (`unrecorded-files/20261224T093049Z-coordinator`). NEXT.md, ready list.
- Also apart from this change: `st_prune_versions(path = )` compares recorded addresses (`R/retention.R:166`), so in a store
  opened at another address a file name can match nothing. It says "nothing to prune" and deletes nothing. PIP does not prune.
- Also apart: in a store that moved, `st_is_stale()` and plans without requests read the old addresses in the notes
  (`R/version_store.R`, `R/rebuild.R:703`), so a changed parent is not seen (Astra, check 11). The help says so. Plans with
  requests, which pipdata uses, are not affected as far as read.
- **Separate task: the address of a parent in stamp.** One address has many spellings (`~`, `//`, relative, a store inside another), and
  each reader compares them in its own way: the catalog counts a relative one from the working folder, `st_is_stale()` from the
  store. Wanted: one function that turns an address into store and place, used by save and readers. Plan first.
- **From check 17**, none blocking, not repaired and not reproduced by the coordinator:
  - Help, `R/rebuild_catalog.R:106-112`: it says a parent outside stays outside. In a copy registered with `~`, a full address in
    the original gave a local link (with a warning). Say that an uncertain address can favor the local version.
  - Help, `R/rebuild_catalog.R:118-121`: add "without requests". With `parents.json` missing, `st_is_stale()` gave FALSE, but a
    request raised an error.
  - `R/batch.R:252`: `~` and its full address count as two stores, so a repair through the second name wrote during an open
    batch. An older fault; it belongs to the separate task on addresses above.
- `pipfun::get_file_from_gh()` sometimes gets an empty answer from GitHub when nine runs start together; the `pip` store then
  failed in setup, twice, and passed when run again alone. Cause of the empty answer: UNKNOWN.
- `tests-round-10.patch` is replaced by the tests in stamp.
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
