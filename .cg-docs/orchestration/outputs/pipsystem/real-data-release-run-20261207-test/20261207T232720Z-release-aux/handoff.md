---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261207T232720Z-release-aux
status: partial
updated: 2026-12-07T23:27:20Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: b93a4dc029c4795b052f9bf753d61ba18d3fc9cd
plan: NONE (short plan approved in chat, "PLAN OK", 2026-12-07)
next: Andres approves the Colombia `surveys` run and decides on the merges listed under Gaps; then the session runs it.
---

# Real-data release run 20261207_TEST: stages `release` and `aux`

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).

## Summary

Stages `release` and `aux` of `tools/release-run/run-release.R` are complete
on real data, from the Mac, with the main-branch package set.

- Release `20261207_TEST` is registered in `PIP-Technical-Team/pip_info`
  (branch `releases`, commit `4da97de9d0e727cc53f6f12c4bb640672cbfe479`).
- Its folders exist in the `PIP_ingestion_pipeline_v2` layout.
- `aux_repository/aux_data/20261207_TEST` holds 25 stamp artifacts, one per
  dataset: censoring, countries, country_list, cp, cpi, dictionary, gdm, gdp,
  income_groups, indicators, maddison, metadata, metaregion, missing_data,
  nan, npl, pce, pfw, pop, ppp, ppp_vintage, regions, sna, wdi, weo.
- Pass 9 of the stage recorded no error. All 25 read back with
  `pipload::load_aux_data()`. Colombia rows: cpi 120, ppp 4, pop 201, gdp 72,
  pce 65, pfw 30.

Stages `surveys` and `process` have not run.

## Changes

Package set used (library `~/Library/Application Support/pipsystem/R/arm64/4.6/main`):

| Package | Commit | Source |
|---|---|---|
| pipdata | `0dba246c269b9516dfee013e30d4ef6f47b8ce1f` | `PROD` |
| pipaux | `a54ebfadd9f1604f73c724c2a85d503c42c8af72` | working branch `fix/gdm-inventory-path` |
| pipfun | `fe703b2ac39286db112b7273bd772426d70434ed` | pull request 28 head (open, mergeable) |
| pipload | `4ef0d90a974cb6ff0725da69373bde421dd04ad5` | pipdata `PROD` pin |
| stamp | `99dc1345565620359e74711c81f4ddb6aeb384a2` | working branch `fix/lock-unsupported-filesystem` |
| wbpip | `fd2c687ed527ebe33d0a7addf9859f72f71ff39f` | pipdata `PROD` pin |
| dlw | `b10f184ec68366fbb20f1a7c4454847dd33abe63` | pipdata `PROD` pin |

Fixes made on working branches, pushed, not merged:

- stamp `fix/lock-unsupported-filesystem`
  - `e0d92d5959460db1341c0fc3217b98c5be944376`: `.st_with_lock()`
    (`R/IO_core.R`) runs unlocked with one warning when the file system
    reports that locking is not supported.
  - `99dc1345565620359e74711c81f4ddb6aeb384a2`: `.st_version_commit_files()`
    (`R/version_store.R`) retries the snapshot folder move.
- pipaux, three branches stacked on `origin/PROD`
  `433fe7d2a2b19e3aae288d2dab523730d2c425d8`:
  - `fix/validate-is-uniq-namespace` `60392d779780f1c70c2a21967a6fcdf56360c5ab`:
    `validate_if(assertr::is_uniq(...))` at 20 sites.
  - `fix/pfw-region-code-range` `fc1f14e5df5dd323ae6e8d01a631ba3e01ea2c49`:
    `pfw_validate_output()` (`R/aux_pfw.R`) accepts the country list's codes.
  - `fix/gdm-inventory-path` `a54ebfadd9f1604f73c724c2a85d503c42c8af72`:
    `aux_gdm_update()` (`R/aux_gdm.R`) builds the inventory path from
    `options(pipfun.main_dir)`.

pipsystem (uncommitted at the time of this report): `tools/release-run/`
(`run-release.R`, `install-main.R`, `main-library.R`).

Remote state changed by the run: the release row in `pip_info`; branch
`20261207_TEST` in the `aux_*` repositories; one data commit by pipaux on
`aux_gdp` branch `20261207_TEST` (`f3f4638c0b`, 2026-12-07T23:25:22Z). `DEV`
of `aux_gdp` is unchanged (`459e5346b0`, 2026-06-18).

## Checks run

- `Rscript --no-init-file tools/release-run/run-release.R aux`, nine passes.
  Logs: `release-run-20261207/aux-1.log` to `aux-9.log` on the `kilo_temp`
  share. Pass 9: exit 0, no `[error]` line, 25 artifacts listed.
- Read-back of all 25 artifacts with `pipload::load_aux_data()`: no failure.
- pipaux `devtools::test(filter = "^pfw$")` at `fc1f14e`: 30 tests, 0 failed,
  1 skipped (needs GitHub).
- pipaux `devtools::test(filter = "^gdm$")` at `a54ebfa`: 24 tests, 1 failed,
  1 skipped. The failure is also present on `origin/PROD` `433fe7d` (22 tests,
  1 failed): `test-gdm.R:151`, "gdm_validate_output() errors on duplicate key
  values". Its fixture repeats three key columns but not `welfare_type`, which
  is part of the key (`R/aux_gdm.R:403`).
- stamp tests for the two fixes: recorded in the session (5 new tests pass);
  not rerun for this report.
- NOT RUN: stages `surveys` and `process`; comparison with published PIP
  numbers; full pipaux and stamp test suites; any run on the Windows machine.

## Gaps

Findings for the team (pipaux `PROD` `433fe7d`):

1. PFW region codes. `aux_pfw_clean()` overwrites `region_code` with the
   country list's value (`R/aux_pfw.R:157-167`, commit `f3f953f`, 2026-08-12).
   The country list carries SSF, LCN, MEA, ECS, EAS, SAS, NAC
   (`R/aux_country_list.R:211`). `pfw_validate_output()` allowed EAP, ECA,
   LAC, MNA, NAC, SAR, SSA (`R/aux_pfw.R:485`, set by `0a2eba8`, 2026-04-09;
   it was the country-list set from `966644f`, 2025-10-02). On real data the
   join also moves 14 rows from South Asia to MEA (raw SAR 56 rows, cleaned
   SAS 42; raw MNA 128, cleaned MEA 142), which matches the country list's
   region "Middle East, North Africa, Afghanistan & Pakistan". The fix on
   `fix/pfw-region-code-range` keeps the join and updates the allowed list.
   Whether PFW should carry the country list's codes is the team's decision;
   the April release `20260401_TEST` PFW has the raw-file codes.
2. `aux_gdm_update()` depends on `_inventory/inventory.fst`, a file dated
   2025-02-28 in the pipeline folder. The path fix does not address whether
   that old inventory is still the right source.
3. pipaux hides dataset errors unless a log name is passed
   (`is_top_level()`, `R/update_aux_data.R:9-11`). The run script passes one.
4. pipaux builds `gls` at install time (`R/zzz.R:1`) and needs the drive then.
5. Each `aux` pass re-syncs `aux_gdp` branch `20261207_TEST` from `DEV` and
   commits the computed GDP again.

Open decisions for Andres:

- Merge pipfun pull request 28 (used here; release creation and folder setup
  worked with it).
- Open pull requests for the stamp branch and the three pipaux branches.
- Approve the `surveys` stage. `pipdata_dlw_process()` has no country
  argument (`R/pipdata_dlw_process.R:663-671` at `0dba246`), and it writes to
  shared folders `dlw_repository/dlw_data` (10,533 files; 189 for Colombia,
  dated 2026-03-24) and `dlw_repository/dlw_inventory` (dated 2026-04-06).
  How to limit the first run to Colombia is not settled.
  `pd_run_pipeline(bootstrap = TRUE, bootstrap_entities = ...)` is a candidate
  for the `process` stage; it is unverified.

Later (not done, by the Minimal first rule): stamp does not repair a
half-published version; a folder-based lock for file systems without locking;
pipdata `PROD` pins side-branch commits of pipfun, pipload and stamp.

UNKNOWN: whether PFW updates have worked for anyone on pipaux `PROD` since
2026-08-12; why `0a2eba8` changed the allowed list back.
