---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261208T170434Z-download-run-prs
status: blocked
updated: 2026-12-08T17:10:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: e239408867e725ee2630bb5b2bb3ae2642962c63
plan: NONE (short plan approved in chat, "PLAN OK", 2026-12-07)
next: Andres chooses where to fix the download call (Gaps, decision 1) and where stamp is merged (decision 2); then the session fixes it and repeats the download-only run.
---

# Release run 20261207_TEST: first real download, pull requests

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261208T162355Z-stamp-identity-pipdata-catalog`.

## Summary

Andres, in chat on 2026-12-08:

- Approved the download-only run from the Mac (option A).
- Asked to open the two pull requests.
- stamp is fixed and merged in parallel with development. It must work on
  the Mac, on Windows and on the server, but not all at once. He tests
  Windows later and wants instructions for it then.
- Validation is added as the work goes; first build the base.
- Restated the run rules: default all countries; skip what is already
  downloaded, cleaned, processed and deflated; a parameter selects one or
  several countries. `SYSTEM_DESIGN.md`, section 9, already has this as
  Decided (modes Incremental and Scoped), so no design change is proposed.

Done:

1. Pull requests opened: stamp 20
   (https://github.com/randrescastaneda/stamp/pull/20, into `ready_cran`)
   and pipdata 44 (https://github.com/PIP-Technical-Team/pipdata/pull/44,
   into `PROD`).
2. `tools/release-run/run-release.R`: stage `surveys` split into `download`
   (no validation) and `validate` (no download).
3. The download-only stage ran once on real data. It read the shared
   inventory through stamp, read the datalibweb catalog, selected 103 files
   and saved a new version of the shared inventory. All 103 downloads then
   failed with one error from the datalibweb client. No survey file was
   downloaded.

## Changes

Shared folders changed by the run (pipeline folder
`PIP_ingestion_pipeline_v2`, reached as `/Volumes/pip-1`):

- `dlw_repository/dlw_inventory/dlw_gmd_inv.qs2`: new version
  `1284bb2bdb535be6`, 10,609 rows (10,506 `Yes`, 103 `No`). It is the tenth
  version; the nine earlier ones are kept. The April version had 10,582 rows
  (10,533 `Yes`). The 27 fewer `Yes` rows are files that datalibweb revised:
  their row now carries the new checksum and `No`. Their earlier downloads
  are still in `dlw_data`.
- `dlw_repository/dlw_metadata/20261207_TEST/pipdata_log_checkpoint_dlw.qs2`:
  version `382a304e97eaeff9`.
- `pip_repository/pip_deflated`: folder created by `stamp::st_init()` in
  `pipdata_dlw_process()` (`R/pipdata_dlw_process.R:699-707`).
- `dlw_repository/dlw_data`: unchanged.

pipsystem (uncommitted at the time of this report):
`tools/release-run/run-release.R`.

No package code was changed in this run.

## Checks run

- `Rscript --no-init-file tools/release-run/run-release.R download`
  (pipdata `964d381d6e08a72f54fa6626bad8db74f09d5be8`, stamp
  `f25aa9db28d8e8cc2e247e6c178ea65872865624`, dlw
  `b10f184ec68366fbb20f1a7c4454847dd33abe63`). Script exit 0. Stage outcome
  `failed`: `n_total` 103, `n_success` 0, `n_failed` 103. Every failure:
  phase `download`, message "Requested data is not available in the
  catalog." Validation `not_run` (`disabled`). Log
  `release-run-20261207/download-1.log` on the `kilo_temp` share. FAIL.
- Cause, read-only probe with the same library:
  `dlw::dlw_server_inventory("COL", server = "GMD", year = 2024L,
  module = "GPWG", survey = "GEIH", vermast = "V01", veralt = "V01")` returns
  1 `.dta` row (`COL_2024_GEIH_V01_M_V01_A_GMD_GPWG.dta`); the same call with
  `fileName = "COL_2024_GEIH_V01_M_V01_A_GMD_GPWG.dta"` returns 0 rows.
  - dlw `dlw_get_gmd()` turns every character argument into upper case
    (`R/gmd.R:55` at `b10f184`) and passes the file name on (`R/gmd.R:64`).
  - dlw `dlw_server_inventory()` upper-cases again (`R/dlw_server_catalog.R:81`)
    and filters with `FileName %in% fileName` (`R/dlw_server_catalog.R:96`).
    The catalog keeps the real file names, which end in `.dta` and may have
    lower-case `v01`, so an upper-case name matches nothing.
  - pipdata passes `filename` in `.acquire_one_gmd()`
    (`R/pipdata_get_gmd.R:520` at `964d381`). The argument was added by
    `42fb23806487cc8cbd4ea2b4e1a705f7ffadce2e` (2026-08-26); the call before
    it had no file name (`R/pipdata_get_gmd.R:144-152` at `42fb238^`). The
    test of the call mocks dlw
    (`tests/testthat/test-pipdata_get_gmd.R:496-525`).
- Same probe: the call without a file name matches exactly one `.dta` file
  for each of the 103 files, and no key of country, year, survey, module and
  versions matches two files anywhere in the active modules of the catalog.
- Automatic tests of stamp pull request 20: running at the time of this
  report (Linux, Windows, macOS). Result NOT RECORDED here.
- NOT RUN: validation; stage `process`; any run on Windows.

## Gaps

Open decisions for Andres:

1. Where to fix the download call.
   - In dlw (the cause): compare file names without regard to case in
     `dlw_server_inventory()`. dlw is not in `tools/pipsys/packages.csv`, so
     it is read-only for agents; the fix needs Andres's permission to edit
     it (or to register it). The session's GitHub sign-in has push access to
     `worldbank/dlw` (checked with `gh api`, read only).
   - In pipdata: stop passing `filename`. This changes the assertion
     `expect_identical(observed$filename, "BOL_2020_EH.dta")`
     (`tests/testthat/test-pipdata_get_gmd.R:521`), which the project rule on
     assertions does not allow without his word.
2. Where to merge the stamp fixes. Pull requests 19 and 20 target
   `ready_cran`, whose last commit records a CRAN submission
   (`db1b29cd248a3a6cb737c71db176ae6bd76d2a1d`, files `CRAN-SUBMISSION` and
   `cran-comments.md`). Merging there makes the branch differ from the
   submitted source. Not merged.
3. Validation cannot be skipped for the surveys that are processed:
   `pd_run_pipeline()` takes "the complete completed-validation inventory"
   (`R/pd_run_pipeline.R:279-281` at `964d381`). `pipdata_dlw_process()` has
   no scope argument, so today validation means all downloaded files.
   Proposed next step: a `countries` argument for download and validation
   (the Scoped mode of `SYSTEM_DESIGN.md`, section 9).
4. Still open from earlier handoffs: delete the superseded pipaux remote
   branches; push pipsystem `feat/release-run-20261207` (carries 14 local
   `main` commits); merge pipaux 121, 122, 123 and pipdata 44; the Pakistan
   mismatch between PFW and the country list.

Later (not done, by the Minimal first rule): instructions to test stamp on
Windows and on the server, when Andres reaches that step; everything in the
"Later" lists of the earlier handoffs.

UNKNOWN: whether the 103 files download once the call is fixed; whether the
test-coverage check of stamp, which fails on `ready_cran` itself
(`db1b29c`), is related to anything here.
