---
schema: pip-handoff-v2
project: pipdata
task: m2-offline-test-release
run: 20261207T143100Z-cpi
status: completed
updated: 2026-12-07T14:50:10Z
owner: Measure CPI replay limits
repo: /Users/acastanedaa/Developer/pip/pipdata
branch: fix/m2-cpi-admission-checkpoint
head: ca2e210faab2e578bc2bae244ff628a12f4355a9
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md (blob 1329ab34887ef9b850e11b2107cfa9e60b5a6ef5; lines 69-74)
next: Root reviews the observed used-CPI metadata refresh against the exact V5 gate; do not pass the used case or decide M1 R1 here.
---

# Independent V5 CPI observations

## Summary
**Used CPI: FAIL on the plan's call and version requirements. Unused CPI: PASS. Original release: PASS.** On macOS, the used CPI edit produced welfare 1 and 4 and mean 3, with one price adjustment and one mean calculation. It first required one separate upstream metadata refresh and an additional metadata version. The unused CPI edit produced no survey work; welfare stayed 2 and 8 and mean stayed 6. All 12 original named members reopened unchanged in both copies and in the original after both runs.

## Changes
This handoff and temporary launchers, logs, and synthetic images in `/Volumes/kilo_temp/m2-cpi-20261207T143100Z` only. The [prior source-blocked handoff](../20261207T142540Z-cpi/handoff.md) remains unchanged. All assigned images are detached; retain the scratch folder through root review, then it can be deleted. No package or governing edits, Open decisions, commits, production work, or ClickUp/roadmap changes.

## Checks run
### Source and confinement

- Hub `main` `db9f04a9d80d1064ebda227ddba64b174bcc75a6`, plan blob above. Checked all registered `mac_path` values, roots, branches and HEADs from `tools/pipsys/packages.csv:2-9`. `git diff --binary HEAD | git hash-object --stdin` and `git hash-object` verified the exact approved working source from the December 6 report, section `Review Closure And Independent Replay`, lines 27-32. Rebuilt installed source from the registered worktrees, not earlier artifacts; compared each archived file's Git blob against the corresponding working file before `R CMD INSTALL`. `attempt-b.log:8-119` contains package source archive SHA-256 values.

| Package | Branch, full HEAD | Installed version |
|---|---|---|
| Stamp | `ready_cran` `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d` | `0.1.1` |
| pipdata | `fix/m2-cpi-admission-checkpoint` `ca2e210faab2e578bc2bae244ff628a12f4355a9` | `1.0.0` |
| pipload | `feat/m2-stamp-adapter` `4ef0d90a974cb6ff0725da69373bde421dd04ad5` | `1.0.0` |
| pipster | `PROD` `828064e406e07e711c34d2ba725746e367d35f9b` | `0.0.0.9002` |
| pipaux | `fix/m2-aux-validator-checkpoint` `456cdd4bbb038f5df342754db1118b0d6c6ff3ee` | `0.3.0` |
| pipfun | `PROD` `7d534516a8c17c33d537681610eccd4c29211762` | `1.0.1` |
| wbpip | `PROD` `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` | `0.1.4` |

- Dirty identities: Stamp diff `e19c4226345c012508dc59ce109a67b4452cf663`, new test `9318e526c477b44f38e5c481c01a671a1860a8ec`; pipdata diff `b07728c325609d802b755dd6880ebd6e29c4f18e`, writer `099a3765f3c56ff2a406ff3a7630aeeb5715f502`, helper `6f0edab851394e681a3638875f6a219c18699591`, test `496b3efc0f40b9d423df75e34da028beacd60355`; pipload diff `f3c82571db409d4ca1bbbb3ae06b9bd406393cef`, reader `a2bdfc8502e2c7409f92e19d05fa8296c8cf3aa4`, help `47507053901e394993160f678b8a739d6c0e8471`, test `21c070c7265e97b194c81539083be1760d16840d`; pipster diff `d258e52e4130427b962ae5fd133b0b884ed39ac8`, mean `fda7a6451f73f03e290e1d162e4da6d04fd237c6`. Remaining checkouts clean.
- Opened the full SMB URL in `.pip-storage-map.md:36`, then independently matched all server/share/subfolder components from `mount -t smbfs` to `/Volumes/kilo_temp`. `dd` and `cmp` confirmed both 65,015,808-byte images were physical byte copies of the detached baseline with distinct file IDs. `hdiutil info` matched each backing file to the same canonical `/Volumes/pip-v5-cpi-143100z-b` one at a time and confirmed the original was not attached during either replay. The original backing SHA-256 stayed `3eda6d34149dd643f57d2298ef5c036a493e87a8b3bc67522517c23dbe6fd8c5` through detach of both copies, before the final remount. Final read verified release-store bytes and modification times, not byte identity of the whole HFS image after the final mount and calibration outside the store.
- R `4.6.2`, `Rscript --vanilla` in separate processes, UTF-8 locale, `CALLR_NO_TEMP_DLLS=true`. The seven subject packages loaded only from the fresh image library; DLW `0.2.0` was the documented read-only runtime dependency and only its transport was replaced by the existing fixture during baseline acquisition. macOS `sandbox-exec` denied R network access, reads of the unmounted backing files on SMB, and writes outside the physical image except `/dev/null`. The build and two copy preflights verified loopback connection and outside write-open denial, backing read denial, and successful creation inside each image (`attempt-b.log:7`, `resume-b.log:7`, `resume-b-unused-only.log:10`). No previous input, store or image was used. OpenMP emitted the known denied `/tmp` warning.

### Exact commands and evidence

All paths below are in the documented temporary run folder. R phases were bounded at 100 seconds each, installs at 90 seconds per package, and the copy operation at 60 seconds. All test processes exited.

```sh
/bin/zsh /Volumes/kilo_temp/m2-cpi-20261207T143100Z/run.sh a
/bin/zsh /Volumes/kilo_temp/m2-cpi-20261207T143100Z/run.sh b
/bin/zsh /Volumes/kilo_temp/m2-cpi-20261207T143100Z/run.sh b 3eda6d34149dd643f57d2298ef5c036a493e87a8b3bc67522517c23dbe6fd8c5
/bin/zsh /Volumes/kilo_temp/m2-cpi-20261207T143100Z/run.sh b 3eda6d34149dd643f57d2298ef5c036a493e87a8b3bc67522517c23dbe6fd8c5 unused-only
```

- Trial a **FAIL before CPI edits**: `attempt-a.log:240-250`, the readback probe lost `pip_deflated` when the existing fixture restored its options and mappings. Fixed the temporary probe to restore the captured fixture mappings and built a new image b. Trial a detached, not reused.
- Attempt b **baseline PASS**, copies initially **NOT RUN**: `attempt-b.log:121-264`, fresh name `20261207_2017_01_04_TEST`, build counts clean/metadata/adjustment/mean `1/1/1/1`. The first used-image attach returned `Resource temporarily unavailable` before R could modify it (`:265-270`). Retried the attach only after the launcher verified the original SHA-256 and byte equality of the copy for the used-CPI case. `run.sh` at build SHA-256 `df809dfe1ea1141c6939911d19d0e68641b3fca1275d3dfa2ea8f33244436b41`; final `run.sh` SHA-256 `623f46770f843f6203dbcb20e0f65fcf30ab5699842bf8d6dbf8016fb9e6c7d9` adds the mount/restart controls. Both measured copies used the same `replay.R` SHA-256 `f83b07a3df0b94900de202062e3bf80e7b2609dbef8b0b4f8ff1fd0f76c649b4` from the baseline (`attempt-b.log:118-119`).
- `resume-b.log:19-124` records the used result and strict assertion failure at line 122. Immediate unmount was busy; exact owned mount detached normally with `/usr/bin/hdiutil detach /Volumes/pip-v5-cpi-143100z-b`. The unused-only continuation did not reuse the used image or its values. `resume-b-unused-only.log:118-146` records unused exit 0, original read PASS, detach, and intentional launcher exit 1 for the retained used-case failure.

### Results and interpretation

The fixture is `ZXA_2012_SYNPHASE_INC_GPWG`. Its saved metadata identifies `ZXA`, survey year 2012 and `SYNPHASE`, with CPI `2017_national = 4` and PPP `ppp_2017_01_01_national = 2` (`attempt-b.log:235-258`; selection in `pipdata/R/pd_deflation.R:179-203`). Annual welfare `5840,23360` divided by 365, CPI 4 and PPP 2 gives `2,8`. With weights `1,2`, its independently predicted mean is `(2 + 2*8)/3 = 6`; doubling the used CPI alone gives `1,4` and `(1 + 2*4)/3 = 3`. Both copies changed exactly one `cpi_value` from 4 to 8 using `pipaux:::pip_aux_save` (`pipaux/R/utils.R:472-535`), then read both old and new versions using `pipload::load_aux_data(version = <exact ID>)` (`pipload/R/load_aux_data.R:75-82`). All five CPI key columns and both rows were verified. CPI versions are separate from survey versions.

| Case | Exact CPI key and version (baseline `2ddf5356d1b4eb45`) | Expected clean / metadata / adjustment / mean | Observed | Exact current welfare and mean |
|---|---|---|---|---|
| Used | `ZXA / 2012 / SYNPHASE / national / 2017`, 8 in `399c0493bb23a3ab`; unused row remains 4 | `0/0/1/1` | `0/1/1/1` **FAIL** | `1,4`; mean `3` |
| Unused | `ZXA / 2013 / SYNBAD / national / 2017`, 8 in `dc81ad3af572ed4e`; used row remains 4 | `0/0/0/0` | `0/0/0/0` **PASS** | `2,8`; mean `6` |

| Survey output | Baseline | Used copy | Unused copy |
|---|---|---|---|
| Clean | `3e63f5462f0e739b` | same | same |
| Metadata | `b9d9ceafabc52046` | `8fa14b494404cd48` | same |
| Adjustment | `4361be6317d4c841` | `f1915dc37ecc0819` | same |
| Mean | `8363206dc35dbbbb` | `f71d240a5ac871a8` | same |

- Both cases ran real `pd_process_data()` on the copied validated survey inventory (`pipdata/R/pd_process_data.R:111-190`) and submitted both package-owned exact recipes unforced, with no request to register the existing name. Adjustment takes exact clean, metadata, and PFW versions, not current CPI directly (`pipdata/R/pd_deflation.R:213-233`). The used case's upstream `aux_cpi_changed` reason led to one actual refresh and new metadata; both recipes returned `built/request_changed` with `attempted = TRUE`. The unused case kept the previous metadata and both recipes returned `skipped/current` with `attempted = FALSE`. A separate upstream `deflate/new_entity` reason listed by the legacy planner in both cases was diagnostic only, not a calculation. Evidence: `resume-b.log:29-107`, `resume-b-unused-only.log:32-103`.
- The unchanged observer forwarded the real Stamp callback and original return value; it saw both known recipe invocations during the fresh build and one real positive callback in a separate in-image control in each copy and final reader process, then cleared only the Stamp call list. Upstream clean and metadata wrappers also forwarded the real functions and counted positive calls at baseline (`attempt-b.log:217-226`). The exact named read had zero observed calls in all six opens: initial build, before and after each replay, and final original. All original 12 versions are printed in `resume-b-unused-only.log:138-143`, with the same member records, input references, checksums, and values as the baseline. Final original store file names, types, bytes, and modification times matched (`:144`). This counts the instrumented calculation routes, not arbitrary R function calls.

## Gaps
- Used-CPI plan acceptance remains **FAIL**. The existing workflow cannot be credited with "only adjustment and mean" because the paired metadata refresh ran and changed its version. Root should review the evidence and clarify how this required step relates to the exact V5 gate before any further work that depends on a pass. Do not suppress the refresh, bypass exact metadata, or select a general row-level rule. M1 R1 remains Open (`SYSTEM_DESIGN.md:194-199,327`).
- **NOT RUN:** Windows, broader tests, another unchanged case, or two-survey replay. These observations apply only to the exact synthetic CPI keys and approved source above.
