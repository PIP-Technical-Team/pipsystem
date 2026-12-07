---
schema: pip-handoff-v2
project: pipload
task: m2-offline-test-release
run: 20261206T222313Z-reader
status: completed
updated: 2026-12-06T22:35:29Z
owner: reader worker
repo: /Users/acastanedaa/Developer/pip/pipload
branch: feat/m2-stamp-adapter
head: 4ef0d90a974cb6ff0725da69373bde421dd04ad5
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md:57-67 (working blob 1329ab34887ef9b850e11b2107cfa9e60b5a6ef5)
next: Parent integrates and verifies actual writer captures and the independent V4 read.
---

# Read a named TEST release

## Summary

`pipload::pip_read_test_release(release, root)` reopens the approved TEST-only
member list by name and gives each saved member's exact value through Stamp.
No version selection, calculation, file writes, or release capture.

## Changes

All changes are uncommitted. No other package, remote tracking, or governing edits.
ClickUp was not updated because this assignment excludes tracking changes.

| File | Change | Working Git blob |
|---|---|---|
| `R/pip_read_test_release.R:20-139` | Require the canonical absolute option `pipload.test_release_root`, including when passing `root` explicitly; validate the fixed record and read exact member versions with context on failure. | `a077cfe746636ca7ee4c30ed186e20df1292f2c8` |
| `R/pip_read_test_release.R:140-186` | Check physical paths and only register an exact non-default root name in memory after the writer has prepared `.stamp`, `temp`, and `logs`. | same |
| `NAMESPACE:46` | Export the reader. | `d0bb173ab9d735834dd6db73674fa9c6461cb242` |
| `man/pip_read_test_release.Rd` | Reader help and existing store prerequisite. | `57cd73f52d88ef9e219405865b8a9a845dff5e41` |
| `tests/testthat/test-pip_read_test_release.R:1-130` | Two real synthetic Stamp releases, missing old version with newer version retained, unknown/non-TEST names, unchanged files and default alias, root and directory requirements, and invalid member fields. | `591873315e0f8f76f5ea8500ae2522626c36c32d` |

## Checks run

- `git status --porcelain=v1 --branch` and `git rev-parse` verified a clean
  registered `pipload` checkout at the revision above.
- Hub HEAD is `db9f04a9d80d1064ebda227ddba64b174bcc75a6`.
- Registered Stamp `ready_cran` HEAD is `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d`
  with reviewed existing worktree diff `e8db30f272ab349226190a20ab1eb9c1cc34749c`
  (`git diff --binary | git hash-object --stdin`). Inspected working source
  blobs: `R/IO_core.R` `b3fe4dc242b7661995f1fca074a5c0f6330bf77f`,
  `R/version_store.R` `4f558ace501508af7d98852d936ee06972c3bc8a`,
  `R/utils.R` `f54479022135968c4f69f3d508d1d9db42e6da53`.
- Matched the full SMB mount source from `.pip-storage-map.md:36` before
  each run. Used fresh HFS scratch images on that share and set R temporary
  paths inside each image. `sandbox-exec` denied `network*` for R and
  allowed writes only in the selected image and at `/dev/null`. No local
  fallback or real data. Some runs emitted the OpenMP startup `/tmp` warning.
- Before editing the reader, R 4.6.2 in `Rscript --vanilla` ran
  `testthat::test_dir("tests/testthat", filter = "^pip_read_test_release$",
  load_package = "installed", package = "pipload")`. All six tests reached
  their first reader call and failed as expected: `pip_read_test_release`
  was not exported by the existing `pipload` 1.0.0 (the prior verified
  dependency-only library, also used for `pipfun` 1.0.1).
- Final `R --vanilla CMD INSTALL --no-multiarch --library=<image-lib>` of the
  registered Stamp and pipload sources succeeded. In fresh
  `owner-focused.mmtaGkbr/run.sparseimage`, the same focused installed test
  passed **6 cases, 22 assertions**, zero failures, errors, warnings or skips
  from the tests (testthat 3.3.2). Synthetic old/new values were 1L and 2L;
  the older release also returned `list(mean = 1)` from a genuine modern
  Stamp save in the common-root catalog. The tests compared full records,
  paths, file contents, and times before and after reading. `tools::checkRd`
  parsed the help with no reported issues.
- Same final image and installed-package settings with
  `filter = "^pip_read-write$"`: **15 cases, 30 assertions**, no failures,
  errors, test warnings, or skips. `git diff --check` passed.
- A broader test run in the first image stopped after the mount disappeared.
  The first diagnostic was `cannot create dir ... reason 'Permission denied'`;
  the fixture paths subsequently gave `ENOENT`. No complete broader result.

## Gaps

- Actual provider captures and V4 fresh child integration belong to the
  parent. Windows and the full suite were not verified.
- Common-root catalog requirement for modern snapshots: Stamp
  `R/version_store.R:543-559`, `R/format_registry.R:500-518`, and
  `R/version_store.R:232-269` select the catalog belonging to the registered
  root. Modern versions saved against a separate nested catalog will not
  reopen through the common-root catalog. An ordinary relocated copy also
  changes Stamp's lookup key for modern versions (`R/version_store.R:22-24,244`).
  The reader does not change catalogs or pick another alias. The parent needs
  to preserve catalog identity in V4; neither broader alias routing nor
  general release portability was selected or implemented here.
- This is a read of a trusted, already prepared TEST store. It does not
  certify concurrent modifications, retention, or production behavior.
