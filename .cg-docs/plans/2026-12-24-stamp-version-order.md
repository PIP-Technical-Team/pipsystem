# Plan: stamp records the order of the versions

Revision 4 (revision 3 plus one limit, "Pruning can move the order"). Two fresh Astra
helpers checked revisions 1 and 2 ("agree with changes"); all changes asked are taken. Base: stamp
`perf/batch-saves` at `71a137bc36d8a23080d334462b36ca66a916a7e7`. "Coordinator" is the
AI session. Evidence: handoff `version-order/20261224T002900Z-coordinator`, `proofs/`.

## Root cause

stamp never records which save of a file came last. `st_versions()`, `st_latest()`,
`st_load()` and pruning work it out from the clock (`R/version_store.R:445`,
`R/retention.R:194,403`). If a clock steps back between two saves of one file, or two
computers disagree, the older save is "newest", without an error (seen on made-up files).

## What the evidence says

- **Not urgent.** No step back in time was seen in the test release: 1,668 pairs of
  neighbouring versions in the 10 stores without a rebuild, 4,894 later pairs in the 2
  with one (`row-order-2.R`; one more store is empty). Dates are the only witness, and this
  says nothing about how far a clock can be off. The repair matters because the fault would be silent.
- **The place of a row cannot replace a number.** In `pip` and `pip_master` old rows stand
  newest first. Probable cause: pipdata's `data-raw/rebuild_stamp_catalog.R`, which writes
  them so, and whose backup files are in those two stores only.
- Every stamp version read adds new rows at the end of the table.

## Change (one branch, `fix/version-order`, in stamp)

1. **A number per save.** The versions table gets `save_number`: for each file, the highest
   number so far plus one, given with the version identifier (under the catalog's lock; in a
   batch, by the only process that saves that file). The batch's own counter goes away.
2. **One rule, one function,** for `st_versions()` and pruning: a file's numbers count from
   its last version without a number; what stands before keeps today's order by time.
3. Pruning always keeps the newest version, also when it keeps by days.

`created_at` stays, for people and for "keep the last N days". `save_number` is internal:
`st_versions()` never returns it; the notes of `st_batch_take()` carry it. `st_catalog_query()` does not change: every save sets its pointer.
The help pages on order and pruning say the new rule.

**Why this rule.** With only new stamps it is the order of the saves. After an older stamp
writes, that file goes back to today's order until the next new save. So the choice of the
**newest** version is never worse than today, when rows are added at the end and one
process at a time writes the catalog: 6,000 random histories, 0 worse, 0 wrong with new
stamps only (`simulate.R`). Places further back can change: old saves 1 and 2 with the clock
back, then a new save 3, give `3 1 2` (today `1 2 3`), so "one version back" is 1, not 2.
Revision 1 guessed the order of an older stamp's rows from their place; the check
showed a case where that was worse than today.

## Steps and checks

1. Tests first, from `proofs/turns.sh`: clock back, equal times, batch notes in any order,
   old rows then new (also the `3 1 2` case above), rows without a number after numbered ones, pruning by number and by
   days, pruning twice, no `save_number` in any answer (also an empty one). Those about
   order fail on `71a137b`.
2. The change (prototype: `proofs/prototype.patch`, 35 new lines). Check: full suite. One old
   test changes: "pruning honors timestamp ties and minimum preservation" sets equal times and expects the
   order by identifier. It keeps its assertions for rows without numbers and gets a twin with
   numbers.
3. `proofs/real-stores.R`, read-only: the same order as today in every store.
4. pipdata's suite with this stamp in a temporary library. No change in pipdata.
5. A fresh review (Opus at high, because Astra writes), then the push of the stamp branch.

Helpers: Astra at high writes steps 1 and 2. Merge, install and use on real stores wait for
Andres.

## Limits

- **Older stamps** read the catalog, keep the column and sort by the clock as today, also
  when they prune. The full repair needs the new stamp on both computers. Pruning keeps
  the last save for sure only when that save has a number and none without one follows it.
  PIP does not prune (`retain_versions = Inf`).
- **Pruning can move the order** of what is left, without a save. When it deletes the last
  row without a number, the numbers before it count again: saves 1 and 2 with numbers, 3
  by an older stamp, the clock back each time, give `1 2 3`, and after "keep two" `2 1`.
  That is the true order; today's stamp would keep 1. With pruning by both stamps, 8,000
  random histories: newest version never worse than today, and never worse after such a
  move (`simulate-prune.R`, handoff `version-order/20261224T052900Z-coordinator`).
- **A deletion that stops halfway** can leave the pointer on a version whose folder is broken,
  when pruning moves the order (above) at the same time. Today's stamp does not do this.
  Not repaired: it needs mixed stamps, a clock that steps back, pruning and a failed deletion.
- **Two processes that save one file in one batch** (the help forbids it) repeat numbers without
  an error. No sign of it in the four stores pipdata saves in batches (`same-file.R`).
- **One writer at a time.** On the Mac's network drive the lock can run without locking
  (`R/IO_core.R:1584-1629`). Two processes that write one catalog at once can give the same
  number, or lose a row, as today. A batch exists for that.
- **An older batch** (release stamp) with notes in another order leaves the pointer of
  `st_catalog_query()` wrong until the next save, as today.
- **Undo:** go back to the older stamp; that also brings back today's fault, and
  what pruning deleted does not come back.
- The pointer that `st_catalog_query()` reads names the first version in 45 files of `dlw`
  and 1 of `dlw_inv` (all saved in April). pipdata does not ask those stores with it; the next
  save of each file corrects it.
- pipdata chooses by time between two rows of one survey under two addresses, and in the
  deflation inventory (`R/build_pip_inventory.R:244`, `R/dependency_execution.R:290,627`,
  `R/pd_deflation.R:306`). Another question.
- **The rebuild script is a separate task** (`NEXT.md`). It loses the numbers, so a rebuilt
  store starts again from the order by time. Later: write the number in each version's folder.

Rules: smallest change that works; no safeguard for what a rerun can repair; one check
per step; no country exceptions.

## Result (2026-12-24)

Steps 1 to 5 are done, and the branch is on GitHub: stamp `615d88beed0025c971586cf08fec8d867c788627` on `fix/version-order`.
Evidence: handoff `version-order/20261224T052900Z-coordinator`. The reviews added one rule:
pruning works only on the versions that `st_versions()` lists. A catalog row without a time is not
listed: it is neither counted nor deleted, and never becomes the newest because of a pruning.
