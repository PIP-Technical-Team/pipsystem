---
type: plan
title: "Rebuild the 25 files the strict check cannot verify"
date: 2026-12-21
status: active
---

# Rebuild the 25 files the strict check cannot verify

Revision 1 · December 21, 2026 · M3 step 02 · **Runs approved by Andres on
December 21, 2026** (restart prompt: live DLW downloads and shared writes,
release library unchanged, reruns after a plain fix included). Keep February 28, 2027 fixed.

**Problem.** 25 stored files fail the strict check (recompute the content
hash, compare with the recorded one) on today's R: 21 formatted files in
the older store `pip_repository/pip_data/surveys` (the 20 earlier versions
the master points to, plus the one current sample) and four raw downloads
in `dlw_repository/dlw_data` (two GPWG surveys, old and current source
version). They were written by R 4.3.1, 4.5.1 and 4.5.2
([evidence](../orchestration/outputs/pipsystem/m3-continue/20261218T204026Z-coordinator/checks.md#historical-files)).
Andres decided on December 21 to rebuild them from their source, and to
drop step 4 of the [stamp hash plan](2026-12-19-stamp-hash-r-version.md).

**Goal.** Each of the 25 has a new version whose recorded hash the strict
check reproduces today, and the source-version comparison marked NOT RUN on
December 18 is run. No other survey or master entry changes.

**Scope decision, December 21 (Andres, option A).** Step 1 found that none
of the 21 formatted files is on the test release's validation list (it
covers only the four pilot countries), so step 3 cannot take them, and
their 21 sources also fail the strict check. Rebuild only the four COL raw
downloads now (step 2). The 21 (16 non-pilot countries) are left to the M3
expansion (02, then 09), which downloads, validates and re-cleans every
country; they are recorded in `notes/m3-survey-coverage.md`. Step 3 is not
run. Evidence: `../orchestration/outputs/pipsystem/m3-continue/20261221T230229Z-coordinator/`.

## Steps

Release library as it is (stamp df67ba4, pipdata 97507a8, R 4.6.2): no
install, so no store gets an `obj-v2` record before every writer upgrades.
The coordinator runs each step itself and checks it before the next.

1. **List the scope (read-only).** Adapt the December 18
   `versions.R` and `source-versions.R` to the current master and print
   the survey IDs, countries, stores and versions of the 25, the source
   version each rebuild reads, and whether that source passes the strict
   check. *Check:* 21 + 4 rows, as on December 18.
2. **Re-download raw files (live DLW, shared write).** The four raw
   files, plus the raw source of any of the 21 that fails the strict check
   in step 1 (at most 25 downloads). Use the release tool's download
   route for exactly these source versions; if it cannot force one
   survey, add the smallest option to `tools/release-run/`, test it on
   made-up inputs, then use it. *Check:* one new version per download in
   `dlw_data`, each passing the strict check; then the NOT RUN comparison
   of old and current values (aggregate counts of identical columns only).
3. **Re-clean the surveys behind the 21 (shared write).** Record the
   master version as restore point, then
   `run-release.R process <countries> --clean-only --force --survey=<ids>`
   as in the [master repair](../orchestration/outputs/pipsystem/m3-continue/20261220T020700Z-coordinator/checks.md#master-repair-december-2021).
   *Check:* `compare-master.R <restore point>` shows only these entries
   changed; each new version passes the strict check; row count unchanged.
4. **Record.** Steps rows, `notes/m3-survey-coverage.md` exact-version
   checks, handoff, one ClickUp comment on 02.

**Stop and ask** if a step needs a survey, store or release outside this
list, a source version DLW no longer offers, an install, or a change to
numbers that is not a plain fix. A rerun of the same step after a plain fix
is covered. Stop on a share stall (process in state U) and report it.

## Dates and limits

Steps 1–4 by January 8, 2027, before 06a. Smallest working change;
installed tools only; one writer per store; one check per step.

## Gaps

- The other older-store files were not tested. Most were probably written
  by an older R, so they also fail the strict check today. The M3
  expansion (02, then 09) re-cleans every survey into the new stores,
  which replaces them; no separate action proposed.
- Rebuilt files carry `obj-v1` hashes made on R 4.6.2. They fail again
  after an R upgrade unless rewritten with stamp 0.1.1.9001; that rollout
  (push, then every writer together) is a separate gated step.
- Whether the release tool can force one raw download is UNKNOWN.
- The Windows server's R and stamp versions are UNKNOWN.
