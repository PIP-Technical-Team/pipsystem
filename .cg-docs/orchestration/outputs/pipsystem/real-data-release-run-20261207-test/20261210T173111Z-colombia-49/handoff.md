---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261210T173111Z-colombia-49
status: partial
updated: 2026-12-10T19:20:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 876e7a1 (before the commit that holds this update; start 3c9b801a58e384ba4cd14c1a19eae89be5ce8911)
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (phase 5: step 9 PASS for 49 files; step 10 20 PASS, 6 FAIL; F25 fixed)
next: continue building the process. The 6 FAIL years are postponed (Andres). The next full Colombia run cleans every file once more, then no more (F25).
---

# Release run 20261207_TEST: all of Colombia (eighth real run)

ClickUp: subtask `1gar0bkpawp`. Continues `20261210T164036Z-seventh-run-success`.

Andres, in chat on 2026-12-10: "Colombia run: approved once, all 49 files.
Compare all years. No no-write check before the run."

## Summary

1. Eighth real run, started once: **PARTIAL**, 147 of 150 steps succeeded.
   All 49 Colombia files in the shared list now have metadata and a
   price-adjusted file. The 3 errors are F16 (known).
2. Comparison with published PIP, 26 years: **20 PASS, 6 FAIL, 0 NOT RUN**.
   FAIL: 1992, 1996, 1999, 2000, 2001, 2020.
3. In every FAIL year, the CPI × PPP factor matches published exactly. The
   gap is in the welfare data or weights. Cause UNKNOWN.
4. Complexity review: "partly overcomplicated"; report
   `outputs/pipsystem/process-complexity-assessment/20261210T173116Z-opus/handoff.md`.

## Repositories

| Repo | Path | Branch | Full SHA | Uncommitted |
|---|---|---|---|---|
| pipsystem | `/Users/acastanedaa/Developer/pip/pipsystem` | `feat/release-run-20261207` | run at `3c9b801a58e384ba4cd14c1a19eae89be5ce8911` | `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not mine, not used) |
| pipdata (installed) | run library | `feat/process-what-we-have` | `a01cb960474afce53a9de877b9b3cb560b7f53c0` (installed `RemoteSha`; run checkout same SHA, clean) | none |
| stamp (installed) | run library | not read | `df67ba4b5a8ce37990a14acd008fbdbad62e1c97` (installed `RemoteSha`) | not applicable |
| wbpip (installed) | run library | not read | `fd2c687ed527ebe33d0a7addf9859f72f71ff39f` (installed `RemoteSha`) | not applicable |

## Run

`Rscript --no-init-file tools/release-run/run-release.R process COL --bootstrap`
Log `process-COL-20261210T173111Z.log` (temp share
`kilo_temp/release-run-20261207/`). 17:31:11 to 18:43:36 UTC, exit 0. The
price step began about 18:18 (file times in `pip_deflated`).

Result line: "run=0de581a3210c1ae969ef1d6f2aed4c46: partial selected=150,
attempted=150, succeeded=147, failed=3, skipped=0, cached=0, blocked=0,
warnings=0, errors=3". 150 = 52 clean + 49 metadata + 49 price.

Errors, all of them, one message:

| Message | Step | Files |
|---|---|---|
| `gd_type_miss: There is no gd_type variable` | clean | `COL_1980_ENH_v01_M_v01_A_GMD_GROUP`, `COL_1988_…`, `COL_1989_…` |

Diagnosis (read only): `get_gd_type()` aborts when the survey has no
`gd_type` attribute (pipdata `R/pd_wbpip_clean.R:90-101`). The class is in
the clean step's recoverable list, so the run goes on
(`R/pipeline_stage_cores.R:132-135`). Same as F16 in every earlier run.
None of the three years is published. `COL_1991_ENH_INC_GROUP` passed.

Writes: 48 metadata files and 48 price-adjusted files saved; 2023 skipped
(unchanged). 53 versions each of the shared list and the release
inventory. Last versions: shared list `575b3bb111e3ee98`, release
inventory `d2a4f3f30c8645ab`. No "EACCES", no "permission denied".
R warnings: no primary key on the shared list (twice); file locking not
supported on the share, "Use one writer at a time".

End report: "PFW lists 30 surveys; 27 processed. In PFW and not
processed: 3" (1980, 1988, 1989; status `in_pfw_not_available`).

## Comparison with published PIP (step 10)

`compare-published-COL.R`, now all years (one-year version kept as
`compare-published-COL-2023-only-20261210.R`). Rule: column
`welfare_ppp_2021_01_02`, file GPWG else HIST, version from the shared
list, PASS at |relative difference| ≤ 0.01%. Check before the run (log
`compare-published-COL-check-20261210T173249Z.log`): 2023 PASS -0.008567%,
25 NOT RUN, as expected. Result log
`compare-published-COL-20261210T184413Z.log`:

| Year | File | Rel. diff. % | Result |
|---|---|---|---|
| 1992 | ENH HIST | -0.071598 | FAIL |
| 1996 | ENH HIST | -0.107795 | FAIL |
| 1999 | ENH HIST | -0.138578 | FAIL |
| 2000 | ENH HIST | -0.200628 | FAIL |
| 2001 | ECH GPWG | -0.105917 | FAIL |
| 2002 | ECH GPWG | -0.007819 | PASS |
| 2003 | ECH GPWG | -0.008947 | PASS |
| 2004 | ECH GPWG | -0.004254 | PASS |
| 2005 | ECH GPWG | -0.003727 | PASS |
| 2008 | GEIH GPWG | -0.009318 | PASS |
| 2009 | GEIH GPWG | -0.007934 | PASS |
| 2010 | GEIH GPWG | -0.005605 | PASS |
| 2011 | GEIH GPWG | -0.004105 | PASS |
| 2012 | GEIH GPWG | -0.006173 | PASS |
| 2013 | GEIH GPWG | -0.005859 | PASS |
| 2014 | GEIH GPWG | -0.006493 | PASS |
| 2015 | GEIH GPWG | -0.006113 | PASS |
| 2016 | GEIH GPWG | -0.006868 | PASS |
| 2017 | GEIH GPWG | -0.007024 | PASS |
| 2018 | GEIH GPWG | -0.006864 | PASS |
| 2019 | GEIH GPWG | -0.007719 | PASS |
| 2020 | GEIH GPWG | -0.033600 | FAIL |
| 2021 | GEIH GPWG | -0.007530 | PASS |
| 2022 | GEIH GPWG | -0.008208 | PASS |
| 2023 | GEIH GPWG | -0.008567 | PASS |
| 2024 | GEIH GPWG | -0.007541 | PASS |

Versions and means are in the log.

Read-only split of the gap (`diagnose-compare-fail.R`, log
`diagnose-compare-fail-20261210T184604Z.log`; 6 FAIL years, 2019, 2023):
- Price part 0.0000% in all 8: mean(welfare_lcu)/mean(welfare_ppp) equals
  published cpi × ppp (unit constant from 2023 = 1); the factor is the same
  for every row of a file. So the gap is in welfare or weights.
- No missing weight or welfare. Dropping welfare ≤ 0 makes the gap +0.4%
  to +7.9%, so published keeps those rows; ruled out.
- Every year, PASS or FAIL, is below published. UNKNOWN why.

## Update, 2026-12-10 19:20 UTC: Andres's decisions, FAIL diagnosis, F25

Andres, in chat: approves reruns after a plain fix ("This approval applies
to all reruns"); asks to fix F25; asks to diagnose the 6 FAIL years read
only and, if nothing is found, note it and move on.

**FAIL years, second test** (`diagnose-fail-versions.R`, log
`diagnose-fail-versions-20261210T190148Z.log`), read only:
- Cleaning lost nothing: the raw file's weighted mean equals ours exactly
  (raw is yearly, ours daily, ratio 365.0000). Rows dropped had no usable
  welfare or weight.
- An older version does not match either: 2001 V03/V04 about -4.1%, V05
  +0.36%; 2020 V01 -2.4%, V02/V03 +0.92% (computed from the log's ratios
  with our price factor). HIST years have one version only.
- PFW has no version column, so the version is not PFW's choice.
- Cause still UNKNOWN. Postponed as Andres asked.

**F25 fixed.** Cause (`diagnose-f25.R`, log `diagnose-f25-20261210T190325Z.log`):
for `COL_2023_GEIH_INC_GPWG`, the build record and the plan agree on
version `8682cf8f1f999284` and hash `8557c92f3dc5cb2a`; only the path
differs (`/Volumes/pip-1/…/COL_2023_GEIH_INC_GPWG.qs2` recorded by the Mac
run, `\\w1wbgencifs01/pip/…/col_2023_geih_inc_gpwg.qs2` in the stamp
catalog). The clean fingerprint included the path
(`R/dependency_inputs.R:656-662` at `a01cb96`), so every run saw
`output_drift`. The metadata and price steps use version and hash only.

Fix: pipdata `2949f67b4f2d01c3a7b16e000718d5ceb8c11ea7`, pushed to
`feat/process-what-we-have`: the clean fingerprints leave out `path`. New
test in `test-reconcile-pip-inventory.R` (Mac and Windows address give the
same fingerprint; a new version gives another). Tests: that file 22,
`test-pd-run-pipeline.R` 23, `test-dependency-inputs.R` 14; 0 failed, 0
errors. Installed (receipt `2949f67…`); pinned in `install-main.R`
(pipsystem `876e7a1`).

Check on real data: rerun of one survey (covered by the rerun approval),
log `process-COL-one-survey-20261210T190747Z.log`, 19:07:47 to 19:10:04
UTC, exit 0: "success selected=3, attempted=3, succeeded=3, failed=0 …
errors=0"; 3 "Skip save", 6 "Saved" (list checkpoints). Then the read-only
plan (`plan-one-survey-20261210T191010Z.log`): 3 steps, all action `none`,
0 reasons. **PASS.** Before the fix, the same plan gave `output_drift`.

The other 48 files still carry the old fingerprint in the build record:
the next full Colombia run cleans them once more (about 24 minutes), then
no more. Not run.

## Evidence for Open items (proposals, not applied)

- Fingerprint coverage is Open (`SYSTEM_DESIGN.md:219`). Proposal: say
  that a file's address is not part of any fingerprint; version and
  content hash identify a stored file (F25, and the same address issue
  fixed in `6a6bc5b`).

## Gaps

- UNKNOWN: cause of the 6 FAIL gaps and of the small negative gap in all
  years. Not checked: whether published PIP used another version of the
  file (D5 picks the newest), other weights, or another welfare cleaning.
- Which file stands for a year (GPWG, else HIST) is my choice, not taken
  from PFW. The ALL files were not compared.
- F16 still refuses the 1980, 1988, 1989 GROUP files.
- F25: shown for one survey only. NOT RUN: a full Colombia run after the
  fix (expected: one more re-clean of 48 files, then none).
- The full pipdata suite was not run (touched files and neighbours only).
- 53 versions of each list in one run; the review's open point on how often
  checkpoints save stands.
- The first try of `diagnose-compare-fail.R` failed on my own variable
  name (`pip_id`, also a column); fixed, log `…184528Z`.
- Temp share folder `kilo_temp/release-run-20261207/`: keep until the
  release run is closed.
- ClickUp: comments "Progress 20" (id `1700670000040468`) and "Progress 21" (id `1700670000040530`) on `1gar0bkpawp`; status left "in progress".
