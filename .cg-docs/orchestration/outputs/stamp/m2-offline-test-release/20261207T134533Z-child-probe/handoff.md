---
schema: pip-handoff-v2
project: stamp
task: m2-offline-test-release
run: 20261207T134533Z-child-probe
status: completed
updated: 2026-12-07T14:11:45Z
owner: Stamp confined child-process diagnosis
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: ready_cran
head: db1b29cd248a3a6cb737c71db176ae6bd76d2a1d
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md
next: Parent applies the same bounded launcher to any later Stamp revision and retains this result for the verified worker snapshot only.
---

# Stamp offline child-process diagnosis

## Summary

Reproduced the Dec 6 child-process stall without loading Stamp. `callr` stalls in the startup path that first loads a temporary copy of its process communication library. In the same sandbox, `CALLR_NO_TEMP_DLLS=true` selects the installed copy and both forms of `callr` finish. With that setting, the full suite passed on macOS for the exact relocated-read worker snapshot: 406 cases and 4,292 passing expectations, including all 13 `audit-io` cases. No Stamp code or test changes were made by this worker. The lower-level reason the temporary copy stalls is unknown.

## Changes

No package changes or commits. This handoff is the only local write.

## Checks run

- Registered checkout verified (`tools/pipsys/packages.csv:3`): `git --no-optional-locks status --short --branch` and `git rev-parse --show-toplevel HEAD` matched the branch and full SHA above. Other worker's tracked and untracked changes are out of scope; source references use committed files only. Coordination checkout: `db9f04a9d80d1064ebda227ddba64b174bcc75a6`.
- `mount -t smbfs` matched the full server and subfolder from `.pip-storage-map.md:36` to `/Volumes/kilo_temp` in this session.
- New private image backing file: `/Volumes/kilo_temp/stamp-child-20261207T134533Z.Eq3OsAZi/child.sparseimage`; `hdiutil attach -nobrowse` reported `/dev/disk14s1` at `/Volumes/stamp-child-07-a6bd`. No previous run inputs or images were used.
- `preflight.pl` under `sandbox-exec -f offline.sb` returned `Operation not permitted` for the loopback connect and a write-open (without truncation) on the external backing file; `probe.R preflight` made an in-image marker and checked that R's `tempdir()` stayed in the image. R 4.6.2; framework `callr` 3.7.6, `processx` 3.9.0, `ps` 1.9.3 and `testthat` 3.3.2.
- Base `system2()` launches exited 0 and saved integer 1 in the image: `Rscript --vanilla child.R <marker>` (0.81 s) and `R --vanilla --slave -f child.R --args <marker>` (0.81 s). These mirror the launch flags at the pinned Stamp `tests/testthat/test-m2-rebuild.R:710-712` and `tests/testthat/test-audit-state-schema.R:235-238`, not their tests.
- Default `callr::r_bg(function() 1L)` and the audit form (`libpath=.libPaths(), user_profile=FALSE, system_profile=FALSE`, pinned `tests/testthat/test-audit-io.R:153-170,194-226`) both launched and were still alive after a six-second wait; both were killed and confirmed stopped. The audit probe had not executed its first in-image marker. Using output files or `poll_connection=FALSE` also stalled. Raw `processx::process$new` with pipes or files passed. `--vanilla` and `--no-init-file` each passed; `--no-site-file` or `--no-environ` alone did not.
- `probe.R inspect` printed the installed callr `make_profiles()`, `common_hook()`, `default_load_hook()` and `load_client_lib()` functions. Even with both profile arguments false, callr generates and runs its own user profile hook. `load_client_lib()` first tries the temporary shared library with `dyn.load()` by default; `CALLR_NO_TEMP_DLLS=true` uses the installed `processx` client directly. With this one setting and the audit flags unchanged, `probe.R callr-audit` and `probe.R callr-sync` each saved integer 1 and returned it within 3.3 seconds. The same sandbox policy stayed in effect.
- First full baseline install attempt (`bgp_250ca86de001cLHizrk3SklEoP`) did not run tests: `R CMD INSTALL` reported `secretbase`, `nanoparquet` and `qs2` not installed on the selected framework-only library path. No dependency fetch was attempted.
- With installed dependencies available read-only, the committed baseline attempt cleared `audit-io` and stopped at its 105-second overall limit (`bgp_250cc65c5001Uk4H6Jl5Rg45EI`). The exact worker snapshot installed successfully (`bgp_250ce4e0b001lnL9KdqXSogCEZ`) and advanced through `audit-io`, `audit-state-schema` and `audit-versions` to `data-table-keys` before its 150-second limit (`final.p8OXzMo8/suite.log:263-633`). Both were incomplete; no failure or pass inferred for either attempt. An attempted restage refused a changed tracked diff `e19c4226345c012508dc59ce109a67b4452cf663` (`bgp_250d1620d001SdED7FMXRxVou5`) before installing or running tests.
- Full suite **PASS**, process exited before the 420-second limit (`bgp_250d1feee001oO6rX3aj4Bwo8V`). Installed Stamp 0.1.1 from the independently staged worker snapshot, `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d` plus tracked diff `c6cdaebefb051bfa8d8e95db2c103b62f0d59a52` plus test blob `9318e526c477b44f38e5c481c01a671a1860a8ec`; hashes verified before and after staging. No test filter. `final.p8OXzMo8/suite-long.log:1067-1073`: 406 cases, 4,292 passing expectations, zero failures, errors, test warnings or skips, and 13 `audit-io` cases. The 24 expectations in `snapshot-copy` passed (`suite-long.log:1015`). Per-case rows are in `final.p8OXzMo8/suite-counts.csv`. OpenMP printed a separate runtime diagnostic about `/tmp`; the sandbox was not changed. Dependency versions include `secretbase` 1.3.1, `nanoparquet` 0.5.2, `qs2` 0.4.0, `filelock` 1.0.3 and `fst` 0.9.8.

### Exact launcher

The following was run from `/Volumes/stamp-child-07-a6bd`; it uses files inside the new image. `watch.pl` caps the entire probe at 16 seconds. The R probe caps its child wait at 6 seconds and kills a child that reaches the limit. The full-suite launcher uses the same sandbox, with a 105-second enclosing limit. The environment is reset so the parent and children use the test image rather than personal startup files or local temporary directories.

```sh
image=/Volumes/stamp-child-07-a6bd
/usr/bin/env -i PATH=/usr/bin:/bin:/usr/local/bin HOME="$image/home" \
  TMPDIR="$image/tmp" TMP="$image/tmp" TEMP="$image/tmp" \
  STAMP_CHILD_ROOT="$image" R_LIBS_USER=NULL R_LIBS_SITE=NULL LC_ALL=C \
  CALLR_NO_TEMP_DLLS=true /usr/bin/perl "$image/watch.pl" 16 \
  /usr/bin/sandbox-exec -f "$image/offline.sb" \
  /usr/local/bin/Rscript --vanilla "$image/probe.R" callr-audit
```

`offline.sb` has `(deny network*)`, `(deny file-write*)`, and a write exception for this image mount and `/dev/null`. The same `env -i` command without `CALLR_NO_TEMP_DLLS=true` reproduces the stall. `callr-sync` invokes the synchronous audit launch with the same profile and library flags. The setting does not edit package code, bypass the generated user startup hook, change child arguments, or relax either sandbox rule.

The exact baseline suite launch, from the same image mount:

```sh
image=/Volumes/stamp-child-07-a6bd
backing=/Volumes/kilo_temp/stamp-child-20261207T134533Z.Eq3OsAZi/child.sparseimage
/usr/bin/env -i PATH=/usr/bin:/bin:/usr/local/bin HOME="$image/home" \
  TMPDIR="$image/tmp" TMP="$image/tmp" TEMP="$image/tmp" STAMP_CHILD_ROOT="$image" \
  'STAMP_CHILD_DEPS=/Users/acastanedaa/Library/Application Support/pipsystem/R/arm64/4.6/dev' \
  STAMP_CHILD_USER_DEPS=/Users/acastanedaa/Library/R/arm64/4.6/library \
  R_LIBS_USER=NULL R_LIBS_SITE=NULL LC_ALL=C CALLR_NO_TEMP_DLLS=true \
  /usr/bin/perl "$image/watch.pl" 105 /usr/bin/sandbox-exec -f "$image/offline.sb" \
  /usr/bin/perl "$image/preflight.pl" "$backing" /bin/zsh "$image/run-suite.sh"
```

`run-suite.sh` archives `DESCRIPTION LICENSE NAMESPACE R man tests` at the full Stamp commit above, extracts under `$image/source`, installs Stamp with `/usr/local/bin/R --vanilla CMD INSTALL --library="$image/library" "$image/source"` and runs `/usr/local/bin/Rscript --vanilla "$image/suite.R"`. `R_LIBS` puts the fresh image library first, ahead of the verified project and ordinary user libraries (read-only). `suite.R` requires that installed Stamp path and calls `testthat::test_dir(file.path(root, "source", "tests", "testthat"), package = "stamp", load_package = "installed", reporter = "summary", stop_on_failure = FALSE, stop_on_warning = FALSE)` with no filter, then writes per-case totals and exits nonzero on failed assertions or errors.

For the worker snapshot install, `run-suite.sh final` additionally copies the verified tracked changes and the exact new test blob into `final.p8OXzMo8/source`; there is no checkout edit. The completed run reused that own, freshly verified install and started a new R process with a new R temporary directory; no prior test data were reused. Exact successful launcher from the image mount:

```sh
/usr/bin/env -i PATH=/usr/bin:/bin:/usr/local/bin \
  HOME=/Volumes/stamp-child-07-a6bd/home TMPDIR=/Volumes/stamp-child-07-a6bd/tmp \
  TMP=/Volumes/stamp-child-07-a6bd/tmp TEMP=/Volumes/stamp-child-07-a6bd/tmp \
  STAMP_CHILD_ROOT=/Volumes/stamp-child-07-a6bd \
  STAMP_RUN_ROOT=/Volumes/stamp-child-07-a6bd/final.p8OXzMo8 \
  'R_LIBS=/Volumes/stamp-child-07-a6bd/final.p8OXzMo8/library:/Users/acastanedaa/Library/Application Support/pipsystem/R/arm64/4.6/dev:/Users/acastanedaa/Library/R/arm64/4.6/library' \
  R_LIBS_USER=NULL R_LIBS_SITE=NULL LC_ALL=C CALLR_NO_TEMP_DLLS=true \
  /usr/bin/perl /Volumes/stamp-child-07-a6bd/watch.pl 420 \
  /usr/bin/sandbox-exec -f /Volumes/stamp-child-07-a6bd/offline.sb \
  /usr/bin/perl /Volumes/stamp-child-07-a6bd/preflight.pl \
  /Volumes/kilo_temp/stamp-child-20261207T134533Z.Eq3OsAZi/child.sparseimage \
  /bin/zsh -c '/usr/local/bin/Rscript --vanilla /Volumes/stamp-child-07-a6bd/suite.R > /Volumes/stamp-child-07-a6bd/final.p8OXzMo8/suite-long.log 2>&1 || code=$?; exit ${code:-0}'
```

## Gaps

- The pass does not cover the later tracked diff or Windows. No Windows executor is established. Exact operating system or dynamic loader reason for the temporary client stall is unknown.
- The image is no longer mounted at the tested path. The exact backing image still appeared attached at `/dev/disk14` after a bounded normal detach attempt; no forced detach was attempted. Keep the backing file for the logs until the parent accepts the evidence.
