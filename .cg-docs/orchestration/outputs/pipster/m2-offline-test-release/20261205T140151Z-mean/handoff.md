---
schema: pip-handoff-v2
project: pipster
task: m2-offline-test-release
run: 20261205T140151Z-mean
status: partial
updated: 2026-12-05T15:53:18Z
owner: pipster calculation worker
repo: /Users/acastanedaa/Developer/pip/pipster
branch: PROD
head: 828064e406e07e711c34d2ba725746e367d35f9b
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md (working blob fe80eef229c7d478fce97af7d2bf4a80a256a124, Phase 2 step 2)
next: Root installs the final identified source in approved scratch when available, reruns the focused test, then verifies the pipeline save separately.
---

# Independent V3 weighted mean

## Summary

The registered checkout matches `tools/pipsys/packages.csv:6`. The package
has no root `AGENTS.md`; hub instructions and R skills apply. The existing
exports in `pipster/NAMESPACE:3-13` are for type handling and grouped-data
estimates. `pipster/R/pipgd_dist.R:149-152` describes an input mean, not a
calculation for individual observations. The existing tests were inspected.

The new call is `pipster::pipmd_mean(welfare, weight)`, with a
function-specific result `list(mean = ...)`. It calls `collapse::fmean()`
with `na.rm = FALSE` and does not read, write, or save data. Invalid input
raises an error. `SYSTEM_DESIGN.md:164-166,305` permits this independent
calculation without resolving Open result schemas.

## Changes

- `R/pipmd_mean.R`, `NAMESPACE`, `man/pipmd_mean.Rd`, and
  `tests/testthat/test-pipmd_mean.R` only. No files staged or committed.
- Final file blobs from `git hash-object`, against the full HEAD above:
  `4406fa2ff43f257a71d518d793e33726bedd0a28` (R),
  `069efd01f1cbc439385b48a30ff19a775c40fa87` (export),
  `4d1ee91a745cae3ba1f58612f1744481c6aa5b54` (help),
  `28f70639f694e6421b1dcd2120b034477512d84a` (test).

## Checks run

- PASS: `git rev-parse --show-toplevel HEAD` and
  `git --no-optional-locks status --short --branch` report the registered
  package, exact HEAD above, and clean `PROD`.
- PASS: hub `main` at `db9f04a9d80d1064ebda227ddba64b174bcc75a6`;
  `git hash-object` reports the exact working plan blob above.
- FAIL (unchanged baseline): confined `testthat::test_local()` with
  `set.seed(123)` reported two existing grouped-data errors, at
  `tests/testthat/test-pipgd_lorenz.R:9,21`, both `unused arguments` in
  `wbpip:::check_curve_validity_lq()`. This does not block the independent
  calculation, which does not use that helper.
- PASS: `mount -t smbfs` matched the approved share. A scratch write
  succeeded and a write outside scratch failed in confined R; confined
  `nc -nv -w 1 127.0.0.1 9` reported `Operation not permitted`.
- macOS arm64, R 4.6.2, `collapse` 2.1.6 and `testthat` 3.3.2 from the
  framework R library, `wbpip` 0.1.4 from the existing project R library
  `~/Library/Application Support/pipsystem/R/arm64/4.6/dev`. The separate
  `/Volumes/kilo_temp/pipster-mean-20261205T140151Z` run folder held the
  temporary R files and test library. `sandbox-exec` denied network and
  file writes except under that folder and to `/dev/null`. No image was
  mounted, and no other repository or tracking service was written.
- Expected RED: both cases in `testthat::test_local(filter="^pipmd_mean$")`
  failed because `pipmd_mean` was not exported, before implementation.
- PASS: the initial clean install and fresh installed test returned exactly
  `list(mean = 6)` from `c(2, 8)` and `c(1, 2)`; 12 expectations passed.
  At this checkpoint `R/pipmd_mean.R` had blob
  `de53e0e6083629f102a2c0debcbdb6b84b5d65bb`. The commands were
  `R --vanilla CMD INSTALL --no-byte-compile --library=<run>/library <pipster>`
  and `Rscript --vanilla` with `testthat::test_dir(package="pipster",
  load_package="installed", filter="^pipmd_mean$")`. The child confirmed
  it loaded `pipster` 0.0.0.9002 from `<run>/library/pipster` and found the
  installed help entry.
  The full installed suite on that initial calculation reported 13 cases,
  37 passes, the same two baseline errors and no failed assertions, test
  warnings, or skips. The OpenMP scratch diagnostic was not a test warning.
- Review caught a silent wrong result: supplying two `bit64` vectors for
  the fixture returned `0`. The function now requires unclassed numeric
  vectors; tests cover rejection in both arguments without adding `bit64`
  to package dependencies. Before the fix these two checks failed; after
  it the final `testthat::test_local(filter="^pipmd_mean$")` passed 2 cases,
  14 expectations, and zero failures, errors, warnings, or skips.
- FAIL (final install attempt): the same `R CMD INSTALL` timed out at
  `** help`. A confined `mkdir` for a fresh library returned `Operation
  timed out`. On recheck `mount -t smbfs` listed no approved share, and
  the run library and temp paths were absent. No alternate scratch was used.
- PASS: final `git diff --check`. `git status --short --branch --untracked-files=all`
  shows only the four package files listed above; branch and HEAD did not change.

## Gaps

- Pipeline save, release membership, and exact reopen are outside this
  worker's scope. No Open estimate schema, missing-data policy, or history
  decision is made here.
- NOT RUN: final fresh-process installed check after the class-validation
  fix; approved scratch disappeared. Windows verification NOT RUN, no
  verified executor. The first installed pass is not final-source evidence.
