---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261208T175800Z-stamp-coverage-download-2
status: blocked
updated: 2026-12-08T18:45:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: e73e3c4d5e30d9c4a4bf30122136481e10be86ce
plan: NONE (short plan approved in chat, "PLAN OK", 2026-12-07)
next: Andres decides where downloaded surveys are saved through stamp (Gaps, decision 1); the session then implements it and repairs the 71 files of this run. Separately he merges stamp pull request 21 with a merge commit (or tells the session to), then 22, 23, 19, 20, and dlw 28.
---

# Release run 20261207_TEST: stamp coverage check, second download run

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261208T172923Z-dlw-fix-stamp-release`.

## Summary

Andres, in chat on 2026-12-08: the datalibweb token is back; pipdata pull
request 44 is merged; stamp pull request 21 still fails some checks, "about
test coverage": check whether it can be merged anyway and verify coverage; he
agrees with the branch practice proposed for stamp (`master` is the
development line, no separate dev branch).

1. **Token and merge verified.** The token is in the key store and is not
   the test placeholder (the value was not read into chat or files).
   pipdata 44 is merged as `7c6c3e7f88c05fb0a1baffcaede9d1fe2296412e`, which
   is `origin/PROD`. Its tree (`4d995c29994215b768168b5cf3a9281739b353bb`)
   equals the tree of `964d381d6e08a72f54fa6626bad8db74f09d5be8`, the commit
   installed in the run library.
2. **stamp 21: one check fails, `test-coverage`, and it is not a code
   defect.** All nine `R-CMD-check` jobs and `pkgdown` pass. Two causes, both
   in the check itself (Checks run): one test cannot pass while coverage is
   measured, and Codecov refuses an upload without a token. The failing check
   is not required by the ruleset; the merge is blocked only by the rule that
   asks for one approving review.
3. **Coverage measured: 93.96%** locally (covr 3.6.5, macOS) and **93.62%**
   on GitHub (covr 4.1.0, Linux), released code plus the test skip. The last
   green run (`9589041`, 2026-11-04) printed 93.81%.
4. **Fix proposed as stamp pull request 22** (two commits).
5. **Branch practice applied:** pull request 23 opens the development
   version; pull requests 19 and 20 now target `master`.
6. **Second download-only run: 71 of 103 files downloaded**, both Colombia
   files included. The other 32 were refused by datalibweb: the account has
   no subscription for them. The dlw fix (pull request 28) is proven.
7. **New blocker: the pipeline cannot read the 71 files downloaded today.**
   dlw `master` saves a download in its own layout (a `pins` folder board);
   pipload reads downloads through stamp. The files saved in April are in
   stamp layout and load. Evidence under Checks run; decision under Gaps.

## Changes

- stamp, new branch `fix/coverage-lifecycle-test` from `db1b29c`, commit
  `70ffcf49bdcdaa1f289f734327a803c00c69447b`, worktree
  `/Users/acastanedaa/temp/pip-release-20261207/stamp-cov`:
  `skip_on_covr()` and a comment at the top of the test "loading and
  unloading preserve user options and working directory"
  (`tests/testthat/test-audit-state-schema.R:204-209`). Second commit
  `bfad74ed762073aeb2aaf75ef38a54439ad7ac88`:
  `.github/workflows/test-coverage.yaml` replaced by the current
  r-lib/actions `v2` example (fetched with `gh api`). Third commit
  `7a6a18fb1ab2f03f6a075a5645876e1bb1994951`: `use-public-rspm: true`
  restored in that workflow, as in `R-CMD-check.yaml:50`. No package
  code. Pull request https://github.com/randrescastaneda/stamp/pull/22
  (into `master`).
- stamp, GitHub only: pull request
  https://github.com/randrescastaneda/stamp/pull/23
  (`chore/start-dev-version`, `c791d07ca6ef0dafd8278fc770bb5822dc41cc52`,
  into `master`); pull requests 19 and 20 retargeted from `ready_cran` to
  `master`. `master` itself unchanged
  (`b6e5e2c5519a7c00dbb8f815a59aeac2daf9592e`).
- pipsystem: `tools/release-run/install-main.R`, pipdata override removed
  (the default is `PROD`, which now has the fix). After the download ended,
  pipdata was reinstalled in the run library:
  `7c6c3e7f88c05fb0a1baffcaede9d1fe2296412e`.
- `GLOSSARY.md` (not in Git): four terms.
- Shared folders, changed by the second download run (pipeline folder
  `PIP_ingestion_pipeline_v2`, reached as `/Volumes/pip-1`):
  `dlw_repository/dlw_data` has 10,579 folders (10,533 before), 191 for
  Colombia (189 before; new: `COL_2024_GEIH_V01_M_V01_A_GMD_ALL.qs2` and
  `..._GPWG.qs2`); `dlw_inventory/dlw_gmd_inv.qs2` new version
  `e948c58a9a8d6dd1`; `dlw_metadata/20261207_TEST` checkpoint version
  `5b851aecc0b9046e`. The 71 new files are in `pins` layout
  (`<NAME>.qs2/<timestamp id>/<NAME>.qs2` and `data.txt`); 46 are new
  folders and 25 sit inside an existing stamp folder of the same name in
  another case (the share does not distinguish case). The inventory version
  `e948c58a9a8d6dd1` marks all 71 as `Yes`.

## Checks run

- stamp pull request 21 (`db1b29cd248a3a6cb737c71db176ae6bd76d2a1d`),
  `gh pr view 21 --json statusCheckRollup`: `test-coverage` FAILURE (runs
  `48118862608` and `43283978172`); nine `R-CMD-check` jobs and `pkgdown`
  SUCCESS. Log of run `48118862608`: two failures, both in one test,
  `test-audit-state-schema.R:240` and `:241`, child process stops at
  `identical(options(), before) is not TRUE`.
- History of the `test-coverage` workflow (`gh run list`): success on
  `9589041` (2026-11-04); failure on `db1b29c` (2026-11-12) and on every run
  since. The test was added by `d24d2bb12157e70ee0921c651b98e8b5c02eb7ae`
  (2026-11-12), the first commit after `9589041`.
- Reproduced locally at `db1b29c`: `covr::package_coverage()` fails with the
  same two failures, 4217 passes. A fresh R process that loads the
  instrumented package gains the options `covr.covrignore`,
  `covr.exclude_end`, `covr.exclude_pattern`, `covr.exclude_start`,
  `covr.flags`, `covr.gcov`, `covr.icov`, `covr.icov_flags`,
  `covr.icov_prof`, `covr.record_tests`, `httr_oauth_cache`,
  `httr_oob_default`; no existing option changes. So the test cannot pass
  while coverage is measured.
- With `70ffcf4`: coverage run passes, total 93.96%. Lowest files:
  `R/aaa.R` 72.9%, `R/zzz.R` 89.3%, `R/retention.R` 90.3%; all others 93%
  or more.
- Ruleset on `master` (`gh api repos/randrescastaneda/stamp/rules/branches/master`):
  rule types `deletion` and `pull_request` only; no required status checks.
  `origin/master` is fully contained in `origin/ready_cran` (32 commits
  ahead, 0 behind).
- Second download run: `Rscript --no-init-file tools/release-run/run-release.R download`
  (pipdata `964d381…`, stamp `f25aa9d…`, dlw `5315636…`), log
  `release-run-20261207/download-2.log` on the `kilo_temp` share. Script
  exit 0. Stage outcome `partial`: `n_total` 103, `n_success` 71,
  `n_failed` 32. Validation `not_run`. PARTIAL.
  - All 32 failures: phase `download`, class `dlw_api_error`, datalibweb
    reply `UserSubscribed: "Not subscribed"`, `ErrorCode: "674"`,
    "Access denied - registered users - no subscription to the selected
    Collection/Country/Year/Survey" (counted with `grep` in the log: 32 and
    32). Countries: BRA, CAN, CHE, COM, CRI, ECU, GNQ, IND (1987 GROUP file
    only), ISR, MDA, MDG, MEX, MLT, PRY, UGA, USA, UZB, ZAF.
  - No "not available in the catalog" message (0), the error of the first
    run.
- stamp pull request 22 on GitHub, first commit `70ffcf4` (covr 4.1.0): 0
  failures, 1 skip, 4217 passes, "stamp Coverage: 93.62%"; then the job
  failed at the upload: HTTP 400, Codecov reply "Token required because
  branch is protected". `gh secret list` shows no secret in the repository.
  Second commit `bfad74e`: nine `R-CMD-check` jobs and `pkgdown` passed;
  `test-coverage` (run `48124777163`) spent more than 25 minutes installing
  dependencies and was cancelled by the session. Third commit `7a6a18f`:
  `test-coverage` running at the time of writing. RESULT NOT RECORDED here.
- stamp pull request 23 (`c791d07`): nine jobs pass, one fails
  (`gh pr checks 23`; the failing one is `test-coverage`, as on its base).
- Storage layout of downloads, read-only probe with the run library
  (`pipload` `4ef0d90a974cb6ff0725da69373bde421dd04ad5`, stamp `f25aa9d…`):
  - `col_2023_geih_v01_m_v01_a_gmd_gpwg.qs2` (April): stamp sees 1 version;
    `pipload::load_dlw_data()` returns 814,665 rows and 23 columns.
  - `COL_2024_GEIH_V01_M_V01_A_GMD_GPWG.qs2` (today): stamp sees 0 versions;
    `pipload::load_dlw_data()` fails with "No version files found in
    'COL_2024_GEIH_V01_M_V01_A_GMD_GPWG.qs2'."; `pins::pin_read()` on a
    folder board at `dlw_data` returns 784,910 rows and 23 columns.
  - Cause in code: pipload reads through stamp
    (`R/load_dlw_data.R:114-132` at `4ef0d90`: alias looked up, then
    `pip_read()`). dlw `master` saves to `local_dir` with
    `pins::board_folder()` (`R/dlw_get_data.R:500-505` at `5315636`).
    pipdata passes `local_dir` and saves nothing itself
    (`R/pipdata_get_gmd.R:513-524` and `:560-566` at `7c6c3e7`); it did the
    same before the August rebuild (`R/pipdata_get_gmd.R:144-152` at
    `42fb238^`).
  - The April files were saved by another line of dlw: branch `dev`
    (`82b6b524daecd41f8d0f8450240f5c20b0e56d76`, 2026-03-15, version 0.1.1)
    calls `stamp::st_save(dt, fs::path(dlw_dir, id_name), alias = "dlw")`
    (`R/dlw_get_data.R:131`). `dev` and `master` have diverged: 26 commits
    only in `dev`, 25 only in `master` (version 0.2.0, imports `pins`, no
    stamp). pipdata's `DESCRIPTION:48` asks for `worldbank/dlw` with no
    branch, which is `master`.
  - `SYSTEM_DESIGN.md` has no statement on which package saves a downloaded
    survey (searched for `dlw_data`, `pins`, datalibweb with save/store).
- NOT RUN: validation; stage `process`; anything on Windows or the server.

## Gaps

Open decisions for Andres:

1. Where a downloaded survey is saved through stamp. Proposed, not applied
   (evidence for an Open design point; `SYSTEM_DESIGN.md` is silent):
   - A, recommended: pipdata saves it. `.acquire_one_gmd()` takes the data
     that `dlw::dlw_get_gmd()` returns and writes it with
     `pipload::pip_write()` to alias `dlw`; it stops passing `local_dir`.
     This changes the assertions `observed$local_dir` and
     `observed$local_overwrite`
     (`tests/testthat/test-pipdata_get_gmd.R:522-523`), which needs his
     word.
   - B: bring the stamp saving of dlw `dev` into dlw `master` as an option.
   - C: run the pipeline on dlw `dev`. It lacks the 25 commits of `master`.
   After the choice: repair the 71 files of this run (read each with
   `pins`, save through stamp, remove the `pins` folders) or load the
   previous inventory version and download again.
2. Merge stamp 21 with a merge commit (not squash), using the owner bypass,
   or tell the session to do it. Then 22, 23, 19, 20.
3. dlw pull request 28: proven by the second download run; ready to merge.
4. The 32 refused files need a datalibweb subscription for the account that
   downloads, or stay out of this test release. Until then every download
   run retries them and ends `partial`.
5. Add the Codecov upload token as the Actions secret `CODECOV_TOKEN` in the
   stamp repository. Without it the coverage number is not published and,
   with the new workflow, the check fails on pushes to `master`.
6. Still open: pipaux 121, 122, 123; the unpushed stamp commit `a941313`;
   pushing pipsystem `feat/release-run-20261207`; a country argument for
   download and validate; the dlw token tests that touch the real token;
   stamp README.

Later (not done, by the Minimal first rule): raise coverage of
`R/aaa.R`; rebuild the stamp run branch to include `cd2e85c`; `NEWS.md`
bullets for the stamp fixes once 23 is merged.

Observed, not investigated: a file `catalog.qs2399861d665e8` next to
`catalog.qs2` in `dlw_data/.stamp`, dated 2026-04-02 (older than this
work).

UNKNOWN: whether `test-coverage` passes with the new workflow (run on
`7a6a18f` not finished); whether stamp is disturbed by a `pins` version
folder inside one of its own artifact folders (the 25 mixed folders);
whether the 32 refused files are needed for
the surveys of the test release.
