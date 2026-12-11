---
date: 2026-12-10
title: "Finish the M2 walking skeleton: mean, release record, rerun checks"
status: closed  # 2026-12-11; V1, V2, V3 PASS (handoff .cg-docs/orchestration/outputs/pipsystem/m2-rerun-checks/20261211T170303Z-code/handoff.md)
scope: "Standard"
brainstorm: null
language: "R"
estimated-effort: "medium"
deviation-policy: "autonomous"
artifact-schema-version: 1
phases: 3
tags: [m2, walking-skeleton, pipdata, pipster, mean, release-record, reruns]
completed-phases: [1, 2, 3]
current-phase: 3
---

# Plan: Finish the M2 walking skeleton

## Objective

Close the last three M2 features (`roadmap.json:54-56`) on release
`20261207_TEST`, Colombia, in their smallest working form: save each survey's
mean, record what the release uses, show that a rerun redoes only what changed.

## Context

Follows `2026-12-08-m2-process-what-we-have.md` (closed); replaces steps 8-10
of `2026-10-10-m2-walking-skeleton.md:342-378` ("old plan"). Read
2026-12-10, clean: pipdata
`2949f67b4f2d01c3a7b16e000718d5ceb8c11ea7` (pull request 47, open; work goes
there), stamp `df67ba4b5a8ce37990a14acd008fbdbad62e1c97`, pipster
`1a3555647f7389f0e7e19ac24abba959181970e0` (a branch, not `PROD`).

- Colombia: 49 files price-adjusted; 20 of 26 published years match; 6 FAIL
  postponed (handoff `20261210T173111Z-colombia-49`:25-31).
- pipster has `pipmd_mean()` (`R/pipmd_mean.R:11-46`); pipdata has no mean
  step (`R/dependency_contract.R:2`).
- stamp's request mode needs the parent in the same store with a saved
  checksum; price-adjusted files have neither (`R/execution_state.R:45,206`;
  `R/aaa.R:212`). Plain mode takes a parent from any store but sees input
  changes only (`R/version_store.R:1624-1632`; `SYSTEM_DESIGN.md:413`).
- The release inventory copies the whole shared list
  (`R/dependency_manifest.R:411-417`); its content is Open
  (`notes/survey-data-flow.md:145-153`).

**Needs Andres:** D1 to D3; the first real run of each new stage; the
no-change run of step 3; design, roadmap or charter changes; pushes, merges.
Reruns after a plain fix are approved. All else: proceed.

| Decision | Recommended | Other option |
|---|---|---|
| D1. Release record | A new small table; the release inventory stays. | Cut the release inventory (every checkpoint changes). |
| D2. Changed mean function | Not detected in M2; old check T4 goes to Later. | Request mode: re-save 49 files with checksums. |
| D3. Entry point (`SYSTEM_DESIGN.md:341`: one) | The run script calls the new functions for now. | Call them from `pd_run_pipeline()`. |

## Requirements

| ID | Requirement | Source |
|----|-------------|--------|
| R1 | pipster computes the mean; pipdata saves each result through stamp. | old plan:140; `SYSTEM_DESIGN.md:182,339` |
| R2 | The release is a list of exact stamp versions; files are read through it. | old plan:141; `SYSTEM_DESIGN.md:254` |
| R3 | Unchanged work is skipped; a changed input redoes only what uses it. | old plan:142; `SYSTEM_DESIGN.md:202` |

## Implementation Steps

## Phase 1: Mean

### 1. Save each survey's mean
- **Requirements**: R1
- **Files**: pipdata (owner): new `R/pd_survey_means.R`, `DESCRIPTION`,
  `NAMESPACE`; pipsystem: `tools/release-run/install-main.R`, `run-release.R`.
- **Details**: `pd_survey_means(countries = NULL)`. For each file with a
  price-adjusted version in the shared list: read that version
  (`pipload::pip_read()`), call `pipster::pipmd_mean()` per `welfare_ppp_*`
  column with `weight`, save one table (`pip_id`, `ppp_column`, `mean`) with
  `stamp::st_save()` in a new store, `pip_means`; `parents`: the
  price-adjusted file and version. Compute only when no mean is saved
  (`st_latest()`) or `st_is_stale()` is TRUE. GROUP files: listed, not
  computed. A failed file is recorded; the rest go on. Pin pipster by SHA,
  installed before pipdata (`install-main.R:38-40`). New stage `means`.
- **Test Scenarios**: happy: welfare `c(1, 3)`, weights `c(1, 3)` saves 2.5;
  a second call computes nothing. Edge: a new parent version computes again.
  Error: a file without `weight` is recorded.
- **Tests**: new `tests/testthat/test-pd-survey-means.R`.
- **Acceptance criteria**: Colombia: `compare-published-COL.R` reads the
  saved means: same 20 PASS, 6 FAIL as log `…20261210T184413Z.log`. Andres
  approves the first `means COL` run.

## Phase 2: Release record

### 2. Record the release and read through the record
- **Requirements**: R2
- **Files**: pipdata (owner): new `R/pd_release_record.R`, `NAMESPACE`;
  pipsystem: `run-release.R`.
- **Details**: `pd_release_record(countries = NULL)` saves one table through
  stamp in the release's inventory store: one row per file (`pip_id`,
  `kind`, `alias`, `version_id`, `content_hash`) for the cleaned data,
  metadata, price-adjusted file and mean of each processed file of a survey
  in this release's PFW, plus CPI, PPP, population and PFW.
  `pd_release_read(pip_id, kind, record_version = NULL)` reads exactly the
  recorded version; outside the record, or version missing, it stops and
  never reads the newest file instead. New stage `record`.
- **Test Scenarios**: happy: write the record, read through it. Edge: after
  a newer file version and a second record, the first record returns the
  first content. Error: a survey outside the record stops.
- **Tests**: new `tests/testthat/test-pd-release-record.R`.
- **Acceptance criteria**: Colombia: the comparison reads every mean through
  `pd_release_read()`: same 20 PASS, 6 FAIL; a Brazil survey stops. Andres
  answers D1 and approves the first `record COL` run.

## Phase 3: Rerun checks

### 3. Show that a rerun redoes only what changed
- **Requirements**: R3
- **Files**: pipsystem (owner): logs on the temp share; no package code.
- **Details**: (1) *Nothing changed*, real data: after the full Colombia
  rerun F25 left pending (approved), run `process`, `means`, `record` again:
  no step runs, no survey or mean file is saved; count the list versions
  saved. (2) *One CPI value changed*: the existing fixture tests
  (`test-pd-run-pipeline.R:1604,1971`), run and recorded. (3) *Old state
  readable*: step 2's edge scenario.
- **Test Scenarios**: as listed; a check that cannot run is NOT RUN.
- **Tests**: `test-pd-run-pipeline.R`; step 2's test file.
- **Acceptance criteria**: each check has a result and a log. Andres
  approves the no-change real run of check 1.

## Testing Strategy

Touched test files while working; the full pipdata suite once before pull
request 47 is updated (baseline: 45 known errors; closed plan:496).

## Documentation Checklist

- roxygen for the three functions; Open-item proposals go into the handoff.

## Risks & Mitigations

| Risk | Mitigation |
|---|---|
| A changed mean function leaves saved means in place (D2). | pipster is pinned by SHA; when the pin changes, report and ask. |
| Means of the 6 FAIL years are saved as they are. | TEST release; the comparison guards what leaves the team. |
| pipster's mean is on a branch, not in `PROD`. | Pin the SHA; the merge is Andres's. |

## Out of Scope

The 6 FAIL years; F16 GROUP files; other countries and statistics; the API.

## Later

Old checks T4 to T10, T12 (old plan:465-476); request mode for the mean; mean
staleness on Windows (parents are found by address); GROUP and subnational
means; final table contents (`SYSTEM_DESIGN.md:182,264`); how often lists
are saved.

## Completion Contract

### Outcome
`20261207_TEST` has a saved mean per Colombia micro-data file, a record that
pins every file it uses, and three rerun checks with a result.

### Verification Surface
| ID | Evidence Required | Command/Artifact | Required |
|----|-------------------|------------------|----------|
| V1 | Mean test passes; saved means equal the eighth run's | test file; comparison log | yes |
| V2 | Record test passes; comparison through the record | test file; comparison log | yes |
| V3 | Three rerun checks, each PASS, FAIL or NOT RUN | logs, step 3 | yes |

### Constraints
| ID | Constraint | Check |
|----|------------|-------|
| C1 | stamp decides what is current; pipster reads and saves nothing. | Review of the new files |
| C2 | No existing assertion loosened; no unapproved real run. | `git diff` of `tests/`; handoff |

### Boundaries
- Allowed: the files of steps 1-3; local commits. Not allowed:
  `SYSTEM_DESIGN.md`, `roadmap.json`, the release inventory.

### Iteration Policy
1. Plain fault: fix, rerun, go on; after two tries on one step, report.

### Blocked-Stop Conditions
- A decision or approval is missing (other steps go on); the share is
  unreachable; a checkout has another SHA or conflicting changes.

## Gaps

- NOT RUN: plain mode with a parent in another store (read in stamp's
  source only). First task of step 1.
- Provisional: the mean table and the record. Columns are `welfare_ppp_*`,
  not the Decided `welfare_YYYY` (`SYSTEM_DESIGN.md:416`).
- Module choice is Open (`SYSTEM_DESIGN.md:133`): every processed file is listed.
- `roadmap.json` still links the three features to the old plan.
