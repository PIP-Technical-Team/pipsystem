---
schema: pip-handoff-v2
project: pipdata
task: m2-offline-test-release
run: 20261207T142540Z-cpi
status: blocked
updated: 2026-12-07T14:28:49Z
owner: Measure CPI replay limits
repo: /Users/acastanedaa/Developer/pip/pipdata
branch: fix/m2-cpi-admission-checkpoint
head: ca2e210faab2e578bc2bae244ff628a12f4355a9
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md (blob 1329ab34887ef9b850e11b2107cfa9e60b5a6ef5; lines 69-74)
next: Root reconciles the approved dirty source identities before a fresh confined run; root owns review and gates.
---

# Independent V5 CPI observations

## Summary
**Source check FAIL. Both CPI observations NOT RUN.** The registered paths, branches and HEADs matched. Dirty source on both `pipdata` and `pipload` did not match the approved baseline evidence (December 6 report, final source identities at line 24). No substitute build was run. No temporary file, store or image was created.

## Changes
This handoff only. No package or governing edits, commits, production changes or Open decisions.

## Checks run
### Source and storage

- Hub `db9f04a9d80d1064ebda227ddba64b174bcc75a6` and exact plan blob `1329ab34887ef9b850e11b2107cfa9e60b5a6ef5`: `git rev-parse HEAD` and `git hash-object .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md`.
- At registered roots (`tools/pipsys/packages.csv:2-9`), ran `git rev-parse --show-toplevel --abbrev-ref HEAD`, `git rev-parse HEAD`, `git status --short`, `git diff --binary HEAD | git hash-object --stdin`, and `git hash-object` on the listed uncommitted files. The object checks below use full HEADs and the last evidence in `.cg-docs/work-reports/2026-12-06-m2-build-and-reopen-an-offline-test-release-2.md:7,24`.

| Package | Branch and HEAD | Result |
|---|---|---|
| pipdata | `fix/m2-cpi-admission-checkpoint` `ca2e210faab2e578bc2bae244ff628a12f4355a9` | Dirty source mismatch below |
| pipload | `feat/m2-stamp-adapter` `4ef0d90a974cb6ff0725da69373bde421dd04ad5` | Dirty source mismatch below |
| Stamp | `ready_cran` `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d` | Dirty diff `e19c4226345c012508dc59ce109a67b4452cf663`, new test `9318e526c477b44f38e5c481c01a671a1860a8ec` match |
| pipaux | `fix/m2-aux-validator-checkpoint` `456cdd4bbb038f5df342754db1118b0d6c6ff3ee` | Clean |
| pipster | `PROD` `828064e406e07e711c34d2ba725746e367d35f9b` | Dirty mean function `fda7a6451f73f03e290e1d162e4da6d04fd237c6` matches |
| pipfun | `PROD` `7d534516a8c17c33d537681610eccd4c29211762` | Clean |
| wbpip | `PROD` `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` | Clean |

| File or patch | Expected | Observed |
|---|---|---|
| pipdata tracked diff | `6893ae5047e62a76720385ad30bc1d9adf1ff297` | `b07728c325609d802b755dd6880ebd6e29c4f18e` |
| pipdata `R/pd_register_test_release.R` | `cb0fb83cd2b260ba691d43f293f6aa22138bc883` | `099a3765f3c56ff2a406ff3a7630aeeb5715f502` |
| pipdata `tests/testthat/helper-test-release.R` | `57892218c7c080293fa28addcda1cb4aaba9eb1d` | `6f0edab851394e681a3638875f6a219c18699591` |
| pipdata `tests/testthat/test-pd-register-test-release.R` | `8a16051c1f6d9b0dd50f3db6c7c10c4df5ea640c` | `496b3efc0f40b9d423df75e34da028beacd60355` |
| pipload `R/pip_read_test_release.R` | `587e2cde6a33d1eed61f3fc9c5ca729c5b3f208c` | `a2bdfc8502e2c7409f92e19d05fa8296c8cf3aa4` |
| pipload `tests/testthat/test-pip_read_test_release.R` | `55c59fa7b5c62722c00bd03e618909e2aec4cf5d` | `21c070c7265e97b194c81539083be1760d16840d` |

- `git cat-file --batch-check` on the six expected IDs above returned `missing` for each in its registered object database. Neither the existing files nor another worker's image was used as an alternate approved baseline.
- `/usr/bin/open` with the full SMB URL in `.pip-storage-map.md:36`, then `/sbin/mount -t smbfs` with the exact server/share/subfolder filter, found `/Volumes/kilo_temp`. Connection lookup **PASS**, bounded to 12 seconds. No write probe, R launch or test operation followed. Coordinated on the shared board with the unchanged-case worker and notified root of the source block.

### V5 results

Survey fixture target: `ZXA_2012_SYNPHASE_INC_GPWG`. The fixture source defines CPI keys `country_code, year, survey_acronym, reporting_level, cpi_year` (`pipdata/tests/testthat/helper-one-survey-upstream-acceptance.R:355-398`). These predictions are not readback: with weights 1 and 2, `(1 + 2*4)/3 = 3` and `(2 + 2*8)/3 = 6`.

| Case | Expected CPI edit and result | Expected clean / metadata / adjustment / mean calls | Observed calls, versions and values |
|---|---|---|---|
| Used CPI | `ZXA / 2012 / SYNPHASE / national / 2017`, 4 to 8; welfare 1 and 4; mean 3 | 0 / 0 / 1 / 1 | **NOT RUN**; no observed counts, values or versions |
| Unused CPI | `ZXA / 2013 / SYNBAD / national / 2017`, increase from 4; welfare 2 and 8; mean 6 | 0 / 0 / 0 / 0 | **NOT RUN**; no observed counts, values or versions |

On recovery, `pd_process_data()` reads the validated inventory and invokes the existing clean and metadata stages (`pipdata/R/pd_process_data.R:111-190`). Any real metadata refresh and save (`pipdata/R/pd_metadata_refresh.R:80-140`) must be counted separately, not absorbed into the adjustment count or used to redefine the plan. This source trace is not an observed rerun.

## Gaps
- **NOT RUN:** fresh baseline, two physical copies at the same mount, sandbox probes, exact CPI and named release reads, real callback calibration, metadata refresh observation, and original-image comparison. No claims about a rerun failure, a baseline result or copy isolation.
- The row-level change rule is Open (`SYSTEM_DESIGN.md:194-199,327`). Neither source inspection nor this preflight selects one. Windows is outside this observation.
