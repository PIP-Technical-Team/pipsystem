---
schema: pip-handoff-v2
project: pipsystem
task: m2-release-record
run: 20261211T153331Z-code
status: completed
updated: 2026-12-11T16:50:00Z
owner: Claude Code (cg-work, Phase 2)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 971a53574fe812ffb91642f64f6aa6c9a00ffc6b (before this handoff's own commit)
plan: .cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md (as committed in 1037b7a), Phase 2 only
next: Phase 3, `/cg-work phase3`, in a new session (Andres starts it).
---

# M2 step 2: the release record

## Summary
`pipdata::pd_release_record()` saves the release record: one table,
`pip_release_record.qs2` in the release's inventory store (`pip_inv`), with
one row per file (`pip_id`, `kind`, `alias`, `version_id`,
`content_hash`). `pipdata::pd_release_read(pip_id, kind, record_version)`
reads exactly the version a record names and stops for a file outside the
record. The required test passes (24 expectations). The full pipdata suite
equals the known baseline. A read-only dry run on the real release found
everything a Colombia record needs (199 rows) and saved nothing. The run
script has a new stage `record`; the comparison script on the temp share now
reads every mean through the record.

With Andres's approval (2026-12-11) pipdata was pushed and installed, and
the first real `record COL` run saved record 1bf08b2e775cc226 (199 rows).
The comparison through the record gives the same 26 rows as step 1 (20
PASS, 6 FAIL) and refuses a Brazil survey. **V2: PASS.** Plan frontmatter
now says `completed-phases: [1, 2]`, `current-phase: 3`.

## Follow-up: the record follows the release's PFW (2026-12-11)
Andres agreed to the three proposals below and asked whether check 3
already existed. Result: pipaux has it, but only in the `aux` stage
(`check_status()`, pipaux aa712fb `R/check_status.R:130-260,306-380`, called
by `get_fs_status()` from `R/update_aux_data.R:309`; internal, not
exported). It reads the sidecar's top-level `gh` entry, which the real PFW
has (read-only probe of version 3ef941f81aba888c), so it does run; with no
`gh` entry it skips the comparison (`R/check_status.R:172-180`). Nothing
checked again after `aux`. Now pipdata 5b410d2b658c0eb1fe2a2544c908adaad23a2a6f:
(1) files match PFW on welfare type too; (2) the result reports
`pfw_without_files`; (3) `pd_release_pfw_check()` stops the record when the
saved PFW's `gh_raw_sha` differs from the file on its release branch, when
`gh` is missing, or when GitHub cannot be reached. It compares with the
release branch, not DEV (DEV moves on to later releases). Read-only dry
run: GitHub check TRUE; 49 Colombia files (unchanged); PFW surveys without
a file: COL 1980, 1988, 1989 ENH income. A second real `record COL` run and
comparison were approved ("approved: push pipdata and rerun record COL")
and run:
- Push `05eea7b..5b410d2`; install receipt `pipdata 1.0.0
  5b410d2b658c0eb1fe2a2544c908adaad23a2a6f`
  (`kilo_temp/release-run-20261207/install-pipdata-20261211T164846Z.log`).
- `Rscript --no-init-file tools/release-run/run-release.R record COL` →
  exit 0; GitHub check passed; "Nothing changed; the saved record is
  kept": record 1bf08b2e775cc226 unchanged (the new rules select the same
  199 rows); PFW surveys without a processed file: 3 (COL 1980, 1988, 1989
  ENH income). Log `record-COL-20261211T164857Z.log`.
- Comparison → exit 0, record 1bf08b2e775cc226, "Count: FAIL 6, PASS 20",
  Brazil PASS (refused); 26 rows identical (`diff`) to
  `compare-published-COL-20261211T132714Z.log`. Log
  `compare-published-COL-20261211T164920Z.log`.

How pipaux makes release branches (Andres, chat 2026-12-11; not verified
in code): when DEV of `aux_pfw` changes, pipaux compares it with the last
release; if different, it branches a new release branch from DEV; if DEV
changes again during the same release, the release branch is updated to
DEV.

Modules (Andres, chat 2026-12-11): two products. The poverty and
inequality calculator uses GPWG (welfare, weight, sometimes area). The
table maker (cross tables of poverty by area, gender, education, labor
status) uses ALL. Code evidence: `R/inv_dlw_load.R:168` (ALL is tool
"TB", others "PC"); `R/dependency_execution.R:244-270` (newest version
kept per survey, module and tool, so GPWG and ALL are both cleaned);
`R/pd_dlw_clean.R:70-90,590-640` (cleaning keeps welfare, weight, area and,
when present, educy, educat4, educat5, literacy, school, age, gender;
recode rules in `inst/extdata/recode_spec.yml`). The record lists both.
Applied to `SYSTEM_DESIGN.md:133-135` with Andres's approval ("apply the
module text", chat 2026-12-11), split into a Decided item and a narrower
Open item (where the rule lives in code; the fallback order is already
Decided in "Module preference", lines 68-74, and HIST versus BIN has its
own Open item). `pipsys check-doc SYSTEM_DESIGN.md`: 54 problems, none on
the changed lines (all missing evidence files cited elsewhere). The text
proposed was: "Two products. The poverty and inequality calculator uses GPWG
(welfare, weight, area). The table maker uses ALL (adds education, gender,
age, labor status). Both are processed for every survey that has them
(Andres, 2026-12-11). Still Open: the fallback when GPWG is missing (HIST,
BIN, GROUP) and where the rule lives in code."

## Changes
- pipdata `/Users/acastanedaa/temp/pip-release-20261207/pipdata`, branch
  feat/process-what-we-have, base b06fd10e87685426b946ec7360480c6f535cff3c,
  one local commit, not pushed:
  `05eea7b039e8599a87094991154e084f7deed74d` feat(record): new
  `R/pd_release_record.R`, `tests/testthat/test-pd-release-record.R`,
  `man/pd_release_record.Rd`, `man/pd_release_read.Rd`; `NAMESPACE` (two
  exports); `R/aaa.R` (column names `kind`, `measure` declared);
  `tests/testthat/test-dependency-api-contract.R` (the two new exports added
  to the expected list; nothing removed).
- Follow-up, local, not pushed: pipdata
  `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f` (record follows PFW; files
  `R/pd_release_record.R`, `man/pd_release_record.Rd`,
  `tests/testthat/test-pd-release-record.R`); pipsystem
  `ae89446bfd74b26f2048ab55fedb293dbd211dd5` (stage `record` prints PFW
  surveys without a file; pipdata pinned at 5b410d2). Dry-run script on the
  temp share updated (log `dry-run-record-COL-20261211T163748Z.log`).
- pipsystem `971a53574fe812ffb91642f64f6aa6c9a00ffc6b`:
  `tools/release-run/run-release.R` (stage `record`),
  `tools/release-run/install-main.R` (pipdata pinned to 05eea7b, which must
  be pushed before the install finds it).
- Temp share (not in Git), `kilo_temp/release-run-20261207`:
  `compare-published-COL.R` reads each mean through
  `pipdata::pd_release_read()` at the newest record version, prints that
  version, and checks that `BRA_2022_PNADC_INC_GPWG` is refused. The
  previous script is kept as `compare-published-COL-means-20261211.R`.
- Temp share, new folder `kilo_temp/m2-release-record-20261211`:
  `dry-run-record-COL.R`, its logs, and the full-suite log.
- `GLOSSARY.md` (local, excluded from Git): one term (Sidecar).

What the record holds (`R/pd_release_record.R`):
- For each row of the shared list with a price-adjusted version whose
  country, year and acronym (first three parts of `pip_id`) are in the PFW
  of the record (rows with `inpovcal == 1`): `data` (`pip`), `metadata`
  (`pip_meta`), `deflated` (`pip_deflated`) at the versions the shared list
  names, and `mean` (`pip_means`): the newest saved mean, only when its
  stamp parent is that price-adjusted version. GROUP files: no mean row.
- `aux` rows for cpi, ppp, pop, pfw: the one `<measure>.qs2` at the root of
  the release's aux store, at its current version.
- Stops and saves nothing when a row has no version or hash, when no file
  is found, when the shared list repeats a `pip_id`, or when an aux measure
  has zero or several files.

Deviations from the plan (policy autonomous):
1. `pd_release_record(countries = NULL, master = NULL, verbose)`: `master`
   added for tests, as in step 1.
2. `aux` rows use `pip_id` for the measure name (`pd_release_read("cpi",
   "aux")`).
3. Returns a list (`version_id`, `skipped`, `record`), so a caller can read
   through a given record later.
4. `pd_release_read()` accepts only one exact record version as a string;
   stamp's other selectors (numbers, "select", "available") are refused
   (review finding 4).

## Checks run
- Checkouts at start: pipsystem feat/release-run-20261207
  b7993e2062a07b676435914466e90e894b3aec24 (one unrelated uncommitted file,
  `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md`, untouched);
  pipdata feat/process-what-we-have
  b06fd10e87685426b946ec7360480c6f535cff3c, clean, equal to upstream.
  Release library: pipload 4ef0d90a974cb6ff0725da69373bde421dd04ad5, stamp
  df67ba4b5a8ce37990a14acd008fbdbad62e1c97, pipfun
  a5b8ca60d180921a373080f6a1da0299ebc2629f (read with `packageDescription`).
- Red phase: `test-pd-release-record.R` failed before the code existed
  (3 errors, "could not find function pd_release_record").
- Required check, release library plus `devtools::test(filter =
  "pd-release-record")`: **24 passed, 0 failed**. Covers: the record lists
  the four aux files and the four kinds of the Colombia file, not the Peru
  file whose PFW row has `inpovcal == 0`; reads the mean (2.5), data and CPI
  through it; Peru and Brazil stop; a numeric `record_version` stops; a
  country with no files stops; no change keeps one record version; an older
  record still reads the older mean (2.5) and price-adjusted file after a
  newer record (mean 4); a record whose mean is from another price-adjusted
  version stops and saves nothing; a missing mean stops and saves nothing;
  a GROUP file needs no mean.
- Mutation checks (file restored, `cmp` equal each time): reading without
  `version = row$version_id` gives 2 failures; without the mean-parent
  check, 3 failures.
- Related tests: `dependency-api-contract`, `dependency-contract`,
  `pd-survey-means`, `pipdata_dlw_process` pass after the export list was
  extended.
- Review (one read-only Opus reviewer, data-risk focus): no P0. Fixed: 2
  (no survey file: stop; documented that a record for some countries
  replaces the release's newest record), 3 (test for a mean from another
  version; PFW `inpovcal` test), 4, 5 (single-string arguments), 6 (aux
  files at the store root only), 7 (wording). Not changed: 1, see Gaps.
- Read-only dry run on the real release (new code loaded from the checkout,
  nothing saved): `Rscript --no-init-file
  kilo_temp/m2-release-record-20261211/dry-run-record-COL.R` → exit 0; aux
  cpi fb7e9b0ecc1135d0, ppp 01ef31fb0f075f1f, pop 612e0af3f6185e5b, pfw
  3ef941f81aba888c; PFW has the key columns; 49 Colombia files; listed
  versions found in `pip`, `pip_meta`, `pip_deflated`; 48 mean rows, none
  without version; no file without data, metadata or price-adjusted
  version. Logs `dry-run-record-COL-*.log` in that folder (last one
  `…20261211T154115Z.log`, after the review fixes).
- Full pipdata suite at the final code (before commit; same files as
  05eea7b): **3251 tests, 0 failed, 45 errors, 5 skipped**; the 45 errors
  are the known baseline (`test-m2-engine-authority.R` 39,
  `test-m2-one-survey-acquire-format.R` 5, `test-dependency-manifest.R` 1).
  Log `kilo_temp/m2-release-record-20261211/pipdata-full-suite-step2.log`.
- ClickUp: task 1gar0bknz23 (Step 09: Register and retrieve the test
  release) moved to "in progress"; comment 1700670000042558 (check passed).
- Approved by Andres in chat (2026-12-11): "approved: push pipdata and run
  record COL". D1 not answered in that message.
- Push: `git -C .../pipdata push origin feat/process-what-we-have` →
  `b06fd10..05eea7b` (updates pull request 47).
- Install: `Rscript --vanilla tools/release-run/install-main.R pipdata` →
  exit 0, `pipdata 1.0.0 05eea7b039e8599a87094991154e084f7deed74d`; log
  `kilo_temp/release-run-20261207/install-pipdata-20261211T154937Z.log`.
- Real run: `Rscript --no-init-file tools/release-run/run-release.R record
  COL` → exit 0, "Release record 1bf08b2e775cc226: aux 4, data 49, deflated
  49, mean 48, metadata 49." Saved at
  `pip_repository/pip_inventory/20261207_TEST/pip_release_record.qs2`.
  Warning: saving without a lock ("Use one writer at a time"). Log
  `kilo_temp/release-run-20261207/record-COL-20261211T154952Z.log`.
- Comparison: `Rscript --vanilla .../compare-published-COL.R
  .../published-pip-COL-20261209.csv` → exit 0, "Release record version:
  1bf08b2e775cc226", "Count: FAIL 6, PASS 20", "Brazil survey outside the
  record: PASS (refused)". The 26 rows (year, pip_id, version, mean,
  published, difference, result) are identical (`diff`) to
  `compare-published-COL-20261211T132714Z.log`. Log
  `kilo_temp/release-run-20261207/compare-published-COL-20261211T155016Z.log`.
  **V2: PASS.**

- Follow-up checks: `test-pd-release-record.R` 33 passed, 0 failed
  (adds: consumption file kept when PFW lists consumption; consumption
  file dropped when PFW lists income only; `pfw_without_files`; GitHub
  SHA differs, GitHub unreachable, `gh` missing each stop and save
  nothing; no processed file gives the clear message). Mutation checks:
  mapping CON to income gives 2 failures; removing the GitHub check gives
  5. Review (read-only Opus): no P0/P1; fixed 1 (clear message) and 3
  (consumption test); 2 and 4 under Gaps. Full suite at the final code:
  **3260 tests, 0 failed, 45 errors (baseline), 5 skipped**; log
  `kilo_temp/m2-release-record-20261211/pipdata-full-suite-step2-pfw-final.log`.

Commands that were run (from the pipsystem root):
1. `git -C /Users/acastanedaa/temp/pip-release-20261207/pipdata push origin feat/process-what-we-have`
2. `Rscript --vanilla tools/release-run/install-main.R pipdata`
3. `Rscript --no-init-file tools/release-run/run-release.R record COL`
   (log to `kilo_temp/release-run-20261207/record-COL-<UTC>.log`)
4. `Rscript --vanilla <kilo_temp>/release-run-20261207/compare-published-COL.R
   <kilo_temp>/release-run-20261207/published-pip-COL-20261209.csv`
   (expected: Count FAIL 6, PASS 20, same rows as
   `compare-published-COL-20261211T132714Z.log`; Brazil PASS (refused)).

## Gaps
- The stage prints the header "PFW surveys without a processed file"
  twice (once from pipdata, once from the script). Cosmetic.
- Review 2, later: (2) the check trusts the branch saved with PFW; it does
  not compare it with the working release's name (safe today: each release
  has its own aux folder); (4) `pfw_without_files` has no `is_alt_welf`
  column.
- Pre-existing bug, not fixed: `.pd_working_release()` never keeps the
  value it reads, so it always returns NULL
  (`R/dependency_contract.R:268-275`); callers fall back to options.
- Check 3 covers PFW only; CPI, PPP and population carry the same `gh`
  entry and could get the same check. Later.
- **Review finding 1, open:** the aux rows are the versions the release's
  aux store holds now; nothing proves the price-adjusted files were made
  with those CPI, PPP and population versions. The shared list's
  `aux_cpi_hash` (1544f904a1b630e1 on 46 Colombia rows, 3 NA) differs from
  the current CPI content hash (e031e0d990ba53ea), but those columns are
  written by `get_aux_hashes()` on the older processing path
  (`R/utils.R:440`; `R/build_pip_inventory.R`), not by the staged pipeline,
  so they are not evidence either way. Checking it properly means reading
  the deflate stage's receipts in the dependency manifest. Proposal: Phase
  3 check 1 (no-change rerun of `process`) will show it: if CPI changed,
  `process` would redo the price step. Otherwise add to Later.
- D1 answered by Andres in chat (2026-12-11): "option D1=A is ok", with
  the condition that the record reflects the PFW of that release.
- How PFW reaches a release (read only, 2026-12-11): pipaux reads
  `pfw.dta` from GitHub `PIP-Technical-Team/aux_pfw`, branch
  `<release>_<identity>` (pipaux aa712fb `R/aux_pfw.R:15-36,170-229`;
  pipfun `load_from_gh()`, repo `aux_<measure>`), and saves it through
  stamp in the release's own aux folder with the GitHub file SHA
  (`gh_raw_sha`). For 20261207_TEST
  (`aux_repository/aux_data/20261207_TEST`): two saved versions,
  5967a5b3dc30d1d7 (2026-12-07) and 3ef941f81aba888c (2026-12-08, newest,
  the one in record 1bf08b2e775cc226); both from gh_raw_sha
  8ab7f6e3041947138d7e1c801795368d8c423ebe, which equals the file on the
  branch today (`gh api repos/PIP-Technical-Team/aux_pfw/contents/pfw.dta?ref=20261207_TEST`).
  Last commit touching it on that branch: ae100b408e, 2026-06-08. PFW: 2542
  rows, all `inpovcal == 1`; Colombia 30 rows. Who creates the release
  branch on GitHub: UNKNOWN.
- Proposals for "the record reflects PFW" (not applied): (1) match files
  to PFW rows on welfare type too (PFW key is country, year, welfare type,
  is_alt_welf; the record matches country, year, acronym only, as the
  completeness report does); (2) the record reports the PFW surveys it does
  not list (as `pd_completeness_report()` does); (3) the record checks that
  the saved PFW's `gh_raw_sha` equals the branch on GitHub, so a PFW
  changed after the `aux` stage is not pinned silently. Which module(s) of
  a survey belong to the release is Open (`SYSTEM_DESIGN.md:133`); every
  processed file is listed now.
- The release has one record file. A `record COL` run makes a Colombia-only
  record the newest version; an all-country record later replaces it.
- `content_hash` is recorded but not checked on read; reads rely on stamp's
  exact version lookup. Later.
- `devtools::document()` also writes four help pages unrelated to this step
  (`dot-acquire_and_validate_m2_one_survey.Rd`,
  `dot-resolve_m2_one_survey_selection.Rd`, `dot-validate_clean_survey.Rd`,
  `pd_validate_clean_output.Rd`): roxygen was already out of step on this
  branch. They were deleted, not committed.
- The record has no stamp parents; its own rows list what it uses.
- Columns remain provisional (`welfare_ppp_*`, not the Decided
  `welfare_YYYY`, `SYSTEM_DESIGN.md:416`); the record's columns are the
  plan's, not a Decided schema.
- Aux files written from another machine with other paths would make the
  aux rows empty and stop the record (loud, not silent). Windows is in the
  plan's Later.
- The pipsystem branch is not pushed (not approved; not needed for the
  run).
- `roadmap.json` still links the feature to the old plan (outside the
  allowed files).
