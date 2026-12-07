---
schema: pip-handoff-v2
project: pipdata
task: m2-offline-test-release
run: 20261207T154630Z-unchanged-all
status: completed
updated: 2026-12-07T15:57:48Z
owner: Measure unchanged upstream stages
repo: /Users/acastanedaa/Developer/pip/pipdata
branch: fix/m2-cpi-admission-checkpoint
head: ca2e210faab2e578bc2bae244ff628a12f4355a9
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md (blob e82bd1a7c2a5665fcb5c3a5427775becd7a564d1; Phase 3, lines 69-74)
next: Root can use the macOS unchanged result with the separately accepted CPI results and owns the Phase 4 fixture.
---

# V5 unchanged upstream and recipe replay

## Summary
**PASS on macOS, V5 unchanged case.** Fresh synthetic release `20261207_2017_01_05_TEST` executed clean, metadata refresh, price adjustment and weighted mean once each. The unchanged public upstream and recipe request on a separate physical copy executed zero of each. All 12 latest and named versions and values agreed before and after. Welfare stayed `2, 8`, weights `1, 2` and mean `6`. The original remained byte-identical while detached during replay and reopened by name with the fixture folder write-blocked.

## Changes
This handoff and new scripts and generated files in `/Volumes/kilo_temp/m2-v5-20261207T154630Z-unchanged-all`. Both images are detached. Retain the scratch folder through root review, then it is removable. No package, plan, row-level policy, commits, production data/storage, or remote tracker changes. The approved SMB scratch folder was the only network-backed write location.

## Checks run
### Source and confinement

- The launcher verified hub `main` at `db9f04a9d80d1064ebda227ddba64b174bcc75a6`, the unchanged Colombia plan blob `53f7f4f53a9afb04ba40df15f964f257ac7b633e`, and registered `mac_path` roots, branches and full Git commits (`tools/pipsys/packages.csv:2-10`). It checked tracked binary diff blobs and approved untracked blobs against the [current work report](../../../../../work-reports/2026-12-07-m2-build-and-reopen-an-offline-test-release.md#run-20261207t154630z) and [CPI handoff](../20261207T143100Z-cpi/handoff.md#L39). Source was checked before the build, after fresh installs, and before and after replay (`attempt-a.log:3-57,166-220`; `resume-a-rw.log:3-57,222-276`). Each local source archive's files matched the corresponding working-file Git blobs before `R CMD INSTALL`. Archive checksums below are from `attempt-a.log:63-151`.

| Package | Branch and full HEAD | Tracked diff blob | Installed version | Source archive SHA-256 |
|---|---|---|---|---|
| Stamp | `ready_cran` `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d` | `e19c4226345c012508dc59ce109a67b4452cf663` | `0.1.1` | `d2c2713be714cff2d8c8531a836452d13e22ddb8035fdd44e9f393752faa99d8` |
| pipdata | `fix/m2-cpi-admission-checkpoint` `ca2e210faab2e578bc2bae244ff628a12f4355a9` | `b07728c325609d802b755dd6880ebd6e29c4f18e` | `1.0.0` | `7d25eb8cb096886e009ff04aaeb67121af1d06ab5463c2bdbebeb9d8e423c5b0` |
| pipload | `feat/m2-stamp-adapter` `4ef0d90a974cb6ff0725da69373bde421dd04ad5` | `f3c82571db409d4ca1bbbb3ae06b9bd406393cef` | `1.0.0` | `d724df9cdf5508f20fc50db1d875d4195c77b9b00e70f609c741ff20c65222d4` |
| pipster | `PROD` `828064e406e07e711c34d2ba725746e367d35f9b` | `d258e52e4130427b962ae5fd133b0b884ed39ac8` | `0.0.0.9002` | `3533374df612713deb7e8e87771a2786ef3eede3205e923d39f547bc9cc4697d` |
| pipaux | `fix/m2-aux-validator-checkpoint` `456cdd4bbb038f5df342754db1118b0d6c6ff3ee` | clean | `0.3.0` | `18105cb3060e1ce69e9c81f6157e1bdb4a9a973ac8901af8c13f220470ec71e5` |
| pipfun | `PROD` `7d534516a8c17c33d537681610eccd4c29211762` | clean | `1.0.1` | `9d3a9d959d9f753de33e8b62ea9fd6ed6a1d7ee72ccbabfc6391d36959cfe8a6` |
| wbpip | `PROD` `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` | clean | `0.1.4` | `9d9f7d8b413fed8b17b73dd0e01c8aa97f4bdf3d48dc57e68906096c827d9781` |

- Other verified blobs: Stamp new snapshot test `9318e526c477b44f38e5c481c01a671a1860a8ec`; pipdata writer `099a3765f3c56ff2a406ff3a7630aeeb5715f502`, named-release helper `6f0edab851394e681a3638875f6a219c18699591`, test `496b3efc0f40b9d423df75e34da028beacd60355`; pipload export `d0bb173ab9d735834dd6db73674fa9c6461cb242`, reader `a2bdfc8502e2c7409f92e19d05fa8296c8cf3aa4`, help `47507053901e394993160f678b8a739d6c0e8471`, test `21c070c7265e97b194c81539083be1760d16840d`; pipster mean `fda7a6451f73f03e290e1d162e4da6d04fd237c6`. No claims about package tests beyond the executed fixture assertions.
- Opened the full SMB URL in `.pip-storage-map.md:36` and checked the live server/share/subfolder with `mount -t smbfs` before use. Created a new network-backed HFS+ sparse image; `dd`, `cmp` and `stat -f %i` proved physical equality before replay and distinct file IDs (both `65,015,808` bytes). Checked `hdiutil info` that only the copy was attached at `/Volumes/pip-v5-all-154630z-a` during replay. The detached baseline SHA-256 was `bd08e05164ce77ba158cfee3a3d510d8fbcce013ce66000a8a1dae3c549cea7a` before copying and after the copy detached (`resume-a.log:60-68`; `resume-a-rw.log:60-67,192-194`).
- R `4.6.2`, `Rscript --vanilla`, UTF-8, `CALLR_NO_TEMP_DLLS=true`, separate build/replay/original processes `2156/3261/3320`. Seven subject packages loaded from the fresh image library. DLW `0.2.0` was the existing read-only runtime dependency; the fixture replaced its transport only during baseline acquisition. The same sandbox limits as CPI denied R network access, reads of the SMB mount and writes outside the active image except `/dev/null`. The preflight proved network, original backing read and outside write-open denial, and in-image write success. Final read also denied write access to the whole original fixture folder and proved denial on `members.rds` (`attempt-a.log:62,221-234`; `resume-a-rw.log:67-79,198-213`). No earlier input, image, store or saved results were reused.

### Exact Commands

Commands below are the execution record, not a request to rerun. Scratch prefix: `/Volumes/kilo_temp/m2-v5-20261207T154630Z-unchanged-all`.

```sh
/bin/zsh /Volumes/kilo_temp/m2-v5-20261207T154630Z-unchanged-all/run.sh a
/usr/bin/hdiutil detach /Volumes/pip-v5-all-154630z-a
/bin/zsh /Volumes/kilo_temp/m2-v5-20261207T154630Z-unchanged-all/run.sh a bd08e05164ce77ba158cfee3a3d510d8fbcce013ce66000a8a1dae3c549cea7a
/usr/bin/hdiutil detach /Volumes/pip-v5-all-154630z-a
/bin/zsh /Volumes/kilo_temp/m2-v5-20261207T154630Z-unchanged-all/run.sh a bd08e05164ce77ba158cfee3a3d510d8fbcce013ce66000a8a1dae3c549cea7a
```

- Initial build command, `attempt-a.log:221-364`: baseline **PASS**, then detach **FAIL**, `Resource busy`, before copying. The normal detach succeeded after checking the mounted backing path. Original launcher SHA-256 `dae694cb6375ccda7e195c71a88368465f186795bef22dbf8c67201ed223edec` preserved as `run-at-build.sh`.
- First continuation, launcher SHA-256 `fd0c668876a71ed45a5462505c81a9885da218648168f3fff88163c34050b9b7`, created the physical copy but **FAIL** before R: an `awk` error in the mount check and macOS mounted the copy read-only (`resume-a.log:58-75`). Both files still had the same SHA-256. Normal detach of the verified copy succeeded. The final launcher corrected the mount check, required the baseline to be detached and explicitly requested writable attachment for the copy without changing sandbox limits.
- Final continuation, `resume-a-rw.log:58-221`, exit **0** (`bgp_2513960a2001YAXLZcxe35bwZi`). Launcher SHA-256 `482ff3f0b73529bf9b1cdca1bb94e43b0b2cddf8e7bee0494e936f6f19e2f67f`; measured `replay.R` unchanged between build and replay, SHA-256 `ca832f06c74002ba750eec83b267917595e813b4f7e9c727b7d04d2bde1849ad`. Sandbox profile SHA-256 `7ec5f3e814b1e203f547591356f3c811a0fc78ba79d6c5a6acb23732eac253fd`; final store-write-denied profile `8e812908298a050f88c3092926b51281a2255a2e0b1545246f3c8eb53563e955`. No replay was measured in the failed continuation.

### Results

- Baseline: the existing `test_release_build()` helper ran synthetic acquisition, validation, public clean and both package-owned recipes (`pipdata/tests/testthat/helper-test-release.R:1-75`). Replay: real `pd_process_data(verbose = FALSE)` loaded the unchanged validated inventory from the copy (`pipdata/R/pd_process_data.R:111-190`); the same adjustment and mean recipes ran through `pd_run_pipeline` without force or new registration (`helper-one-survey-upstream-acceptance.R:495-530`). The original observer wrappers forwarded the real clean and metadata functions and Stamp callback, without replacing their results or changing the recipes (`pipdata/R/dependency_execution.R:107-119,151-160`). The counts fired on the baseline for all four stages. A separate in-image control verified one real Stamp callback and its saved value `1` in each fresh replay and reader process before clearing only the callback list.

| Step for `ZXA_2012_SYNPHASE_INC_GPWG` | Fresh expected / observed | Replay expected / observed | Latest version before and after |
|---|---:|---:|---|
| Clean | 1 / 1 | 0 / 0 | `e231e49d4ae8e06d` |
| Metadata refresh | 1 / 1 | 0 / 0 | `944c01d4d82e04be` |
| Price adjustment | 1 / 1 | 0 / 0 | `615b174ec5872c78` |
| Weighted mean | 1 / 1 | 0 / 0 | `505e9c5b8eb0749e` |

- Counts and decisions: `attempt-a.log:321-344`; `resume-a-rw.log:83-151`. Clean and metadata actions were `none`. The upstream planner's `deflate/new_entity` line was diagnostic only on this route. Stamp returned `skipped/current`, `attempted = FALSE` for both recipes; request IDs `ea79cc4782272dd7`, `0b21e085267fb6ac` and receipt IDs `0000000001-ea79cc4782272dd7`, `0000000001-0b21e085267fb6ac` remained unchanged.
- Independent check: fixture annual welfare `5840, 23360`, divided by `365`, CPI `4` and PPP `2`, yields `2, 8`; weights `1, 2` yield `(2 + 2*8)/3 = 6`. Used CPI key is `ZXA / 2012 / SYNPHASE / national / 2017`; fixture and selected values: `helper-one-survey-upstream-acceptance.R:355-372,402-407`, `attempt-a.log:348-362`, `resume-a-rw.log:176-191`.
- All latest pins were resolved separately through Stamp, read back by exact version and compared with the named release, then the whole named record and all member values were compared with baseline at zero numerical tolerance. The comparison includes all parent links and saved content checksums. `pipload::pip_read_test_release()` reopened the name four times: baseline build, copy before and after replay, and original in a fresh process. All four observed zero calculation calls and identical fixture files before and after each read (125 file checksums per read, plus paths, types and modification times). Original files matched the pre-copy snapshot, with writes blocked to the original fixture folder (`attempt-a.log:345-362`; `resume-a-rw.log:79-80,176-220`).

| Named release member | Unchanged latest and named version | Saved file checksum |
|---|---|---|
| DLW | `ade3d233c660e87b` | `00f85954764b9601` |
| CPI | `baf7c3b5603c5fe9` | `81ace90f4c5d5b2b` |
| PPP | `fec0e78f834b3f92` | `2fe689afb1cfee94` |
| PFW | `fec524c35b0bbc87` | `d6bcf043bfce48db` |
| Country list | `985c286f3c88090a` | `d2e273ef47c833b6` |
| Population | `41d71f4bd41d94df` | `d40c35e60d000dcc` |
| GDP | `f44a45c8d2f2e5ce` | `7219269e2950fa8a` |
| PCE | `c14d277085e0a566` | `6d4b6658d841df38` |
| Clean | `e231e49d4ae8e06d` | `a33b47ef5a06382a` |
| Metadata | `944c01d4d82e04be` | `6db272c3b71ec823` |
| Adjustment | `615b174ec5872c78` | `3f316f620cc950ea` |
| Mean | `505e9c5b8eb0749e` | `095a4f2090f49d0d` |

## Gaps
- **NOT RUN:** repeat acquisition or validation in the copy, new CPI edits, Phase 4, Windows, or full package tests. The replay started from the copied validated inventory. Root owns Phase 4 and any project status changes. M1 R1 stays Open (`SYSTEM_DESIGN.md:194-199,327`).
- The whole-image checksum applies to the detached baseline before and after replay. The final remount verifies the complete fixture folder, not outer HFS volume bytes or the in-image control/temp files outside that folder. OpenMP printed the known denied `/tmp` warning; no confinement limit was changed.
