# Offline TEST release: CPI exception and replay

## Run 20261207T154630Z

- The [saved plan](../plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md) passed `cg-render-artifact --validate-only`. Whole-plan resume with `review:auto` and `deviate:auto` (autonomous). Hub `main` `db9f04a9d80d1064ebda227ddba64b174bcc75a6`; Colombia plan blob unchanged, `53f7f4f53a9afb04ba40df15f964f257ac7b633e`. Verified the approved full SMB source and its live mount with `mount -t smbfs`. No real input or production storage used.
- Registered local roots and branches verified (`git rev-parse --show-toplevel HEAD`, `git status --short --branch`). `pipdata` `fix/m2-cpi-admission-checkpoint` `ca2e210faab2e578bc2bae244ff628a12f4355a9`, diff `b07728c325609d802b755dd6880ebd6e29c4f18e`; Stamp `ready_cran` `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d`, diff `e19c4226345c012508dc59ce109a67b4452cf663`; `pipload` `feat/m2-stamp-adapter` `4ef0d90a974cb6ff0725da69373bde421dd04ad5`, diff `f3c82571db409d4ca1bbbb3ae06b9bd406393cef`; `pipster` `PROD` `828064e406e07e711c34d2ba725746e367d35f9b`, diff `d258e52e4130427b962ae5fd133b0b884ed39ac8`. Untracked code, help and test blobs match the [previous report](2026-12-06-m2-build-and-reopen-an-offline-test-release-2.md) and [CPI handoff](../orchestration/outputs/pipdata/m2-offline-test-release/20261207T143100Z-cpi/handoff.md#L39). `pipaux` `fix/m2-aux-validator-checkpoint` `456cdd4bbb038f5df342754db1118b0d6c6ff3ee`; `pipfun` `PROD` `7d534516a8c17c33d537681610eccd4c29211762`; `wbpip` `PROD` `ae0d3937bc61b27fa4566e72a75c56e562ac7f88`, all clean.

## Accepted Exception

On December 7 at 15:45:37 UTC, the user approved the narrow used-CPI fixture exception: allow exactly one refresh of the affected survey's saved price inputs before one price adjustment and one mean calculation, with zero clean calls and no changes to the original release. This makes the expected clean / metadata / adjustment / mean counts `0 / 1 / 1 / 1` for that case only. The unused and unchanged cases still require `0 / 0 / 0 / 0`. No package rule, general row-change policy, production design or plan-body text changed.

The [original failure](2026-12-06-m2-build-and-reopen-an-offline-test-release-2.md#cpi-replay-results) remains intact. The root checked the already executed results and source identities against the [CPI handoff](../orchestration/outputs/pipdata/m2-offline-test-release/20261207T143100Z-cpi/handoff.md#L58): **PASS under the exception on macOS**, observed `0 / 1 / 1 / 1`, welfare `1, 4`, mean `3`, clean version unchanged, original 12 saved versions and values unchanged. CPI changed from `2ddf5356d1b4eb45` to `399c0493bb23a3ab` for the used row. The unused CPI case remains **PASS**, `0 / 0 / 0 / 0`, welfare `2, 8`, mean `6`, prior survey pins unchanged. No repeat run is needed for either case. Windows **NOT RUN**.

Independent test review verified the exact two CPI row keys, the separate copies, the four measured counts per edit and the original release's saved records and values. The last remount checked original release-store files, not the bytes of the entire disk image. No new CPI run or source change was needed.

A focused Phase 4 launcher is prepared under `m2-offline-test-release-20261207T154630Z` on the approved SMB share. `bash -n` passed. It discovers and verifies the current SMB source and the new disk image before installing from registered worktrees.

## Unchanged Replay

The [independent all-stage result](../orchestration/outputs/pipdata/m2-offline-test-release/20261207T154630Z-unchanged-all/handoff.md) is **PASS** on macOS. The worker verified all registered source and patch hashes and built a fresh synthetic release. In a physical copy, the unchanged upstream request and both unforced recipes observed `0 / 0 / 0 / 0` after the baseline observed `1 / 1 / 1 / 1`. All 12 saved versions and values matched. Clean `e231e49d4ae8e06d`, metadata `944c01d4d82e04be`, adjustment `615b174ec5872c78` and mean `505e9c5b8eb0749e` stayed fixed. Welfare and weights stayed `2, 8` and `1, 2`; mean stayed `6`. The baseline backing image checksum matched before and after the copy's replay. The original named release also reopened in a fresh R process with store writes denied and zero observed calls. The replay started from the same validated inventory; acquisition and validation were not replayed in this check.

V5 is **PASS on macOS** across the unchanged, used-CPI (approved exception), and unused-CPI cases. This verifies the one-survey prerequisite for the macOS two-survey check; it does not close the phase-wide platform and package gates.

## Two-Survey Replay

The final macOS run (`run-phase4.sh`, mode `phase4`, image folder `phase4.q8RgB8tS`) passed **135 assertions**, with zero failures, errors, test warnings or skips. It used fresh installs: R 4.6.2, Stamp 0.1.1, pipdata 1.0.0, pipload 1.0.0, pipster 0.0.0.9002, pipaux 0.3.0, pipfun 1.0.1 and wbpip 0.1.4. DLW 0.2.0 supplied the installed download boundary; the test substituted synthetic responses only at that boundary. R had no network access or direct reads from the SMB mount. Writes were limited to the approved network-backed image and `/dev/null`. The launcher checked registered paths and source hashes before and after the run. Its tested SHA-256 was `d7a6a88ed2e81e71517a1fc5fd0f81e4446d3b65f9e03c49ccbbd2ab155f68be`; the R runner was `7591c7939c2ceb753b59addc35d624b137324dd85b3ad762150c45429a7618c4`. Evidence is `two-survey-evidence.rds` at the root of that image.

| Survey | Baseline adjusted welfare / mean | Replay adjusted welfare / mean | Replay calls: clean / metadata / adjustment / mean |
|---|---|---|---|
| A, 2012 SYNPHASE, raw welfare changed | `2, 8` / `6` | `3, 12` / `9` | `1 / 1 / 1 / 1` |
| B, 2013 SYNPAIR, unchanged | `8, 32` / `24` | `8, 32` / `24` | `0 / 0 / 0 / 0` |

Each survey ran each stage once at baseline. Replay downloaded and validated only A. Stamp received one request for all four calculation targets; it built A's two targets and skipped B's. Weights stayed `1, 2` for both. A's metadata refreshed but its saved values and version stayed the same. Each of the two original names retained its 12 exact members, and all four fresh reads observed zero Stamp recipe callbacks. The test compared exact values with the writer's saves and checked the original saved files, B's artifact directories, and both named release records for changes. No such changes were observed.

| Saved version | A before | A after | B before and after |
|---|---|---|---|
| Raw | `9ad09755a24d64d2` | `8303e715908c5264` | `faa46abcd8c7cf99` |
| Clean | `d286c51288bbc8e4` | `251be041e73f7e51` | `ebaddb89042dcfff` |
| Metadata | `7c50401ed09fafca` | `7c50401ed09fafca` | `45af98dea3e63c3b` |
| Adjustment | `2bc90bc6f0343281` | `9365278eb2b0b8a4` | `a09dd95c99e185c2` |
| Mean | `1c9570f939376a4d` | `e904b73ae9e1ddb9` | `80d9945861d3f4c8` |

## Review And Regressions

- The Phase 4 review led to distinct CPI values in the two fixtures, observation of one four-target planning call, exact counts at the download and calculation boundaries, comparison with the writer's saved values, preservation of original version files, and evidence that separates predictions from observed values. The verification review found one remaining writer-test gap; it now reopens by name, checks `list(mean = 6)` exactly, and compares the store after reading. Independent verification confirmed the final assertion and file blob. No package runtime code changed in this run.
- The final shared-helper run (`run-phase4.sh`, mode `shared-regressions`, image `phase4.Xq4AlTvh`) passed **259 assertions**: 78 one-survey, 17 paired adjustment and mean, 13 writer, and 151 exact named-reader integration checks. No failures, errors, test warnings or skips. The prior run's wrong working directory and a Phase 4 observer with an incomplete function signature were harness failures, not accepted results. Transient OpenMP scratch warnings were outside the test totals. Normal detach later succeeded for all five images verified as belonging to this run. No test job remains active.
- Final pipdata tracked diff `5fece346da8e66bed0085e89246200bdd29de863`. Phase 4 tested `helper-one-survey-upstream-acceptance.R` blob `7d6909c0126b89658f6385d629c5a3d5b3db3ae3`, `helper-test-release.R` `4a5c1d4e45b88c905fadd9b1531eed765340f180`, and `test-pd-register-test-release.R` `2f957055475ca23da5c0d0acd2785549941c9c94`. The final shared run used the same first two blobs and `895be6ff66fb5fadd5657ce872e9df27b2b8e278` for the test file. The only change between those two test-file blobs is the separate writer-case readback assertions. No companion package changed in this run.

## Host Status And Handoff

| Required evidence | macOS | Windows |
|---|---|---|
| V1-V4: exact inputs, missing-weight rejection, mean, named reopen | **PASS**, scoped installed checks and current shared regressions | **NOT RUN**, no verified matching runner |
| V5: three replay cases | **PASS**, used CPI under the approved fixture exception only | **NOT RUN** |
| V6: independent second survey | **PASS**, 135 assertions | **NOT RUN** |
| V7: platform and review gate | **NOT RUN** as a complete gate. Scoped review fixes verified. Full Stamp suite passed 4,292 assertions; selected pipload and earlier selected pipdata runs passed 1,024 and 832. Full pipdata and pipload suites remain unverified. | **NOT RUN** |

All eligible scoped macOS work is complete. The plan remains active and the resume state is blocked on remaining verification. No phase is formally closed: the full package and matching host evidence is incomplete. The next action is to run the remaining checks on a verified Windows runner using these exact source changes, and complete full pipdata/pipload coverage without using existing survey data. Some existing tests need a Windows fixture or an existing Colombia inventory, so they were not run as part of this synthetic plan. No further CPI decision is needed. The Colombia plan, canonical plan body and production rules are unchanged. No real survey runs, commits, publication, ClickUp or roadmap writes. The test images are in `m2-offline-test-release-20261207T154630Z` under the approved SMB URL in `.pip-storage-map.md:36`. They can be removed after the evidence is accepted and no saved-version checks need them.
