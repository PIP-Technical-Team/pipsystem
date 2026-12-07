---
schema: pip-handoff-v2
project: stamp
task: m2-offline-test-release
run: 20261205T140151Z-parent
status: completed
updated: 2026-12-05T14:21:50Z
owner: Stamp exact parent reads
repo: /Users/acastanedaa/Developer/pub-Rpackages/stamp
branch: ready_cran
head: db1b29cd248a3a6cb737c71db176ae6bd76d2a1d
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md, local blob fe80eef229c7d478fce97af7d2bf4a80a256a124
next: Parent runs the pipdata integration with this exact Stamp patch and scoped TEST option.
---

# Stamp exact cross-folder inputs

## Summary

An explicit absolute execution parent can use its own registered alias if the caller scopes `options(stamp.execution_input_root = root)` to an existing absolute folder. Stamp checks the physical roots and the files it reads. It validates the named retained version and its ancestors, not the current input. No new arguments, default changes, or PIP logic in Stamp. PIP code and integration are owned by the parent.

## Changes

- `R/execution_state.R:55-184,278-302,421-538,563-598,629-661`: parent-only alias resolution, physical containment, exact-pin and recursive proof validation. The consuming receipt still requires its recorded checksum and exact bindings. External snapshot integrity does not certify the producer's current execution receipt or status.
- `R/rebuild.R:778-814,899-966,1011-1046`: the graph sees the declared input identity; the rebuild keeps an external pin unchanged, even if a newer producer version appears after planning.
- `R/IO_core.R:1464-1475`: request-aware save rechecks the external pin and recursive dependencies before the output write.
- `tests/testthat/test-m2-rebuild.R:136-267`: three separate stores, historical value, newer decoy, read-only source and intermediate stores, recursive reopen, missing pin or checksum, damaged receipt, and physical path escapes.
- Uncommitted patch against the full Stamp HEAD above: `git diff --binary | git hash-object --stdin` = `06d41c4c4e4c74434ccf4c425cf6adb6262c5940`. `git diff --check` passed. No commits.

## Checks run

- `git status --porcelain=v1 --branch`, `git rev-parse HEAD`, and `git diff --check` in Stamp verified the clean registered checkout at the full revision above (`tools/pipsys/packages.csv:3`).
- `mount -t smbfs` matched `/Volumes/kilo_temp` to the temporary share in `.pip-storage-map.md:36`.
- Hub `main` `db9f04a9d80d1064ebda227ddba64b174bcc75a6`; previous report `2026-12-04-m2-build-and-reopen-an-offline-test-release-4.md:17-20`; current approval report `2026-12-05-m2-build-and-reopen-an-offline-test-release.md:5-8`.
- Red: R 4.6.2, `testthat::test_local('.', filter = '^m2-rebuild$')` under the sandbox on the fresh HFS image in the approved share; 494 passes, 1 expected error, no test warnings, failures or skips. Error: `Artifact path escapes alias root.` at the new case's missing exact pin check (`test-m2-rebuild.R:161`). The input fixture had already saved two distinct byte-checked legacy versions. Direct SMB run was stopped after timeout and is not used as test evidence.
- Green source check (`bgp_2468feceb0018lqtV2PscFki3C`): same test filter on the final patch, 531 passing expectations, 0 failures, errors, warnings or skips. A report-only row filter errored after it printed the test totals.
- `R --vanilla CMD INSTALL --library=<scratch library> <registered Stamp>`: `* DONE (stamp)`, installed 0.1.1 under the sandbox. Test backing file: `/Volumes/kilo_temp/stamp-cross-folder-20261205T140151Z/tests.sparseimage`, mounted as `/Volumes/stamp-cross-folder-140151`. The final test children used `sandbox-exec` with `(deny network*)`, `(deny file-write*)`, and write exceptions only for that HFS mount and `/dev/null`; a repository write probe returned FALSE and a loopback connection probe returned `Operation not permitted`.
- Green installed check (`bgp_246925c2a001U2CvmzxAQTM7OO`): `testthat::test_dir('tests/testthat', package = 'stamp', load_package = 'installed', filter = '^m2-(rebuild|state|metadata)$')` loaded the fresh Stamp at `/Volumes/stamp-cross-folder-140151/library/stamp`. Exited successfully: 123 cases, 1,571 passing expectations, 0 failures, errors, test warnings or skips. The two new cases passed 29 and 11 expectations. The runtime printed a separate OpenMP diagnostic because its `/tmp` write was denied.

## Gaps

- The existing default `store_file_hash = FALSE` (`R/aaa.R:212`) means a legacy save only qualifies for exact certification if it was made with a saved byte checksum (`R/IO_core.R:463-468`); that requirement remains. Parent informed.
- The entire Stamp suite was attempted but stopped without totals at the existing I/O test section; no whole-suite pass or product failure inferred. Windows, pipeline acceptance, and real data are not part of this Stamp check. No governing files, external tracking or other package sources edited. Scratch contains only the disposable installed package and synthetic work; remove the image after the parent no longer needs its evidence.
