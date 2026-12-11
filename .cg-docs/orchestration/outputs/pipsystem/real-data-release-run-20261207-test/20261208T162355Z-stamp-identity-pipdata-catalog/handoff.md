---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261208T162355Z-stamp-identity-pipdata-catalog
status: partial
updated: 2026-12-08T16:24:14Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 2db205b230ccf1a54e72bc8323e68174ebf89554
plan: NONE (short plan approved in chat, "PLAN OK", 2026-12-07)
next: Andres decides how the first real `surveys` run is done (Gaps, "Open decisions") and approves it; then the session runs it.
---

# Release run 20261207_TEST: stamp identity and pipdata catalog checks

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261208T145748Z-pfw-rule-prs-dryrun`.

## Summary

Andres approved, in chat on 2026-12-08: option A for stamp (identify a saved
file by its place inside the store), and relaxing the two pipdata catalog
checks. He asked to check whether those checks are real and worth keeping,
and to drop them if they only add unnecessary constraints.

The three blockers of the `surveys` stage are removed on working branches.
The dry run now goes through pipdata's own functions and through stamp,
from the Mac, with no workaround: 103 files to download for the world, 2 for
Colombia. Nothing was downloaded or saved. Stages `surveys` and `process`
have not run.

### Were the two pipdata checks real?

No. Both refused the normal state of datalibweb, so the stage could never
start on real data (pipdata `PROD` `0dba246c269b9516dfee013e30d4ef6f47b8ce1f`).

1. "Acquisition catalog module and extension values cannot be empty"
   (`R/pipdata_dlw_compare.R:66-70` at `0dba246`). Today's catalog has 12,541
   rows; 878 have no module. All 878 are files that are not survey files:
   441 `.dta` with non-standard names (for example `CPS_2020_ind.dta`,
   `repo_WASH_AM25_HIST.dta`), 325 `.pdf`, 98 `.do`, 9 `.xlsm`, 3 `.zip`,
   2 `.xls`. The next statement of the same function already drops every
   row without a supported module. The check ran one statement too early.
2. "Acquisition catalog has missing or empty values in: Checksum"
   (`R/pipdata_dlw_compare.R:120-130` at `0dba246`). datalibweb itself
   publishes no checksum for 60 of the 11,130 survey files it lists today
   (42 countries, none Colombia; file size and timestamp are filled). The
   shared April inventory has 67 such rows (64 downloaded, 3 not) because it
   copied what datalibweb had; for 60 of them datalibweb still has no
   checksum, for 7 it now has one.

Both checks were added by `42fb23806487cc8cbd4ea2b4e1a705f7ffadce2e`
("feat(dlw): rebuild acquisition stage", 2026-08-26). Before it,
`dlw_gmd_new()` filtered the catalog to the supported modules and joined on
file name and checksum, empty or not.

The checksum is used only as a key to tell whether a file changed
(`R/pipdata_dlw_compare.R`, `R/pipdata_validate_gmd.R`); the downloaded
bytes are not compared with it.

## Changes

### pipdata, branch `fix/dlw-catalog-real-rows`

Commit `964d381d6e08a72f54fa6626bad8db74f09d5be8`, from `origin/PROD`
`0dba246c269b9516dfee013e30d4ef6f47b8ce1f`. Pushed. No pull request yet.
Worktree `/Users/acastanedaa/temp/pip-release-20261207/pipdata`.

- `.normalize_dlw_acquisition_catalog()` (`R/pipdata_dlw_compare.R:66-82`):
  server rows without a supported module or with another file type are
  dropped before the checks. A local inventory row without a supported
  module or with another file type is still refused.
- Same function (`R/pipdata_dlw_compare.R:121-126`): an empty checksum is
  valid; a missing one is stored as `""`.
- `.normalize_dlw_validation_inventory()` (`R/pipdata_dlw_compare.R:481-494`):
  an empty checksum is valid for a completed validation row. Without this, a
  validated file with no checksum would be refused later in the same stage.
- Documentation of `pipdata_get_gmd()` updated (`R/pipdata_get_gmd.R`,
  `man/pipdata_get_gmd.Rd`).
- Kept: one checksum and one row per file name; `Yes`/`No` availability;
  non-empty country, survey, versions, collection and file name.
- No existing test asserted either check, so no assertion was removed. Four
  tests added in `tests/testthat/test-pipdata_dlw_compare.R`.

### stamp, branch `fix/portable-artifact-identity`

Commit `eca062f5ca93c93e1b569222480bd1855fb132d3`, from `origin/ready_cran`
`db1b29cd248a3a6cb737c71db176ae6bd76d2a1d`. Pushed. No pull request yet.
Worktree `/Users/acastanedaa/temp/pip-release-20261207/stamp`.

- `.st_artifact_id()` (`R/version_store.R:104`): the identifier is a hash of
  the path relative to the alias root, in lower case, not of the absolute
  path. Lower case because stamp on Windows records paths in lower case
  (`R/aaa.R:181`), so the Mac and Windows must agree on names with capitals.
- `.st_artifact_id_legacy()` (`R/version_store.R:51`): an artifact recorded
  by an earlier stamp keeps its identifier. Its catalog row is found by the
  recorded path: the same address, or a path that ends in the same relative
  location and whose latest version folder exists there. Nothing recorded is
  rewritten.
- A path outside the alias root keeps the absolute-path identifier.
- Callers pass the alias and the catalog they already read: `st_versions()`,
  `.st_catalog_record_version()` (the identifier is now resolved under the
  catalog lock), `.st_children_once()`, `st_info()`,
  `.st_execution_validate_pin()`.
- `.st_execution_validate_pin()` (`R/execution_state.R:353`, `:368`) compares
  the recorded catalog and sidecar paths by location in the alias root
  (`.st_same_artifact_location()`, `R/version_store.R:138`).
- Tests: new `tests/testthat/test-portable-identity.R` (5 tests). In
  `tests/testthat/test-audit-versions.R`, four calls of `.st_artifact_id()`
  now pass the alias, and the assertion that the identifier equals the hash
  of the absolute path was replaced by two: inside the root it equals the
  hash of the lower-case relative path; outside the root it equals the hash
  of the absolute path, as before. This follows Andres's approval of
  option A.

stamp branch `run/release-20261207-test`, commit
`f25aa9db28d8e8cc2e247e6c178ea65872865624`: merge of the branch above and
`fix/lock-unsupported-filesystem` (`99dc1345565620359e74711c81f4ddb6aeb384a2`,
pull request 19). Pushed. Used only for the run library.

### pipsystem (uncommitted at the time of this report)

- `tools/release-run/install-main.R`: overrides for stamp
  (`f25aa9d…`) and pipdata (`964d381…`).
- `tools/release-run/surveys-dry-run.R`: rewritten to call the stage's own
  three functions (`.load_dlw_acquisition_inventory()`,
  `.load_dlw_acquisition_server_catalog()`,
  `.select_dlw_acquisition_candidates()`); the workarounds are gone.

Run library now: pipdata `964d381d6e08a72f54fa6626bad8db74f09d5be8`, stamp
`f25aa9db28d8e8cc2e247e6c178ea65872865624`, pipaux
`aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4`, pipfun
`a5b8ca60d180921a373080f6a1da0299ebc2629f`, pipload
`4ef0d90a974cb6ff0725da69373bde421dd04ad5`, wbpip
`fd2c687ed527ebe33d0a7addf9859f72f71ff39f`, dlw
`b10f184ec68366fbb20f1a7c4454847dd33abe63`.

No shared folder and no remote data repository was changed in this run.

## Checks run

- pipdata at the working tree later committed as `964d381`:
  `devtools::test(filter = "pipdata_get_gmd|pipdata_validate_gmd|pipdata_dlw")`:
  102 tests, 0 failed, 0 skipped.
- stamp at the working tree later committed as `eca062f`, with that code
  installed in a temporary library: `devtools::test()`: 406 tests, 0 failed,
  0 skipped, 4,241 expectations passed.
- The five new stamp tests, run against the old installed stamp `99dc134`:
  4 of 5 fail (13 expectations); the fifth is a no-regression test.
- stamp `origin/ready_cran` `db1b29c`, files audit-io, audit-state-schema,
  audit-versions, m2-rebuild, with stamp `99dc134` installed: 87 tests,
  1 failed ("loading and unloading preserve user options and working
  directory"). It starts a second R process that loads the installed stamp;
  it passes when the installed stamp is the code under test.
- Read-only probe on the real drive with the new stamp, from the Mac
  (`/Volumes/pip-1/PIP_ingestion_pipeline_v2`): `dlw_gmd_inv` 9 versions
  (0 before); `pipload::pip_read("dlw_gmd_inv", alias = "dlw_inv")` 10,582
  rows; Colombia downloads 189 of 189 seen; Colombia survey files 47 of 47
  seen; `cpi` 1 version and `pfw` 2 versions (saved from this Mac by the
  earlier stamp); `.st_execution_validate_pin()` passes on
  `col_2023_geih_v01_m_v02_a_gmd_gpwg.qs2`.
- Dry run, `Rscript --no-init-file tools/release-run/surveys-dry-run.R`,
  exit 0, log `release-run-20261207/surveys-dry-run-5.log` on the `kilo_temp`
  share:

  | | World | Colombia |
  |---|---|---|
  | Survey files in the datalibweb catalog (supported modules) | 11,130 | 202 |
  | of which without a checksum | 60 | 0 |
  | Files in the shared inventory | 10,582 | 191 |
  | of which downloaded | 10,533 | 189 |
  | of which without a checksum | 67 | 0 |
  | Files the stage would download | 103 | 2 |

  By module: ALL 63, GPWG 34, BIN 5, GROUP 1; 27 new names, 76 changed or
  not downloaded. Colombia: `COL_2024_GEIH_V01_M_V01_A_GMD_ALL.dta` and
  `COL_2024_GEIH_V01_M_V01_A_GMD_GPWG.dta`. The earlier count of 160 treated
  files without a checksum as not downloaded.
- NOT RUN: stages `surveys` and `process`; any download; stamp tests on the
  merged run branch `f25aa9d`; full pipdata test suite; any run on Windows.

## Gaps

Open decisions for Andres:

1. How to do the first real `surveys` run. `pipdata_dlw_process()` has no
   country argument (`R/pipdata_dlw_process.R:663-671`). It would download
   the 103 files for the world, write a new version of the shared inventory,
   and then validate every downloaded file, because the validation inventory
   is per release (alias `dlw_meta`, folder `dlw_metadata/20261207_TEST`,
   empty today): about 10,600 files. Running time UNKNOWN.
   `validate_dlw_data = FALSE` gives a download-only run.
2. Effect on teammates with the earlier stamp. New files saved by the new
   stamp get the new identifier. An earlier stamp does not find them. Of the
   103 files, 27 have new names; after a run from the Mac the shared
   inventory would list them as downloaded while a Windows session with the
   earlier stamp would not find them, until it installs the new stamp. The
   76 changed files and the inventory itself keep their existing identifier
   and stay visible to both.
3. Open pull requests for pipdata `fix/dlw-catalog-real-rows` and stamp
   `fix/portable-artifact-identity`.
4. Still open from the earlier handoff: delete the superseded pipaux remote
   branches `fix/pfw-region-code-range` and `fix/gdm-inventory-path`; push
   pipsystem `feat/release-run-20261207` (carries 14 local `main` commits);
   merge pull requests stamp 19 and pipaux 121, 122, 123; who fixes the
   Pakistan mismatch between PFW and the country list.

Evidence for an Open item (proposal, not applied): `SYSTEM_DESIGN.md` has no
Decided item on how stamp identifies an artifact across machines. Proposed
text: "A stamp artifact is identified by its path relative to its alias
root, so a store on a shared drive is the same store from every machine and
mount name." Evidence: the probe and tests above.

Not covered by the stamp change:

- Execution requests and receipts of the newer route still record and
  compare absolute paths (`R/execution_state.R:587`, `:661`, `:859-861`;
  `R/IO_core.R:1332`, `:1435` at `eca062f`). Whether a `process` output
  saved through one address is accepted as current through another is
  UNKNOWN; it needs a real `process` run to see.
- An artifact that earlier stamps saved under two addresses has two catalog
  rows; stamp uses the most recent row and does not merge the histories. The
  shared catalogs today record one address each (`dlw_inventory` 2
  artifacts, `dlw_data` 10,533, `pip_data/surveys` 4,148, all from
  `\\w1wbgencifs01/pip/pip_ingestion_pipeline_v2`; `aux_data/20261207_TEST`
  25 from `/Volumes/pip-1`), and their `parents_index` tables are empty.
- A row whose `latest_version_id` points to a version folder that does not
  exist is not matched across addresses.
- Retention by path (`R/retention.R:155-157`) and lineage report the
  recorded path, which may be another machine's.
- Two files in one store whose names differ only by upper and lower case
  share one identifier.
- The run branch is based on stamp `ready_cran`, which is four commits ahead
  of the stamp commit that pipdata `PROD` pins (`9589041`).

Not covered by the pipdata change:

- For the 60 survey files without a checksum, a change in datalibweb is not
  detected. Later idea: use the catalog `Timestamp` when the checksum is
  empty.
- The one-survey helper still requires a non-empty checksum in its
  selection (`R/pipdata_dlw_compare.R:1231` at `964d381`).

Later (not done, by the Minimal first rule): everything in the "Later" list
of the earlier handoffs; a country filter for the `surveys` stage.

UNKNOWN: why datalibweb has no checksum for those 60 files; how long the
validation of about 10,600 files takes from the Mac.
