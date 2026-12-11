---
schema: pip-handoff-v2
project: stamp
task: m2-offline-test-release
run: 20261207T134533Z-relocated-read
status: completed
updated: 2026-12-07T13:58:00Z
owner: Stamp relocated-read worker
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: ready_cran
head: db1b29cd248a3a6cb737c71db176ae6bd76d2a1d
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md (hub db9f04a9d80d1064ebda227ddba64b174bcc75a6)
next: Parent integrates the captured file hash and runs the exact TEST reopen checks in pipdata and pipload.
---

# Exact reads from relocated Stamp snapshots

## Summary
The ordinary loader validates modern sidecars against the source catalog. The new opt-in `st_load_version(..., alias = alias, snapshot_file_hash = expected)` permits an exact RDS or QS2 read from a trusted, unchanged physical copy. It requires the existing `stamp.execution_input_root` option. It checks the artifact and sidecar locations, then checks the artifact bytes before reading any saved object. It does not try another version, write to storage, or attest the sidecar, catalog, lineage, or rebuild proof (`R/version_store.R:536-669`).

The writer and reader use Stamp's existing 16-character lowercase SipHash-1-3 file checksum (`R/hashing.R:329-353`). At the original store, the writer can capture it from `st_read_sidecar(path, alias = alias, version_id = id)$file_hash` when Stamp recorded it (`R/IO_core.R:448-468`). Otherwise the same underlying calculation is `stamp:::st_hash_file()` on the exact snapshot's `artifact` file. No new dependency or export.

## Changes
- `R/version_store.R:470-669`: added the named opt-in after `alias`; reuses the native readers and common object/key restoration. The default branch still validates modern sidecars and applies the existing `verify_on_load` warning behavior.
- `tests/testthat/test-snapshot-copy.R:1-92`: generated old and newer saved versions, copied the store, verified exact old contents and key, and checked wrong checksum, missing original, unsupported saved format, sidecar containment, no writes, and unchanged default behavior.
- `man/st_load_version.Rd:6-69` and `NEWS.md:7-9`: described the scope and limits.
- Final tracked diff hash `c6cdaebefb051bfa8d8e95db2c103b62f0d59a52`; new untracked test blob `9318e526c477b44f38e5c481c01a671a1860a8ec`. No commits, Git swaps, or remote actions.

## Checks run
- Git: `git status --short --branch`, `git rev-parse HEAD` and `git diff --binary HEAD | git hash-object --stdin` verified branch, HEAD and initial dirty patch `e8db30f272ab349226190a20ab1eb9c1cc34749c`. Read-only reconstruction of the initial diff from the final diff, excluding the new hunks and files, produced the same hash. Final `git diff --check` passed.
- Storage: `mount -t smbfs` matched the complete `.pip-storage-map.md:36` address to `/Volumes/kilo_temp`. `hdiutil create` and `attach` put a fresh HFS image at `/Volumes/kilo_temp/m2-stamp-relocated-read-20261207T134533Z/tests.sparseimage`, mounted as `/Volumes/stamp-copy-134533`. `sandbox-exec` used `(deny network*)`, `(deny file-write*)`, and write exceptions only for that mount and `/dev/null`. R's home and temporary directory were inside scratch. The image was detached via `hdiutil detach /dev/disk13`. No historical fixtures or production data were used.
- Test-first: `Rscript --vanilla` with `testthat::test_local(filter = "^snapshot-copy$", reporter = "summary")` on the fresh image reproduced `Unknown exact version` before the loader edit. The first post-edit run passed 19 expectations. The combined source regression command later reached its shell timeout before reporting totals; replaced by the installed checks below.
- Final install: `R --vanilla CMD INSTALL --library=/Volumes/stamp-copy-134533/library .` from the registered checkout returned `DONE (stamp)`. Fresh macOS R 4.6.2 children loaded Stamp 0.1.1 from `/Volumes/stamp-copy-134533/library/stamp` and used `testthat::test_dir("tests/testthat", package = "stamp", load_package = "installed", filter = ..., reporter = "silent")`. PASS: snapshot-copy 24, audit-versions 161, sidecar-verify 8, m2-metadata 734, m2-state 306, m2-rebuild 539; total 1,772 expectations, zero test failures, errors, warnings or skips. The R process printed a separate OpenMP `/tmp` warning with the sandbox active.
- Help: `roxygen2::roc_proc_text(roxygen2::rd_roclet(), ...)` with Markdown enabled generated the same topic body as `man/st_load_version.Rd` (excluding source header). No repository-wide document generation or formatting.

## Gaps
Full package suite, Windows, and parent integration checks were not run by this worker. The expected checksum checks artifact bytes only. Callers must supply a trusted checksum and keep the copy, including metadata, unchanged during the read. No ClickUp action under the no-remote boundary; parent owns tracking and integration.
