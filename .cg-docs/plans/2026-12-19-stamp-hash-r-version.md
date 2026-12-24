---
type: plan
title: "Make stamp's content hash independent of the R version"
date: 2026-12-19
status: active
---

# Make stamp's content hash independent of the R version

Revision 1 · December 19, 2026 · **Approved by Andres on December 21, 2026**; step 4 dropped by Andres the same day · M3 step 02,
option A chosen on December 18. Keep February 28, 2027 fixed.

**Problem.** `st_hash_obj()` hashes R's serialized bytes (stamp R/hashing.R:269–279,
installed df67ba4, same at a941313). Those bytes hold the R version that
made them (header bytes 7–10). R 4.5 also stores a "growable" marker on
names that R 4.6 clears (word `00 02 00 10` vs `00 00 00 10`), and the same
values can be stored in a compact or ordinary form. So equal tables hash
differently by R version and by how they were built. This is why 25 older
files fail the strict check ([evidence](../orchestration/outputs/pipsystem/m3-continue/20261218T220808Z-coordinator/checks.md#stamp-hash-depends-on-the-r-version)),
and every R upgrade would make all stored files look changed.

**Goal.** Equal tables give equal hashes on any R version and machine. Old
records stay readable and are never overwritten. No check is loosened.

## Steps

Work in stamp on new branch `feat/hash-r-version-free` from df67ba4 (the
line PIP installs). Pipdata and pipload adjust only where they compare.

1. **New hash method in stamp.** Rebuild names, strings and compact values
   into one ordinary form, sort attributes as today, serialize, drop the
   header (14 bytes plus the encoding length and text), hash the rest.
   Record `hash_method = "obj-v2"` with every new hash in sidecars, the
   catalog and receipts; a record without it is the current method.
   *Check:* new tests show equal hashes for one table built compact and
   ordinary, with and without the growable marker, and for bytes saved
   by R 4.5.3 (kept as a small invented test file; R 4.5.3 has no stamp
   library) against R 4.6.2. The two tests that expect the full byte stream
   (test-audit-hashing.R:3–4,24–25) get the new rule, and nothing else.
2. **Compare like with like.** Wherever stamp compares hashes (save skip,
   `st_changed`, load check, snapshots, receipts), compare only hashes of
   the same method; for a current-method record, recompute with the current
   method. A method change alone never creates a new version or a rerun.
   *Check:* stamp's full test suite; a store saved with today's stamp, then
   saved again with the new one, adds no version.
3. **pipdata and pipload.** Pass the method through the exact comparisons
   (save receipt, receipt against master, reload checks, DLW change
   detection: pipdata R/save_pip.R:134–168, R/dependency_execution.R:620–678,
   R/valid_dlw_load.R:708–735). *Check:* the affected test files, plus a
   clean-only run on invented fixtures that reuses everything.
4. **One-time re-record, shared write, separate approval.** For each
   stored version, read the file, verify it against its recorded hash
   where the current method can, and add the `obj-v2` hash beside the old
   one. Report counts before and after; nothing is removed. *Check:* rerun
   the strict checks of PREV on all 4,053 entries; zero overwritten records.

Fresh Opus review of steps 1–3 before step 4 (a hidden error here changes
which surveys are reused). **Done December 21, 2026:** no false reuse or false
rejection found; step 4 cannot run as written (see Gaps).
**Step 4 dropped by Andres on December 21, 2026 (option A):** old records
keep `obj-v1` and are never rewritten; each file moves to `obj-v2` the next
time it is saved. Steps 1–3 are the whole change.

## Decisions this plan needs from Andres later

- **The 25 files the current method cannot verify** on today's R. Either
  rebuild them from their source (gated runs), or accept them through the
  file's own QS2 checksum and length. Recommended: rebuild, because no
  independent check of their contents exists.
  **Decided by Andres on December 21, 2026: rebuild.** Runs planned in
  [the rebuild plan](2026-12-21-m3-rebuild-25-files.md), one approval for all.
- **Publication.** stamp is public (CRAN). Pushing the branch, a pull
  request and a CRAN release each need approval.

## Dates and limits

Steps 1–3 by January 8, 2027 (step 4 dropped). This
fits M1's January 22 rerun decision. Smallest working change; installed
tools only; one writer per repository; one check per step. No push, shared
write or release without approval.

## Gaps

The Windows server's R version is UNKNOWN. Formats other than QS2 and RDS
are not covered. Whether the stored historical files hold the growable
marker beyond the 21 tested is UNKNOWN.
- Found by the fresh review (December 21, 2026): step 4 as written has no
  effect and its obvious forms break stored proofs. stamp compares one
  `content_hash` with one `hash_method` per record (R/hashing.R:308–313),
  so a second hash "beside the old one" is never read; editing sidecars
  breaks receipt checksums (R/execution_state.R:406–413, :519); overwriting
  `content_hash` breaks pipdata's version-plus-hash pins. Step 4 needed a
  new design or a different choice; Andres chose to drop it (option A).
- Release rule from the same review: every machine that writes to a store
  must run stamp 0.1.1.9001 before the first obj-v2 write there; an older
  stamp re-creates versions of unchanged files. The Windows server's R and
  stamp versions are UNKNOWN.
