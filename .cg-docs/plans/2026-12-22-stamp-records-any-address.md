---
type: plan
title: "stamp accepts its own records from any address"
date: 2026-12-22
status: active
---

# stamp accepts its own records from any address

Revision 1 · December 22, 2026 · M3 task 11, before any stage is switched ·
**Approved by Andres, steps 1 to 6.** Lines: `stamp/R/execution_state.R` at
`b975f9a52c7a1bea179fd7384183f3dc4f16bce6`. Evidence and the paths not chosen:
handoff `m3-continue/20261222T221846Z-coordinator`.

**Root cause.** Beside each file, stamp saves a record that proves how the file
was made. The record must say "this file, in this store". It says so with the
address, which tells *where* a store is, not *which* store it is. In October
stamp named every file that way. On December 8 the version list was corrected and
the records were left out, in writing (stamp pull request 20, "Not covered").
On made-up files, three things each cause a refusal on their own:

1. **The address** of the store (`:51`), the file (`:130`) and its parents (`:80`, `:484`).
2. **Capital letters:** Windows records names in lower case, the Mac does not.
3. **The R version,** which is part of two check codes (`:157`, `:414`). Windows has
   R 4.5.1, this Mac 4.6.2. An R upgrade on Windows alone would block every record.

**Change.** Each store gets an ID, saved once inside it. A record names that ID
and the file's place in the store, ignoring capitals. The check codes leave out
the R version. The checks for missing or damaged files stay as they are.

**What happens to**

- **Records already saved:** none found in about 14,600 saved files on the
  release share; only a test-only part of pipdata writes them. Nothing to convert.
  Other users of stamp (it is public) keep theirs: valid where they are valid
  today, refused elsewhere, never rewritten.
- **Parents:** in the same store, they work from any address. In another store,
  still refused, as today; pipdata passes those as fingerprints.
- **Drive letter against network address on one Windows computer:** refused today
  (expected from R's help page, not run on Windows; step 6 tests it), accepted
  after the change. In one session, use one of the two throughout.
- **A full copy of a store** has the same ID and counts as the same store, because
  stamp cannot tell a copy from a move. Its files are still checked.

| | Step | Who | Check |
|---|---|---|---|
| 1 | Branch `fix/portable-records` from `b975f9a` | Coordinator | Branch and SHA |
| 2 | Tests first. Accept: other address, parents, capitals, R 4.5.3. Refuse: record of another store or file; missing or damaged file or record | Astra, high | The accept tests, and a failure record copied from another store, fail on `b975f9a` |
| 3 | The change | Astra, high | New tests pass; full suite has no new failure |
| 4 | Nothing else moves: December 22 scripts; a store saved by `df67ba4` at its own address; versions a record needs stay protected from deletion | Coordinator | Same results as before |
| 5 | Fresh review, looking for records wrongly accepted; one push | Opus, high; then coordinator | No open finding; origin shows the SHA |
| 6 | Made-up files in `kilo_temp`: saved on Windows, planned by drive letter and from this Mac, and the reverse | Andres runs one script on Windows; coordinator on this Mac | "Nothing to do" each time; folder deleted |

**What could go wrong.** (a) stamp accepts a record it should refuse, and old
numbers stay: steps 2 and 5 are there for this. (b) An older stamp refuses the
new records. That blocks work but gives no wrong number; every computer that uses
a store needs the new stamp first. (c) A lost store ID blocks that store's
records; the ID is also in every record, so it can be put back.

**Undo:** yes, by dropping the branch, until the first real record is saved.

**Recommendation (coordinator):** do it now, while there is nothing to convert.

**One "go" from Andres approves** steps 1 to 6, both helpers, made-up files in
`kilo_temp`, one push of the new branch, and this sentence in `SYSTEM_DESIGN.md`,
section 6: "**Decided.** `stamp` knows a store by an ID saved inside it, and a file by
its place in that store, never by its address." **Not included:** merge, pull
request, release, install in the release library, switching a stage, real data.

## Result so far (December 22, 2026)

Steps 1 to 5 are done. stamp `fix/portable-records` is on GitHub at
`63eb100d07edeb9754903b756d3f43f6e50f93fd`, not merged or installed.

| Step | Result |
|---|---|
| 1 | PASS: branch made from `b975f9a` |
| 2 | PASS: 35 of the 110 new checks fail on `b975f9a`, as they should |
| 3 | PASS: full suite, 4,675 checks, 0 failed (4,540 before) |
| 4 | PASS: same answers as `df67ba4` on a store it saved and in the December 22 scripts; R 4.5.3 and 4.6.2 give the same check code |
| 5 | PASS: the review found three ways to keep old numbers; all fixed, then pushed |
| 6 | NOT RUN: waits, because a working pipeline comes first (Andres, December 23) |

Evidence: `m3-continue/20261223T013443Z-coordinator` (steps 1 to 4) and
`m3-continue/20261223T025500Z-coordinator` (step 5).

## Gaps

- Nothing ran on Windows. A link on this Mac stood in for the drive letter; R's
  help page for `normalizePath` says R tries to keep a drive letter.
- pipdata's own fingerprints can also change with the R version
  (`pipdata/R/code_fingerprint.R:121-124`): extra reruns, not refusals. To settle
  before a stage is switched.
- Disks where `A` and `a` are different files (Linux) are not covered.
