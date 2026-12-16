---
schema: pip-handoff-v2
project: pipsystem
task: m3-gd-type-source
run: 20261216T025945Z-code
status: completed
updated: 2026-12-16T14:30:00Z
owner: Claude Code (investigation, then option A on Andres's word)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 86a20d876e6386d1266f439d124e718f9df693db
next: Andres decides how to treat GROUP fits that miss the 0.1% mean check (COL 1980, 1989; CHN 1990, 1993); push on his word
---

# Do GROUP files need gd_type, and can a function guess it?

## Summary

Yes, the type is needed: `wbpip::gd_clean_data()` must know how to read the points before the synthetic step can fit a Lorenz curve (pipdata `R/pd_wbpip_clean.R:61-71`, `R/pd_group_synth.R:92`). It need not come from the survey file. The guessing function is `pipster::identify_pip_type()` (pipster `1a3555647f7389f0e7e19ac24abba959181970e0`, `R/identify_pip_type.R:63-144`); wbpip (`ae0d3937bc61b27fa4566e72a75c56e562ac7f88`, all branches searched) has none.

## Evidence (all 175 GROUP files in dlw_data, 202 area rows, release 20261207_TEST)

- Type in the survey file: 78 rows (51 files). Missing in 124 files, not only the 6 of the M3 run.
- Type in gdm (extension of the PovcalNet source file, pipaux `456cdd4bbb038f5df342754db1118b0d6c6ff3ee` `R/aux_gdm.R:131`): 195 rows. Agrees with the file in all 78 rows that have both. Written lower-case (`t05`) in 18 rows (CHN 2012-2022); `get_gd_type()` (`R/pd_wbpip_clean.R:104`) only strips upper-case `T0`.
- Neither source: MAR 1990, MAR 1998, SLE 1989 (guess: gd_5).
- Guess vs gdm: disagree in 21 rows (20 files). 13 rows: equal group sizes, so type 2 and type 5 give the same Lorenz points (largest gap 2.2e-16). 8 rows: the guess is unusable ("md", "gd_3", or a type wbpip rejects): IND 1983, LVA 1993, NPL 1984, RUS 1993, SEN 1991, THA 1981, TUR 1987, TUR 1994. With the gdm type, all 21 clean without error.
- The guess never gave different Lorenz points without failing. It rounds sums to 1 or 100 (`R/identify_pip_type.R:198-211`), so cumulative (T01) data and weights not summing to 100 defeat it.

## Checks

1. `Rscript --no-init-file scratchpad/gd-type-check.R <kilo_temp>/m3-gd-type` (30 files of BGD, CHN, COL) → exit 0; guess matches gdm except COL 1980 (equal groups, no effect).
2. Same script on `<kilo_temp>/m3-gd-type/all` (175 files) → exit 0; table `gd-type-check.csv` (types and sums only, no rows).
3. `Rscript --no-init-file scratchpad/impact.R <kilo_temp>/m3-gd-type/all` → exit 0; `impact.log` as above.

kilo_temp = the approved address in `.pip-storage-map.md`, subfolder `m3-gd-type`.

## Options for Andres

| Option | Covers | Risk |
|---|---|---|
| A. File type, else gdm (upper-cased). **Recommended** | 199 of 202 rows | 3 files still stop with a clear message |
| B. A, then pipster guess as last resort | 202 rows | 3 files rest on the guess alone |
| C. Guess only | 194 rows | 8 rows fail; rule is fragile |

## Gaps

- The guess for MAR 1990, MAR 1998, SLE 1989 has no second source to confirm it.
- gdm is a clean input of GROUP surveys already (M3 decision D2); using its type adds no new input, but it is not PFW (PFW has no type column, M3 handoff line 55).
- Synthetic-mean failures of CHN 1990 and 1993 rural are a separate issue, not looked at here.

## Option A applied (2026-12-16, Andres)

- pipdata `feat/m3-save-by-purpose` (worktree `/Users/acastanedaa/temp/pipdata-m3-save-by-purpose`): `234f7f8ee83e2d66d8eae0fbf183a1a0aec11fca` new `pd_fill_gd_type()`/`pd_gdm_gd_type()` in `R/pd_wbpip_clean.R`, called in `pd_execute_clean()` before `pd_dlw_clean()`; `get_gd_type()` reads the type in any case; fingerprint lists both; tests `tests/testthat/test-pd-gd-type.R`. `a03c9609e4331df70f889f8add179aae1faf91e9`: an area-less GROUP file that took a single urban/rural gdm mean is labelled with that area (`R/pd_group_synth.R`), found by the COL 1988 rerun.
- pipsystem: `tools/release-run/install-main.R` installs pipdata `a03c960`; `experiments/m3/save-by-purpose.qmd` has the rerun result.

## Checks of the change

4. `run-tests.R … "pd-gd-type|pd-group-synth"` → exit 0; 16 tests, 0 failed. Control (call to `pd_fill_gd_type` commented out) → 1 of 6 failed, as expected.
5. Full suite after `234f7f8` and after `a03c960` → exit 0; 760 tests, 45 failed (the known baseline set); `compare-suite.R` vs baseline: 0 broken, 0 missing.
6. Control for `a03c960` (old `area := area_value`) → 1 of 10 failed, as expected.
7. `install-main.R` → exit 0; pipdata RemoteSha `a03c9609e4331df70f889f8add179aae1faf91e9`.
8. `run-release.R process <ISO> --clean-only --bootstrap --survey=<id>` for the six files → all exit 0. Without `--bootstrap` they stop ("Unknown legacy provenance requires bootstrap = TRUE"). Saved in `pip_pc`: BGD 1983, 1985, 1988, COL 1988. Not saved: COL 1980 (urban synthetic mean 109.726 vs gdm 120.559, 9%), COL 1989 (852.354 vs 866.104, 1.6%).

## Gaps (after the change)

- The three files with no type anywhere: MAR 1990, MAR 1998 (PFW `use_groupdata = 0`, household `HIST` v02 files exist), SLE 1989 (no PFW row before 2000). Not run; whether the pipeline would pick them is UNKNOWN.
- The clean fingerprint changed, so the next process run of a country cleans its files again.
- No reviewer sub-agent was run on these two small commits.
