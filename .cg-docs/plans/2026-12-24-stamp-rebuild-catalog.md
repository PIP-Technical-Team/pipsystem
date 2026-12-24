# Plan: stamp rebuilds its own damaged list of files

Revision 3 (a fresh Astra checked revisions 1 and 2, "agree with changes"; all are taken). Base: stamp `fix/version-order` at `615d88beed0025c971586cf08fec8d867c788627`; pipdata
`feat/m3-working-version` at `baccc33d38f0bdbe3342afb4ee1d9a672683b0b0`. "Coordinator" is the AI
session. Words: the **catalog** is a store's list of files and versions (`.stamp/catalog.qs2`).

## Root cause

pipdata's `data-raw/rebuild_stamp_catalog.R` writes a damaged catalog again from the version
folders. It is a copy, outside stamp, of stamp's private rules, and no test ties the two. When stamp
changed (identifiers inside the store, store ID, save numbers), the copy stayed behind: it asks for
an identifier without naming the store (`:120`), so a file can get another identifier (stamp may still
find it by its older-ID search); it starts from an empty list (`:99`), so the store ID is always lost
and execution records become invalid. The
June plan in pipdata (`.cg-docs/plans/2026-06-24-stamp-atomic-catalog-write.md`, R4) already said the
function belongs in stamp; it was never moved. Correcting only the script leaves that cause open.

## Change

1. **stamp:** new exported `st_rebuild_catalog(alias = NULL, dry_run = TRUE)`, in
   `R/rebuild_catalog.R`, on a new branch `feat/rebuild-catalog` from `615d88b`. An internal
   `.st_catalog_from_folders(alias)` builds the catalog and writes nothing.
2. **pipdata:** `rebuild_stamp_catalog()` keeps its name and arguments and only calls it. It stops with
   a clear message when the installed stamp lacks it.

Rules of the rebuild:

- **Which store.** The alias must be registered: stamp takes an unknown name for the default store.
- **Which files.** One recursive listing of the store, hidden folders too; an error in it stops. What a
  folder is follows from what is in it, not from its name alone, because a user may save
  `raw/versions/part.rds`: `<file>/versions/<id>/artifact` is a version of `<file>`, unless `<id>` has
  its own `stmeta` folder (then it is a file); `<file>/executions/<id>/COMMITTED` is a record.
  Left aside: this store's state folder, and all below the root of another store (a folder with
  its own state folder, or the root of another alias). Any format.
- **Which versions.** A version folder counts when it has the data file (stamp gives it its final name
  last, so it was complete) and a note (JSON, else qs2) with a time, saved for this same place
  (`.st_same_artifact_location()`). Others are left out and named in the result with the reason, and a
  warning says so. Nothing is deleted. A note whose bytes cannot be read is a drive fault: stop.
  A note that can be read but not understood is damage: left out.
- **Damaged data stays listed.** The rebuild does not certify data. Data that changed after its save is
  listed as before the damage: execution checks refuse it, ordinary reads only warn (or say nothing with
  `verbose = FALSE`). Leaving it out would make an older version the newest without a word. The help says so.
- **Note formats:** the mode the note itself records (modern notes), else the files present.
- **Identifiers:** `.st_artifact_id()` with the store named and an empty catalog, so all are portable.
- **Parents** (the last sentence was replaced after the tenth check, see Result)**:** `parents.json`, else the parents in the note; when both exist and differ, `parents.json`, and
  the result names the version. Through `.st_execution_parents()`, which moves addresses recorded on another computer.
- **Store ID:** execution records hold it (`artifact$store`, schema 2). Read every committed
  record and check its checksum; folders without the `COMMITTED` mark are ignored. All agree: that
  ID. No schema 2 record: none, as stamp does before the first one. Records that disagree, or a
  committed record that fails its checksum: stop.
- **Order.** Save numbers are only in the catalog, so they are lost. Rows get no number, except one: the
  live note names the last recorded save, so the version with its time and content goes last with number
  1. Several: those whose note has the same bytes, then the highest identifier. None: no number, and
  time decides. In these two cases (still several, or none) the newest version is **not certain**: the
  result names the file and a warning says so. The next save gets the next number.
- **Only a damaged or missing catalog.** If it can be read, stop: a rebuild would lose the numbers.
- **Writing.** Under the catalog's lock and not inside a batch: copy the damaged file to
  `catalog.qs2.damaged-<UTC time>`, read the copy (if it can be read, the drive failed, not the file:
  stop), then stamp's own write (a rename over the old file), then read it
  back. At no moment is the catalog missing. `dry_run` writes nothing, also no lock file. The help says: no other
  process may use the store, because the lock may not work on a network drive.

## Checks (each fails or cannot run on the old script)

1. Made-up stores in stamp's tests: save, damage the catalog, rebuild. `st_versions()`, `st_latest()`,
   `st_load()`, `st_children()`, `st_execution_info()` and `st_should_save()` answer as before the
   damage; a new save and a new record work. Also: clock stepped back, equal times, a folder left by a
   crash, a note without a time, subfolders, qs2 notes, no records, records that disagree, a
   readable catalog, a missing one, a store moved to another address, an open batch, `dry_run`.
2. stamp's full suite; pipdata's suite the same as before.
3. Read-only on real stores of the test release: the catalog built from the folders against the
   real one (same files, versions, hashes, sizes, newest version). Totals only. Nothing is written.
4. A fresh review (Opus, high), then a fresh Astra before the push of the stamp branch.

Helper: Astra (high) writes the stamp part. Real stores are not rebuilt; that, merge and install wait
for Andres.

## Limits and undo

- A complete version folder whose save was never recorded (a crash just before) becomes a version.
- The newest version is right except for the files the result names; older positions go by the clock (after a step back `3 1 2`, not
  `3 2 1`), so pruning right after a rebuild can delete the wrong older one, and an older stamp sorts
  all by the clock. The help says so. PIP does not prune.
- After the first review: a folder copied by hand inside the store (`sub/x.rds` to `x.rds`) counts as a
  real file, because the place in a note is compared from its end; a name stored with the other Unicode
  form of an accent is left out and named ("wrong location"); folders behind a symbolic link are not read.
- Undo: put the copy back, or drop the branch.
- Later: the error on a damaged catalog could name this function; repair of a readable catalog that
  lost rows; `st_children()` in a moved store with one parent outside it returns nothing (it reads the old
  addresses, `R/version_store.R:1369`): the same with an undamaged catalog, so not part of this.

## Result

Built as planned, then repaired: capital letters in names (found on the real stores, in `780b6bc`) and
eight of the ten findings of the first review (`5d88123`; the other two are limits, above). Rules that became stricter: a damaged parents
entry goes to `parents_differ` instead of stopping the store; a file is `uncertain` also when the clock
disagrees with the live note; `left_out` names other stores inside this one that hold versions; a damaged
JSON note gives way to a readable qs2 one.

Repaired once more after Astra's check before the push (`d011c19`). A list that belongs to no registered store
stops the rebuild and asks to register that store: its state folder can have any name and depth, so its
root cannot be deduced, and taking its files in would let a pruning delete them. A store with its own
name for the state folder, not registered and without a list, cannot be recognized: a limit, in the help.

Repaired a third time after Astra's second check (session of 08:29Z). The root cause of that finding was in
this plan, "Which files": it left aside "a folder with its own state folder", which guesses the root of that
store. Changed rule: only registered stores are left aside; any other state folder or list stops the rebuild.
On the real stores this stops `pip_master`, which has an old test store inside (`old_files/stamp_tst`); with
that store registered, the rebuilt list equals the real one (586 versions). "Note formats" got a rule too:
when a version has both copies of its note they are compared, and `notes_differ` names what differs.

After the third check (`87e0e76`) two rules were added: every version folder on the drive ends in the list or in
`left_out`; and a catalog's lock file marks another store as the catalog does. Two current notes that disagree on
time or content make the newest version uncertain.

After the seventh check (`a0aa9fe`) the rebuild uses the version ID as evidence: it is the hash of file, content, code
and time, and every version in the 12 real lists fits it. This replaces the limit "a folder copied by hand counts as a
real file": such copies are now left out as copies. A field that is lost or cannot be right is named too.

After the tenth to thirteenth checks (`a462ab1`): one rule for parents. Evidence confirms who a parent is (the address below
a root that the same note records, or the version ID), or `parents_differ` names the version. A missing `parents.json` is
named too. A change of `st_save()` that wrote full addresses was tried and taken out: it needs its own plan.
