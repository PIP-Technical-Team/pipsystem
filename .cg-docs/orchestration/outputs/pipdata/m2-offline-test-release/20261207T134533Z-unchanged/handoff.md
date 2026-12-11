---
schema: pip-handoff-v2
project: pipdata
task: m2-offline-test-release
run: 20261207T134533Z-unchanged
status: completed
updated: 2026-12-07T14:26:28Z
owner: Independent V5 no-change replay
repo: /Users/acastanedaa/Developer/pip/pipdata
branch: fix/m2-cpi-admission-checkpoint
head: ca2e210faab2e578bc2bae244ff628a12f4355a9
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md:69-81
next: Coordinator can cite this result for the unchanged V5 case only.
---

# V5 unchanged replay

## Summary

**PASS on macOS, Phase 3 V5 no-change case only.** Built synthetic TEST release A (`20261207_2017_01_03_TEST`) from the existing fixture, closed the original image, and replayed the same adjustment and mean request with no force on a physical copy. The replay ran neither calculation. All 12 release members had the same version IDs, saved checksums, parent links and values. The original image stayed detached and byte-identical during the replay.

## Changes

Only this handoff and the temporary `run.sh`, `replay.R` and generated evidence in `/Volumes/kilo_temp/m2-offline-unchanged-20261207T134533Z` on the approved SMB share. No package, test, plan or governing edits, commits, publication or remote tracking. Keep the temporary folder until the coordinator has captured the result; it contains synthetic data only and can be removed after the evidence is no longer needed.

## Checks run

### Source and runtime

- `git rev-parse`, `git branch --show-current` and `git status --short` confirmed the registered paths in `tools/pipsys/packages.csv:2-9`. Hub `main` was `db9f04a9d80d1064ebda227ddba64b174bcc75a6` before and after. Exact plan blob `1329ab34887ef9b850e11b2107cfa9e60b5a6ef5` was unchanged. Dec 6 report `2026-12-06-m2-build-and-reopen-an-offline-test-release-2.md:12-16` is prior evidence, not a source of data for this run.
- Exact launch: `/bin/zsh /Volumes/kilo_temp/m2-offline-unchanged-20261207T134533Z/run.sh c`; exit 0 (`bgp_250e2cb6f001Rerg0uwleL17Ku`). Evidence below refers to `attempt-c.log` in that folder. `run.sh` SHA-256 `3bccd07c4d4e5de702e905ceb01d6954457fadabd3b2f5cac41a2ea5e84fa7e6`; `replay.R` SHA-256 `cc122fa5251b03afaa6fe25d9bd181371324ea8d7f6f9d4923c429a094d1b94d` (log lines 1-8).
- `Rscript --vanilla`, R `4.6.2`, separate build and replay processes (PIDs 47817 and 48069). Both loaded the seven packages below from `/Volumes/pip-v5-unchanged-134533z-c/library/<package>` (log lines 120-129, 234-243). `R CMD INSTALL` used local source archives; the launcher compared each archived file's Git blob hash with registered working source before install. The archive checksums identify the exact source including approved local edits. DLW `0.2.0` came from the established read-only user library; the existing fixture replaced its transport only.

| Package | Branch and full HEAD | Installed version | Source archive SHA-256 |
|---|---|---|---|
| pipdata | `fix/m2-cpi-admission-checkpoint` `ca2e210faab2e578bc2bae244ff628a12f4355a9` plus local edits | `1.0.0` | `7d25eb8cb096886e009ff04aaeb67121af1d06ab5463c2bdbebeb9d8e423c5b0` |
| Stamp | `ready_cran` `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d` plus local edits | `0.1.1` | `d2c2713be714cff2d8c8531a836452d13e22ddb8035fdd44e9f393752faa99d8` |
| pipload | `feat/m2-stamp-adapter` `4ef0d90a974cb6ff0725da69373bde421dd04ad5` plus local edits | `1.0.0` | `d724df9cdf5508f20fc50db1d875d4195c77b9b00e70f609c741ff20c65222d4` |
| pipster | `PROD` `828064e406e07e711c34d2ba725746e367d35f9b` plus local edits | `0.0.0.9002` | `3533374df612713deb7e8e87771a2786ef3eede3205e923d39f547bc9cc4697d` |
| pipaux | `fix/m2-aux-validator-checkpoint` `456cdd4bbb038f5df342754db1118b0d6c6ff3ee` | `0.3.0` | `18105cb3060e1ce69e9c81f6157e1bdb4a9a973ac8901af8c13f220470ec71e5` |
| pipfun | `PROD` `7d534516a8c17c33d537681610eccd4c29211762` | `1.0.1` | `9d3a9d959d9f753de33e8b62ea9fd6ed6a1d7ee72ccbabfc6391d36959cfe8a6` |
| wbpip | `PROD` `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` | `0.1.4` | `9d9f7d8b413fed8b17b73dd0e01c8aa97f4bdf3d48dc57e68906096c827d9781` |

### Count and exact readback

- The existing `test_release_build()` runs public acquisition, validation and clean, then submits both package-owned recipes through `pd_run_pipeline` with `recipes$test_release` for the new name (`pipdata/tests/testthat/helper-test-release.R:1-75`, `helper-one-survey-upstream-acceptance.R:355-439,495-530`). The temporary wrapper saved that exact request and forwarded it unchanged. On replay it removed only the optional registration field: registration of an existing name stops before Stamp plans (`pipdata/R/dependency_execution.R:65-76`, `R/pd_register_test_release.R:28-32`). The release context, both recipes and all their input pins stayed unchanged. `pd_run_pipeline` defaults to no force and requires incremental execution on this route (`R/pd_run_pipeline.R:460-481`).
- The observer wrapped the callback that the real `stamp::st_rebuild` received (`pipdata/R/dependency_execution.R:107-119,151-160`); it recorded the artifact path, called the original callback, and returned the original result. It did not alter the locked recipe, its fingerprints or the planner. Build A fired both paths. In the fresh replay process the same observer first counted one real executor callback in a separate in-image control and read its saved value `1`; then it cleared only its call list. Named reads of A on the original and on the copy before and after replay invoked zero callbacks and did not submit a rebuild. Log lines 216-223 and 244-262.

| Survey `ZXA_2012_SYNPHASE_INC_GPWG` step | Build calls expected / observed | Replay calls expected / observed | Original and replay version | Original and replay value |
|---|---:|---:|---|---|
| Price adjustment | 1 / 1 | 0 / 0 | `50d40fb75289fb51` | `welfare_2017 = (2, 8)`; weights `(1, 2)` |
| Weighted mean | 1 / 1 | 0 / 0 | `81db474e9db4eeae` | `6` |

- Both replay outputs were `skipped/current`, `attempted = FALSE`. Their request IDs, success receipt IDs, latest and retained versions were equal before and after as applicable. All 12 release member records and values matched the original named read; the copy store file list and file checksums, including its catalogs and release record, did not change. Input and intermediate version IDs were `dlw c9f4d15bdc4375ac`, `cpi 9a2720a3b127465e`, `ppp fa5326af61208b4f`, `pfw c4e8f7456db2a14b`, `country_list 6afd090ebd904652`, `pop 6694c9639252869b`, `gdp 1839fe4fcf9ab3d8`, `pce 9fbc9b4aba2e037a`, `clean 66720501ac66fba4`, `metadata d156e99f0caf2d87` (log lines 218-223 and 251-262).

### Isolation and trial issues

- `mount -t smbfs` matched the whole private address in `.pip-storage-map.md:36` to `/Volumes/kilo_temp`. The launcher created `baseline-c.sparseimage`, mounted at `/Volumes/pip-v5-unchanged-134533z-c`, and left it detached from the end of build through the end of the test. `dd` copied 65,015,808 bytes after detach; `cmp` found equal bytes and the filesystem reported different file IDs. The launcher checked `hdiutil info`: only `unchanged-c.sparseimage` mounted at the exact same absolute path during replay; the original backing image was not attached. R resolved the aliases, named store and both output paths into the mounted copy. The launcher did not rewrite any paths, version pins or catalogs. Original SHA-256 before copying and after the copy was detached: `256b29828ce126964996a80556989e47857e328776e166c50b81dab612215f8e` (log lines 224-233, 263-264). No assigned image remained attached at final `hdiutil info`.
- Both processes and installs ran under `sandbox-exec` with a clean environment and `CALLR_NO_TEMP_DLLS=true`. Policy denied network, reads of the SMB mount (including the original backing file), and writes outside the mounted image except the discard device `/dev/null`. A preflight verified socket denial, original read-open denial, outside write-open denial (no truncation), and in-image file creation before build and replay (log lines 8 and 232). No earlier store, live DLW download, or local fallback was used.
- Attempt a **FAIL before recipe execution**: `LC_ALL=C` led to `readLines` invalid input and a YAML scanner error at line 292 of `recode_spec.yml` (`attempt-a.log:232-240`). Attempt b **FAIL before replay**: UTF-8 resolved that error; build reached the fixture's final parent check but `expect_setequal` rejected its `info = id` argument (`attempt-b.log`, final error). Both trial images were detached and not used again. Attempt c used a new image. Its temporary fixture environment passed the same actual and expected operands to `testthat::expect_setequal`, dropping only the unsupported diagnostic label. No test assertion or package file was changed by this worker.

## Gaps

- **NOT RUN:** used/unused CPI changes, two-survey Phase 4, Windows, and full regression suites. This is one V5 case, not a full V5 or Phase 3 pass. It does not select or validate any row-change policy.
- The unchanged replay covered the two recipes that the named release submitted to Stamp. Acquisition, validation and clean ran only while building the fresh baseline; the clean and paired metadata pins and values were compared, but no claim is made about an unchanged replay of the separate upstream workflow. The original was reopened by name before detach, not remounted after replay; its whole-image checksum establishes that its bytes stayed unchanged.
- OpenMP printed a denied `/tmp` operation warning during installation and startup; the confined runs still exited successfully. The result applies to the working-source archives above, not to later root changes or to a different mount path.
