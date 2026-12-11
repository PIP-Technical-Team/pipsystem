---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261208T172923Z-dlw-fix-stamp-release
status: blocked
updated: 2026-12-08T17:35:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 132992b60982cce21dafe27cf090cc6e4750fc0b
plan: NONE (short plan approved in chat, "PLAN OK", 2026-12-07)
next: Andres restores his datalibweb token and merges stamp pull request 21 (or tells the session to); then the session repeats the download-only run and retargets the stamp pull requests to master.
---

# Release run 20261207_TEST: dlw fix, stamp 0.1.1 release, lost token

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261208T170434Z-download-run-prs`.

## Summary

Andres, in chat on 2026-12-08: fix dlw on a new branch from the current
`master` (option A); merge stamp `ready_cran` into `master`, create the GitHub
release for stamp 0.1.1, check the website, then put the stamp changes on a
pull request against `master` or a new dev branch; use a sub-agent that is
not Fable for the merge and release; he asked for a view on branch practice.

1. **dlw fixed.** `master` (`b10f184ec68366fbb20f1a7c4454847dd33abe63`) still
   had the defect. Branch `fix/inventory-filename-case`, commit
   `5315636f9a09d823af03f8a9a81f24d684071598`, pull request
   https://github.com/worldbank/dlw/pull/28. Installed in the run library.
2. **Incident: the datalibweb token on this Mac was deleted** by running the
   dlw test suite (cause under Checks run). Only Andres can restore it. The
   repeat download is blocked until then.
3. **stamp 0.1.1 GitHub release created** by an internal sub-agent (Opus):
   https://github.com/randrescastaneda/stamp/releases/tag/v0.1.1, tag at
   `56a1474f0fa251bcf655c78eb10e4ebae76d5611`. Website shows "Released
   version 0.1.1". Its report:
   `outputs/stamp/github-release-0.1.1/20261208T173000Z-merge-release-site/handoff.md`.
4. **Merge of `ready_cran` into `master` not done.** A repository ruleset on
   `master` requires a pull request with one approving review; repository
   roles can bypass it. The sub-agent stopped instead of pushing past the
   rule. Pull request https://github.com/randrescastaneda/stamp/pull/21
   (`ready_cran` into `master`) is open for Andres to merge.
5. **stamp pull request 20 passes on Windows** after one more commit.

## Changes

- dlw, worktree `/Users/acastanedaa/temp/pip-release-20261207/dlw`:
  `dlw_server_inventory()` compares the catalog column in upper case when
  the filter is a character value (`R/dlw_server_catalog.R`); one test added
  (`tests/testthat/test-dlw_server_catalog.R`); `NEWS.md` entry. Permission
  to edit dlw: Andres, in chat, for this fix. dlw is still not in
  `tools/pipsys/packages.csv`.
- stamp, branch `fix/portable-artifact-identity`, commit
  `cd2e85c6c5d020a83a9da2559da2fbeac6652c91` (on top of `eca062f`): the
  indexed route of `.st_children_once()` reports `parent_path` in the same
  normalized form as the snapshot scan (`R/version_store.R`).
- stamp, new branch `chore/start-dev-version`, commit
  `c791d07ca6ef0dafd8278fc770bb5822dc41cc52` from `db1b29c`: `DESCRIPTION`
  version 0.1.1.9000 and a "development version" heading in `NEWS.md`.
  Pushed, no pull request yet.
- GitHub, stamp: release and tag `v0.1.1`; branch `gh-pages` rebuilt by the
  release (sub-agent report); pull request 21 opened. `master` unchanged at
  `b6e5e2c5519a7c00dbb8f815a59aeac2daf9592e`.
- pipsystem (uncommitted at the time of this report):
  `tools/release-run/install-main.R` override for dlw (`5315636…`).
- Run library: dlw `5315636f9a09d823af03f8a9a81f24d684071598`; stamp still
  `f25aa9db28d8e8cc2e247e6c178ea65872865624` (without `cd2e85c`, which only
  affects a lineage path on Windows).
- Local stamp checkout `/Users/acastanedaa/Developer/pub-Rpackages/stamp`:
  untouched; its `ready_cran` is one unpushed commit ahead
  (`a9413131b4ef0302ff3ab7b4803f98ed9249af35`, "feat(stamp): verify exact
  inputs and relocated snapshots", 2026-12-07), a different feature
  (`st_load_version()` reading a scoped physical copy by checksum).

## Checks run

- dlw `devtools::test()` at the working tree later committed as `5315636`:
  68 tests, 0 failed, 1 skipped.
  **Side effect:** `tests/testthat/test-utils.R:12-28` calls
  `dlw_set_token("testtoken")` and `dlw_remove_token()` on the real key
  store and restores the token only when `DLW_TOKEN` is set (lines 3-8). It
  was not set. After the run, `dlw::dlw_get_token(prompt_if_missing = FALSE)`
  fails: the token is gone. No other copy was found by name (`~/.Renviron`
  variable names only; no value was read). The token value was never read
  or printed by the session.
- dlw pull request 28 on GitHub: `pkgdown`, `CodeQL`, `Analyze` succeeded.
  It runs no package tests there.
- stamp pull request 20, first run (`eca062f`): Linux and macOS passed;
  three Windows jobs failed on one test,
  `test-audit-versions.R:301` ("lineage and children return exact chain
  edges with alias-relative paths"): `parent_path` `c:/…` from the snapshot
  scan against `C:/…` from the index. Before the change the parent
  identifiers did not resolve on Windows, so the index route was never used
  there. Second run (`cd2e85c`): all three Windows jobs, macOS and the
  Ubuntu jobs that finished passed; `test-coverage` failed, as it does on
  `ready_cran` itself (`db1b29c`).
- stamp locally at `cd2e85c`, files audit-versions, portable-identity,
  info-retention-children, children-debug: 29 tests, 0 failed.
- Verified after the sub-agent: ruleset `16760334` ("master btranch",
  active; rules `pull_request` with 1 approval and `deletion`; bypass by
  repository role, always) via `gh api repos/randrescastaneda/stamp/rules/branches/master`;
  `refs/tags/v0.1.1` = `56a1474…`; `refs/heads/master` = `b6e5e2c…`; the
  website home page carries "Released version" 0.1.1.
- NOT RUN: the repeat download (no token); stamp tests on the run branch;
  anything on a real Windows machine or the server.

## Gaps

Open decisions for Andres:

1. Restore the datalibweb token (`dlw::dlw_set_token()` in his own R
   console).
2. Merge stamp pull request 21 with a merge commit, using his bypass, or
   tell the session to do it. Then the session retargets pull requests 19
   and 20 to `master` and opens the development-version pull request.
3. Branch practice, recommended by the session: `master` is the development
   line and may be ahead of CRAN; each CRAN release is a tag and a GitHub
   release; right after a release the version becomes `x.y.z.9000`; no
   separate dev branch. Not applied beyond the pushed branch
   `chore/start-dev-version`.
4. stamp README is outdated (sub-agent report): on `ready_cran`,
   `README.md:17` says "After the first CRAN release"; no CRAN badge. Not
   edited.
5. The dlw token tests should not touch the real token. Proposed, not done:
   save and restore the existing token around those tests.
6. Still open: pipaux 121, 122, 123; pipdata 44; the unpushed stamp commit
   `a941313`; pushing pipsystem `feat/release-run-20261207`; the superseded
   pipaux branches; a country argument for download and validate.

UNKNOWN: whether the 103 files download with the dlw fix (blocked by the
token); whether `test-coverage` fails for a reason related to code.
