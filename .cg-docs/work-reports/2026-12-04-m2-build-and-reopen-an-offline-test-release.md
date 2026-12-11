# Offline TEST release: Phase 1 resume

## Run 20261204T115655Z

Plan: `.cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md`. Status: blocked at step 1 after two runtime fix attempts. No phases completed, no accepted exceptions. `review:auto`; `deviate:auto` resolves to `autonomous`. The [prior report](2026-12-03-m2-build-and-reopen-an-offline-test-release.md) retains the initial inventory and checkpoint history.

### Source and runtime

| Checkout | Branch | Full HEAD | Final changes during this run |
|---|---|---|---|
| pipsystem | main | db9f04a9d80d1064ebda227ddba64b174bcc75a6 | Reports, handoffs, active state, and permitted plan frontmatter only |
| pipdata | fix/m2-cpi-admission-checkpoint | ca2e210faab2e578bc2bae244ff628a12f4355a9 | Exact DLW lookup and existing integration test extended |
| pipaux | fix/m2-aux-validator-checkpoint | 456cdd4bbb038f5df342754db1118b0d6c6ff3ee | None |
| pipload | feat/m2-stamp-adapter | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 | None |
| pipster | PROD | 828064e406e07e711c34d2ba725746e367d35f9b | None |
| stamp | ready_cran | db1b29cd248a3a6cb737c71db176ae6bd76d2a1d | None |
| pipfun | PROD | 7d534516a8c17c33d537681610eccd4c29211762 | None |
| wbpip | PROD | ae0d3937bc61b27fa4566e72a75c56e562ac7f88 | None |

- The data-quality reviewer read the local `dlw` source at `12faa058b521ef511073a7b21b1b1dd7993c9649`, uncommitted state not established in the root session. The installed `dlw` used in the harness was 0.2.0, recorded `RemoteSha` `b10f184ec68366fbb20f1a7c4454847dd33abe63`. Do not treat those sources as interchangeable or the synthetic fixture as live-writer proof.
- macOS R 4.6.2. Fresh local-source installs and resolved namespaces: Stamp 0.1.1, pipfun 1.0.1, pipload 1.0.0, pipaux 0.3.0, wbpip 0.1.4, pipster 0.0.0.9002, pipdata 1.0.0. The target namespaces in focused runs resolved under `/Volumes/m2-phase1-*/lib`; fresh-reader namespace comparison was not reached. No network dependency installation. The seven previously missing imports were found in the project R library (versions in prior report).
- Final pipdata `git diff --binary | git hash-object --stdin`: `28e72cb96e406e2df46f2adc245c3d40ba948db7`. File blobs in order: `R/inv_dlw_load.R` `e18b8cc6a6c02281a0c185cc39976deea288733a`, `tests/testthat/helper-one-survey-upstream-acceptance.R` `fb1ac03377ed39df4c8481a184f888adb265657e`, `tests/testthat/test-one-survey-upstream-acceptance.R` `657d6afdceda9e34c004abe4738365f5e1c85f12`. Git confirmed that `R/dependency_execution.R` did not retain the second attempt. The Colombia plan blob remained `53f7f4f53a9afb04ba40df15f964f257ac7b633e`.

### Execution evidence

| Phase | Check | macOS | Windows |
|---|---|---|---|
| 1 baseline | Local-source installation | PASS: clean R loaded installed namespaces from isolated library | NOT RUN: no verified executor |
| 1 baseline | pipaux L-aux fixture bodies | PASS: 3 cases, 88 assertions; fresh R with explicit child marker | NOT RUN |
| 1 baseline | pipdata standalone deflation guard tests | PASS: 12 cases, 36 assertions; no warnings, skips or errors | NOT RUN |
| 1 baseline | pipdata pipeline guard tests | FAIL as gate: 20 cases, 314 passing assertions, 14 warnings; result formatter exited nonzero | NOT RUN |
| 1 V1 | Public one-survey acquire, validate, clean, adjust and exact reopen | FAIL: clean passed after fix; standalone deflation stopped before fresh exact reopen and adjusted-value assertions | NOT RUN |
| 1 V2 | Distinct missing-weight input with no product changes | FAIL: required diagnostic matched; the subsequent public clean call changed master and release inventory versions and manifest files | NOT RUN |
| 2 independent | pipload exact artifact adapter | PASS: 45 cases, 965 assertions; no warnings, skips or errors | NOT RUN |
| 2 independent | Public recipe TEST-root guard, one synthetic artifact | PASS: unconfigured root rejected; configured root built one RDS and exact adapter returned `1L` | NOT RUN |
| 2 V3 | Saved weighted mean 6 | NOT RUN: Phase 1 gate failed | NOT RUN |
| 2 V4 | Named release read, missing-member case, zero calculation calls | NOT RUN: no accepted release | NOT RUN |
| 3 V5 | Three rerun cases and intact baseline | NOT RUN: no accepted Phase 2 baseline | NOT RUN |
| 4 V6 | Independent second survey | NOT RUN: one-survey gates failed | NOT RUN |
| All V7 | Comparable platform and verified reviews | NOT RUN: no clean phase gate; supplementary review only | NOT RUN |

Baseline commands used installed `testthat::test_dir` filters `^m2-stamp-cpi-ppp-pfw$`, `^pd-deflate-pipeline$`, `^pd-run-pipeline$` and `^m2-adapter-contracts$`. A combined test of the engine-authority file lacked its required fresh fixture parents; no acceptance result. The public recipe smoke check ran in fresh confined R with an initialized TEST root and exact saved version. An earlier independent `pipster` check passed four cases and 15 assertions; it does not measure the release mean.

Focused launcher: `/bin/bash <approved-run-folder>/build-and-run-phase1.sh <fresh-volume>`, with the confirmed share folder `m2-offline-test-release-20261204T115655Z`. It creates a fresh image on the approved share, denies R network operations and file writes outside the image and `/dev/null`, builds local package sources, and calls `Rscript --vanilla` with the installed-namespace test filter `^one-survey-upstream-acceptance$`. No previous survey store, cache, live download or production path was used. The four earlier opt-in upstream acceptance cases were skipped; none counts as a pass.

| Focused run | Result |
|---|---|
| `m2-phase1-red-01` | FAIL: 7 assertions reached; `inv_dlw_load()` looked for the uppercase artifact and stopped with `No version files found`. |
| `m2-phase1-fix-01` | FAIL: 8 assertions reached, including clean output identity after lowercasing only the storage lookup. The original ID and `latest_version_id` stay unchanged. Standalone deflation stopped with `Completed validation no longer contains whole surveys`. |
| `m2-phase1-fix-02` | FAIL: carrying the existing preliminary no-inventory behavior into the locked planner reached deflation, but checkpoint failed with `Checkpoint clean_data does not match its committed receipt.` Removed this unverified second runtime change; retained the checkpoint and removal guards. |
| `m2-phase1-v2-check` | FAIL: 18 passing assertions, one failed assertion, one error, 22 selection deprecation warnings. Missing-weight rejection and unchanged products directly after validation passed; the subsequent public clean call with the full inventory changed product state. Standalone deflation still failed at the removal check. |

The surfaced catalog pins moved from `81a27dbd91ed8659` to `33d626421bc132ec` for master and from `792ed71cc7cd54a8` to `41c845000446df84` for the release inventory. The fixture reported new manifest files too. These are synthetic TEST versions, not a completed release. The test checks adjusted welfare `2`, `8` and final weights `1`, `2`; those adjusted values, mean `6`, and all release calculation counts were not observed. No count is reported as zero.

### Decisions and Review

- Root: use the local dependency library and fresh confined installs after resolving the previous environment blocker. Keep the localized raw lookup correction because acquisition and validation reached real public clean output with the pinned version. Do not relax a guard as a substitute for valid provenance. Check V2 before V1 deflation so it can fail independently.
- Runtime worker: no available Windows executor identified in the project records. The Windows workstation guide is setup documentation, not current runtime proof.
- Public-path worker: standalone acquisition and validation avoid reentering the public release setup that fetches remote metadata (`pipfun/R/working_release.R:79-119`; `pipdata/R/pipdata_dlw_process.R:681-685`). The worker recommended seeded local diagnostic inventory and real product calls. Reader worker: the exact adapter is not a name-only release reader. Test worker: see its [handoff](../orchestration/outputs/pipdata/m2-offline-test-release/20261204T115655Z-one-survey/handoff.md) for fixture boundaries and test-first decisions.
- Code review was supplementary and read-only. The data-quality reviewer found no issue introduced by the lookup correction on the validated lowercase Stamp path. It reported pre-existing P0 candidates: validation reads raw data and resolves latest info separately (`pipdata_validate_gmd.R:593-605`); direct `process_data()` accepts the eligibility check then calls a loader that can accept a null pin (`pd_process_data.R:264-274,390-412`). The root confirmed these source paths. Neither risk was reproduced here or marked fixed. P1 candidate: the local live DLW source uses `pins::pin_write`, which this approved synthetic download does not exercise. No live validation attempted.
- Testing reviewer P1: the standalone deflation implementation emits a legacy column name (`pd_deflation.R:1124-1140`) rather than Decided `welfare_YYYY` (`SYSTEM_DESIGN.md:162`). Static finding only; preserve the assertion. P1: portable proof of child confinement and patch provenance remains missing; this launcher confines the macOS parent and its descendants, but did not reach the fresh reader. P2: require exact row membership in the adjusted value check, verify artifact paths and retained projections independently, and narrow diagnostic snapshot exclusions. These are open, not verified fixes. No P3 recorded. The formal review, triage and verify cycle did not close Phase 1; no formal phase review claimed.

### Gaps and next action

C1 FAIL for the complete public path; C2 PASS for confinement and scratch use in the executed checks; C3 PASS for preservation of pre-existing changes. No Open item was decided. No real data, production writes, commits, publication, roadmap or ClickUp writes. The Mac result is partial, and Windows evidence is absent.

Next development action (pipsystem Code agent, Phase 1): preserve the failing fixtures; diagnose why the deflation checkpoint result omits or mismatches the committed clean receipt and why the invalid-only addition changes the legacy release inventory. Keep the no-output and exact-version assertions. Address open review findings before a clean Phase 1 gate. Do not start Phase 2 until both V1 and V2 pass.

Resume command: `/cg-work review:auto deviate:auto phase1 .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md`.
