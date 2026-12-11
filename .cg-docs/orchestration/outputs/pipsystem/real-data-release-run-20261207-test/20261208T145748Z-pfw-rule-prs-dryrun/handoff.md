---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261208T145748Z-pfw-rule-prs-dryrun
status: blocked
updated: 2026-12-08T16:10:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: fbcacdc2b7ff038f6d1387eaa668e87dbc3ceed4
plan: NONE (short plan approved in chat, "PLAN OK", 2026-12-07)
next: Andres chooses how to remove the three blockers of the `surveys` stage (Gaps); then the session makes the fixes on working branches and runs Colombia.
---

# Release run 20261207_TEST: PFW rule, pull requests, survey dry run

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261207T232720Z-release-aux`.

## Summary

1. **New Decided rule (Andres, chat, 2026-12-08):** "PFW will always remain
   the source of truth for everything we do for every release." When PFW and
   another auxiliary file differ, PFW is right and the other file is wrong,
   also when PFW does not yet reflect a known change. Written into
   `SYSTEM_DESIGN.md` section 3.3 and `AGENTS.md` Rules.
2. **PFW fix redone by that rule.** `aux_pfw_clean()` no longer takes
   `region_code` from the country list. PFW of `20261207_TEST` was rebuilt
   with `pipaux::aux_pfw(action = "update")`: 2,542 rows, codes EAP 238,
   ECA 1260, LAC 511, MNA 128, NAC 108, SAR 56, SSA 241; all other columns
   identical to the copy saved on 2026-12-07.
3. **pipfun pull request 28 merged** into `PROD`: merge commit
   `a5b8ca60d180921a373080f6a1da0299ebc2629f`. Its tree equals the pull
   request head `fe703b2` used on 2026-12-07 (`git diff --stat` empty).
4. **Four pull requests opened** (none merged): stamp 19, pipaux 121, 122, 123.
5. **Dry run of the `surveys` stage** (`tools/release-run/surveys-dry-run.R`,
   saves nothing): about 160 files to download for the world, 2 for Colombia
   (`COL_2024_GEIH_V01_M_V01_A_GMD_ALL.dta` and `..._GMD_GPWG.dta`).
6. **The `surveys` stage cannot run on real data as built.** Three blockers,
   under Gaps.

## Changes

pipsystem, branch `feat/release-run-20261207` (commit after this report):
`SYSTEM_DESIGN.md` (new Decided item, section 3.3), `AGENTS.md` (new Rule),
`tools/release-run/install-main.R` (pipfun and pipaux references),
`tools/release-run/surveys-dry-run.R` (new), `tools/release-run/run-release.R`
(`surveys` stage passes `release` and `identity`).

pipaux (`origin/PROD` `433fe7d2a2b19e3aae288d2dab523730d2c425d8`):

| Branch | Commit | Pull request |
|---|---|---|
| `fix/validate-is-uniq-namespace` | `60392d779780f1c70c2a21967a6fcdf56360c5ab` | 121 |
| `fix/pfw-keep-own-region-code` | `66217c4cea694987fd9e9e0a666615d924216251` | 122 |
| `fix/gdm-inventory-path-v2` | `362346590dc4b55380c2270de7729bf59ee2c5d2` | 123 |
| `run/release-20261207-test` (the three merged, for the run library) | `aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4` | none |

Superseded, still on the remote: `fix/pfw-region-code-range` (`fc1f14e`,
the fix that followed the country list) and `fix/gdm-inventory-path`
(`a54ebfa`, stacked on it).

stamp: `fix/lock-unsupported-filesystem`
`99dc1345565620359e74711c81f4ddb6aeb384a2` into `ready_cran`, pull request 19.

Run library now: pipfun `a5b8ca60d180921a373080f6a1da0299ebc2629f`, pipaux
`aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4`; others as in the previous run.

## Checks run

- pipaux `devtools::test(filter = "^pfw$")` at `66217c4`: 28 tests, 0 failed,
  1 skipped (needs GitHub).
- `run-release.R aux`, pass 10 (`aux-10.log`): exit 0, no `[error]` line. It
  reported "No update needed for: pfw", so PFW was rebuilt with
  `pipaux::aux_pfw(action = "update")`; read-back counts in Summary item 2.
- Country by country, raw PFW region against country list region: all agree
  except PAK (PFW SAR, country list MEA). AFG has no row in PFW.
- `surveys-dry-run.R`, run 4 (`surveys-dry-run-4.log`), exit 0:
  - datalibweb catalog: 12,541 rows; 878 without module or file type; 10,609
    `.dta` files in the five active modules (GPWG, GROUP, BIN, HIST, ALL);
  - shared inventory `dlw_gmd_inv` (latest version 2026-04-06): 10,582 rows;
    67 with an empty checksum; 10,469 with a checksum and downloaded;
  - to download: 160 (ALL 105, GPWG 49, BIN 5, GROUP 1); 27 are new file
    names, 133 are known names that changed or were not downloaded;
  - Colombia: 191 files in the catalog, 189 downloaded, 2 to download.
- datalibweb sign-in works from the Mac (`dlw::dlw_server_catalog()` returned
  the catalog).
- Logs are in `release-run-20261207/` on the `kilo_temp` share.
- NOT RUN: stages `surveys` and `process`; pipaux and stamp full test suites.

## Gaps

Blockers of the `surveys` stage (pipdata `PROD`
`0dba246c269b9516dfee013e30d4ef6f47b8ce1f`, stamp `99dc134`):

1. **stamp identity is the full address.** `.st_artifact_id()` hashes the
   absolute path (stamp `R/version_store.R:11-24`). The shared inventory was
   saved from Windows as `\\w1wbgencifs01/pip/...` (its `stmeta` sidecar).
   From the Mac, `stamp::st_versions("dlw_gmd_inv.qs2", alias = "dlw_inv")`
   returns 0 rows and `pipload::pip_read()` aborts with "No version files
   found". The same holds for the 10,533 files in `dlw_data`, and for the 25
   auxiliary files saved on 2026-12-07 under `/Volumes/pip-1/...` if the
   share is mounted under another name or read from Windows. `SYSTEM_DESIGN.md`
   has no Decided item on this (item 5 of section 12 says no identity
   migration or alias system is selected).
2. **pipdata refuses the shared inventory.**
   `.normalize_dlw_acquisition_catalog()` aborts on "missing or empty values
   in: Checksum" (`R/pipdata_dlw_compare.R:29` onward); 67 rows have none.
3. **pipdata refuses today's datalibweb catalog.** The same function aborts on
   "module and extension values cannot be empty" before it filters to the
   supported modules; 878 rows have none.

Open decisions for Andres: how to fix blocker 1 (stamp identity relative to
the alias root, or one fixed machine and address); whether pipdata may relax
the two checks of blockers 2 and 3; delete the two superseded pipaux branches;
push `feat/release-run-20261207` (it carries the 14 local `main` commits).

Evidence for the team: PAK is SAR in PFW and MEA in the country list. By the
new rule the country list is the file to fix, or the move is made in PFW.

Other: the 67 empty-checksum rows were set aside in the dry run, so the 160
is an upper bound for files with a known checksum history. `pipaux` skips a
dataset whose raw file is unchanged even when its cleaning code changed
(pass 10). The `kilo_temp` share mounted under a different folder name than
on 2026-12-07; it was found by address. An empty folder named `smb:` in the
pipsystem root makes `open smb://...` ambiguous from that folder.
