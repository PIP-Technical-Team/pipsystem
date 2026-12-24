---
date: 2026-12-02
title: "M2 follow-up: verify the Colombia mean and reopen its test release"
status: active
execution-report: .cg-docs/work-reports/2026-12-03-m2-colombia-test-release.md
scope: "Deep"
brainstorm: ".cg-docs/brainstorms/2026-11-24-pip-system-roadmap-agreement.md"
language: "R"
estimated-effort: "large"
deviation-policy: "ask"
artifact-schema-version: 1
phases: 3
tags: [m2, colombia, pipdata, pipaux, pipster, stamp, test-release]
---

# Plan: Verify the Colombia mean and reopen its test release

## Objective

Repair the existing package path. Prove one release before scaling to more than 2,000 surveys: one real COL 2010 GEIH income survey, GPWG, master V02, harmonization V09; one independently verified daily mean on the national 2021 PPP basis; one exact, retrievable `20260401_TEST` release. Approval covers saving this follow-up only. It does not authorize execution.

## Context

The [original M2 plan](2026-10-10-m2-walking-skeleton.md#L342-L378) remains the historical baseline. Rebuilding would discard working validation, deflation and exact-version reads without supplying the missing April inputs or reference estimate. Reconsider repair only if the existing public entry point cannot express a required dependency or exact read. Keep the smallest working path, reuse installed tools, add a check for each change, and defer safeguards that do not prevent a material loss.

| Handoff | Evidence reviewed, not rerun |
|---|---|
| Release to inputs | **Not verified; first blocked step.** `pipfun::setup_working_release()` returns release settings and locations, not approved member versions. `pipaux::update_aux_measures()` dispatches producers. Six current April version files were missing at their recorded paths. Readable retained copies do not establish admission or prove corruption. [Readback, lines 23-38](../orchestration/outputs/pipsystem/m2-step06-format-validate/20261127T204341Z-aux-readback/handoff.md#L23-L38). |
| Selection to original | **Real single-step run.** The downloaded V02/V09 `.dta` reopened without another download; its acquisition-stage version receipt was not verified. `pipdata_dlw_process()` calls `pipdata_get_gmd()` and validation and returns a status list; processing consumes the valid inventory entry, not that list as survey rows. The overview's V04/V01 setup is different. [Step 05, lines 20-28](../orchestration/outputs/pipsystem/m2-network-survey/20261125T211550Z-mac/handoff.md#L20-L28); [overview, lines 16-59](../../experiments/pip-pipeline.qmd#L16-L59). |
| Original to daily income | **Real connected run, in memory.** `pipload::read_by_format()` read 814,189 rows. `dlw_validation_engine()` reported 38 successes, one warning, no errors. `pd_cpfw_merge()` supplied settings to `pd_dlw_clean()`; `pd_validate_clean_output()` checked the result. Five zero-weight rows dropped; retained weights unchanged; annual income divided by 365 once. **Not verified:** a normal save of separate clean and metadata versions consumed together. [Real run, lines 71-94, 140-149][real]. |
| Daily income to exact deflated file | **Real connected run; last verified real handoff.** `pd_aux_attr()` supplied inputs to public `pd_deflation()`; `pipload::pip_write()` saved the result. A fresh process used `pipload::pip_read()` to reopen `19fdc340bfa8a2d7`: 814,184 rows, weight sum 43,757,484, `welfare_ppp_2021_01_02`. The run used PFW rebuilt in memory and retained CPI `ae38185bd7ff383c`, PPP `c16e62d94f46e1bc`, population `c059b971f5fc70cc`. GDP/PCE were not used; no 2005 conversion. Not a release receipt. [Real run, lines 95-149][real]. |
| Four-row engine vs two-row example | **Synthetic checks, distinct runs.** `pd_run_pipeline()` produced `a2180ec81e6e2718` using verified input copies. The teaching cell built prices, weights and two rows and called private `pd_deflate_microdata()`; its saved example was `3d0a9a990a77ef69`. The Windows fixture was `20261103` TEST, not April. None is real COL evidence. [Step 07, lines 19-29, 68-126](../../experiments/m2/phase-03/step-07-deflate-one-survey.qmd#L19-L126); [Windows correction](https://app.clickup.com/t/1gar0bknz20?comment=1700670000013382). |
| Deflated file to mean to named release | **Not verified.** No exported microdata mean found in `pipster/NAMESPACE:3-13`. `wbpip/R/md_compute_dist_stats.R:19-28` computes a weighted mean but is not an archived independent value. Fixture mean 3 is not a COL estimate. `pipfun/R/release_management.R:33-113` registers release information, not exact membership; `pipload/R/pip_read-write.R:63-78,119-134` already reopens an exact member. |

`pipdata/R/pd_run_pipeline.R:295-321,449-474,771-795` is the existing public processing entry point. Its default path starts after acquisition and ends at deflation; its TEST path takes caller-supplied recipes and asks `stamp` what must run. Supply those recipes from `pipdata`, not a notebook. The `pipdata` guides `Validating-Data.Rmd:63-96,156-199`, `Processing-Data.Rmd:83-132,168-191`, and `PIP-data-pipeline.Rmd:121-184,277-316` distinguish ingestion, cleaning, auxiliary refresh and processing. Their examples are not run evidence. Release locations and price selection are legitimate requirements; library launchers, catalog substitutes, hand-built inputs, direct formatters and scratch saves belong in tests or historical recovery records, not in the normal workflow.

## Requirements

| ID | Requirement | Source |
|----|-------------|--------|
| R1 | Match an independent estimate and set the precision rule before seeing the candidate. | User acceptance criterion 6 |
| R2 | Trace admitted April inputs, selected original, validation, clean data and metadata by version. | User criteria 2-5; real run above |
| R3 | Calculate in `pipster`; save the verified estimate separately through `pipdata` and `stamp`. | SYSTEM_DESIGN.md:186-205; original M2 plan:342-352 |
| R4 | Reopen the exact named TEST release in a fresh process without recalculation. | Original M2 plan:356-378 |
| R5 | Prove unchanged, consumed-CPI, unrelated-CPI and historical behavior in isolated storage. | User criterion 6; SYSTEM_DESIGN.md:186-225 |
| R6 | Keep one account of public calls; preserve evidence and package tests without a second engine. | User criteria 2, 7-8; AGENTS.md:149-166 |

## Implementation Steps

Dependency order: reference discovery and input identification can start together. Accepted inputs -> clean pair -> deflated survey -> verified mean -> versioned release -> mutation checks. The independent reference also gates mean acceptance.

### Records-only preflight: identify the comparator and release inputs
- **Requirements**: R1, R2
- **Tests**: Compare archived estimate metadata and precision with the required survey identity and price basis.
- **Owner:** `pipdata` release owner with the PIP estimate custodian; `pipaux` for inputs. Start with existing records only.
- **Files:** archived official PIP estimate and release metadata (exact identifier UNKNOWN); `pipaux/R/aux_{cpi,ppp,pfw}.R`; `pipfun/R/working_release.R`.
- **Test scenarios and acceptance:** record master/harmonization, income definition, population and exclusions, weights, daily units, CPI/PPP vintage and precision. For a value rounded to nearest at `d` decimals, use its documented rounding rule, at most `0.5 * 10^-d` in the same units. Do not apply that allowance to an unrounded result. Produce a cited match or name the first unmatched field. In parallel, identify exact required April inputs; distinguish the six normal metadata inputs from the four used for bounded deflation. No May defaults or substitutions.

For each of CPI, PPP, PFW, population, GDP and PCE, cite the release owner's source record linking release, input role and exact version. Identify the four deflation inputs separately. A readable file or fresh producer run cannot establish historical membership. A mismatch or absent link is NOT VERIFIED, not a successful preflight. Record it and stop dependent work. No survey processing in preflight.

## Phase 1: Establish the clean survey and metadata

### 1. Connect acquisition, validation and the clean pair
- **Requirements**: R1, R2
- **Tests**: Exact clean and metadata readback; invalid input creates no clean version.
- **Owner:** `pipaux`, then `pipdata`. **Prerequisite:** admitted inputs, isolated TEST store and separate real-run approval.
- **Files:** `pipdata/R/pipdata_dlw_process.R`, `R/pipdata_get_gmd.R`, `R/pd_process_data.R`, `R/pd_dlw_clean.R`; `pipload/R/pip_read-write.R`.
- **Tests and acceptance:** use existing producers or exact saved inputs. Reuse the verified original (SHA-256 `e3e82daeaa843d5b263c561a387795a49ca87d88bcf4ab6441be7939b33687a5`). Require a valid, available inventory row. The next process opens both clean and metadata versions and identifies their parents. Reject invalid input with no clean save or inventory growth. No manual recreation of missing parents.

## Phase 2: Verify the mean and save the release

### 2. Connect public processing to the independently saved mean
- **Requirements**: R1, R3
- **Tests**: Compare the independently saved estimate to the archived reference under V2.
- **Owner:** `pipdata` orders the work; `pipster` calculates without file access. **Prerequisite:** clean pair, settings, prices and final weights.
- **Files:** `pipdata/R/pd_run_pipeline.R`, `R/pd_deflation.R`; `pipster/R/` and its package tests. No new external dependency proposed.
- **Tests and acceptance:** select the welfare column from the result's price metadata; do not assume `welfare_2021` and `welfare_ppp_2021_01_02` are interchangeable. Save the mean with its input and calculation versions. Compare to the independent value under the preflight rule. A mismatch fails; absent reference is NOT VERIFIED.

### 3. Register and reopen the exact release
- **Requirements**: R4
- **Tests**: Fresh-process release retrieval; missing member must fail.
- **Owner:** `pipdata` assembles; `stamp` versions; `pipload` reads. **Prerequisite:** accepted mean.
- **Files:** `pipdata/R/pd_run_pipeline.R`, `pipload/R/pip_read-write.R`; versioned TEST list of release members.
- **Tests and acceptance:** in a new R process resolve the named release to its saved member list and reopen the same mean, survey, prices, settings, code/rules and decisions. A missing member fails. No selection of latest, calculation or publication.

## Phase 3: Prove selective reruns and simplify the account

### 4. Exercise one change at a time
- **Requirements**: R5
- **Tests**: V3-V6 from one baseline; inspect actual run counts and member versions.
- **Owner:** `pipdata` declares parents; `stamp` alone decides. **Prerequisite:** registered baseline and separate TEST copies.
- Before either mutation, cite the baseline dependency record and show the key of one CPI row consumed by this survey and one it did not consume. If only the table version is recorded, stop the mutation checks; return the evidence and bounded design choice to Andres. Do not implement an Open policy or count a skipped check as passed.
- **Files:** `pipdata/R/dependency_execution.R`, `stamp/R/rebuild.R`, owning package tests and execution receipts. **Tests and acceptance:** V3-V6 below. Compare actual numerical calls as well as versions. An unchanged output after needless calculation fails. A whole-table change does not identify the consumed CPI rows; do not silently select a general algorithm.

### 5. Verify notebook-independent execution
- **Requirements**: R6
- **Tests**: Run the public package workflow without notebook files; compare its receipt with the narrative.
- **Owner:** `pipsystem`. **Prerequisite:** working public calls. Keep the existing development-evidence rules in force. No instruction edit is needed for this check; the wording below is a proposal outside execution scope.
- **Files:** `experiments/pip-pipeline.qmd`; historical `experiments/m2/`; proposed edits below. **Tests and acceptance:** the package run succeeds without a QMD present. One short account shows the public calls, selected inputs, mean comparison and exact reopen. Historical errors and fixture checks remain identifiable and linked.

## Testing Strategy

Use the owning packages' existing R tests for invalid/no-output, arithmetic and storage failures. Keep fresh offline Mac and Windows evidence on the same package revisions at milestone closure. Synthetic success and a successful render never establish real acceptance. For the connected path, collect V1-V6 in TEST only.

## Documentation Checklist

Proposals only. Do not apply them as part of saving this plan.

- `AGENTS.md:149-166`: replace the per-milestone/phase/step document requirement with: "Maintain one short account of the normal public workflow in `experiments/pip-pipeline.qmd`. Production runs installed package functions; it never renders a QMD or extracts code from one. Link dated step records as historical evidence. Do not create a QMD per milestone, phase, step or failed attempt. Put calculation and failure tests in the owning package. Label each reported result by survey version, release, run and evidence type." Retain real-run approval, numerical, exact-version, invalid/no-output and FAIL/NOT RUN rules.
- `STRATEGY_BRIEF.md:54-56,94-98`: "`pipdata` orders release steps. `pipaux` supplies auxiliary data. `pipster` calculates without file access. `stamp` alone decides what reruns. `pipload` reads exact PIP outputs. `pipsystem` holds design and evidence." Keep module in stored identity; do not prescribe an Open signature or mandatory long table. Leave Decided items in `SYSTEM_DESIGN.md` unchanged.
- `compound-gpid.md:34-39`: "Use the roadmap for feature status and dated run records for acceptance. The next outcome is the independently verified real mean in a retrievable TEST release. M1 row-level change detection remains Open." Mark the original M2 registration proposal (lines 525-536) historical; do not replay it.

## Proposed Task Changes

Read-only review: roadmap lines 43-56 record six of nine features done; the charter records five. ClickUp Steps 04-06 were In review, 07 Done, 08-10 To do, with no formal blocking links on these seven tasks. No task edits or deletions are authorized.

| Existing ClickUp records | Proposed disposition and what survives |
|---|---|
| [Coordinator](https://app.clickup.com/t/1gar0bknz10), [M2](https://app.clickup.com/t/1gar0bknz1h), phase parents [1](https://app.clickup.com/t/1gar0bknz1k), [2](https://app.clickup.com/t/1gar0bknz1r), [3](https://app.clickup.com/t/1gar0bknz1w), [4](https://app.clickup.com/t/1gar0bknz22) | Keep containers and package links. Replace document counts with release evidence; no parallel milestone. |
| [Contracts](https://app.clickup.com/t/1gar0bknz1n), [stamp mechanisms](https://app.clickup.com/t/1gar0bknz1p), [engine](https://app.clickup.com/t/1gar0bknz1q) | Keep settled contracts, generic tests and engine receipts. |
| [Auxiliary inputs](https://app.clickup.com/t/1gar0bknz1t), [acquisition](https://app.clickup.com/t/1gar0bknz1u), [format/validate](https://app.clickup.com/t/1gar0bknz1v) | Rewrite acceptance in place: April admission -> exact raw -> consumed clean pair. Preserve recovery outcomes, checksum, 38/1/0 and no-output tests. Keep In review. |
| [Deflation](https://app.clickup.com/t/1gar0bknz20) | Keep Done at its actual scope; retain all three distinct result IDs above. Verify parent continuity in the connected work. |
| [Mean](https://app.clickup.com/t/1gar0bknz21), [release](https://app.clickup.com/t/1gar0bknz23), [incremental checks](https://app.clickup.com/t/1gar0bknz24) | Rewrite and reorder as preflight and steps 2-4. Preserve separately saved estimate, exact release and mutation prerequisites. |
| [Fixture path](https://app.clickup.com/t/1gar0bknz5z), [save decision](https://app.clickup.com/t/1gar0bknz60) | Merge remaining work into Step 06 package tests; archive duplicates only after linking assertions, evidence and open failures. |
| [Windows reconstruction](https://app.clickup.com/t/1gar0bknz61), [candidate comparison](https://app.clickup.com/t/1gar0bknz62) | Archive after linking Step 07 closure, Windows release correction and unresolved producer-version link. Do not delete history. |
| [Row-change decision](https://app.clickup.com/t/1gar0bknz3f) | Keep Open. Reorder before incremental acceptance if existing parents cannot distinguish consumed rows. Seek a bounded decision before general implementation. |

## Risks & Mitigations

| Risk | Response |
|---|---|
| April inputs or benchmark unavailable | Start both record searches in parallel; report the first mismatch. Do not substitute another vintage, source or self-computed mean. |
| Installed code and checkout differ | Pin integration revisions before execution. The November real run compared function bodies and rules; installed remote commit IDs were unavailable. |
| Whole-table version triggers every survey | Test actual executions for consumed and unrelated changes. Escalate the Open row-detection choice instead of waiving V5. |
| February 28, 2027 target at risk | Keep the target. Surface missing inputs, comparator and selective-rerun proof; defer wider deployment, not these checks. |

## Out of Scope

Production repair or publication; the full survey rollout; platform selection; general HIST/BIN policy; other estimates; general row-detection infrastructure. No package, governance, roadmap or ClickUp edits under this approval.

## Completion Contract

### Outcome

A fresh R process opens the exact `20260401_TEST` release and returns the independently verified Colombia mean with its data, code and survey decisions. TEST receipts show that only work affected by a change ran.

### Verification Surface

| ID | Evidence Required | Command/Artifact | Required | Phase |
|----|-------------------|------------------|----------|-------|
| V7 | Matched reference and precision rule; six admitted April inputs; exact clean and metadata pair. | Cited preflight records plus fresh-process readback of both versions and parents. Missing item blocks Phase 1. Starting a phase does not authorize a real run or retry. | yes | 1 |
| V8 | Baseline release can be opened by name, and cannot silently recover a missing member. | Fresh process given only `20260401_TEST`: verify all exact members. In a separate TEST copy make one member unavailable; require failure, no recalculation and no latest fallback. Preserve baseline. | yes | 2 |
| V1 | Each consumer identifies its real producer, version and selection. | Connected release record; no hand-created parent or V04/V01 substitution. | yes | 2 |
| V2 | Independent value, matching definitions, precision, candidate and difference. | Cited archived source and prespecified comparison; mismatch fails. | yes | 2 |
| V3 | Unchanged rerun makes zero numerical calls and reuses the estimate version. | Actual call counts and receipts, not a preview. | yes | 3 |
| V4 | Change one used CPI value in TEST; only its dependents rerun. | Receipts, unchanged acquisition/unrelated outputs, arithmetic check against known change. | yes | 3 |
| V5 | Change an unused CPI value from the same baseline. | Zero Colombia numerical calls and unchanged mean version. | yes | 3 |
| V6 | Reopen original release after both mutations. | Fresh process, original mean and parent versions, no calculation or latest fallback. | yes | final |

### Constraints

| ID | Constraint | Check |
|----|------------|-------|
| C1 | Plain package R; survey behavior from type and settings. | No rendered or extracted chunks, Colombia branch or second planner. |
| C2 | Isolated TEST only; separate approval for each real run. | Record target, installed revisions and approval scope; shared inputs unchanged. |
| C3 | Preserve Decided items and existing safeguards. | Numerical, exact-version and invalid/no-output tests plus same-revision offline Mac/Windows evidence; neither is a real comparison. |

### Boundaries
- Allowed after separate execution authority: one real survey, verified mean, retrievable release and bounded rerun evidence.
- Out of scope: production repair, publication, all-survey rollout, new platform, governing-document edits and ClickUp changes.

### Iteration Policy
1. Reopen an existing exact result before proposing recalculation.
2. Record the first failed handoff; mark dependents NOT RUN.
3. Repair only that handoff, in its owning package, under separate authority.
4. Repeat the affected check, not the whole project.

### Blocked-Stop Conditions
- Stop dependent work for an unverified required April input, unmatched survey or reference, mean mismatch, unapproved real run, non-isolated target or required Open design choice. Deviation policy: `ask`.

## Gaps and Revision Record

The trusted matching mean, complete April input admission, connected clean pair, saved mean, exact release and used/unused CPI receipts are not verified. The general row-change mechanism remains Open. First executable task after separate instruction: `pipdata` release owner and PIP estimate custodian inspect archived records, without a survey run. Proof: cited match, definitions and precision, or the first mismatch named explicitly. No new design decision is needed to begin that records check.

Review checkout: `pipsystem` on `main`, observed HEAD moved from `9b0569d79405d9a95b8721eb631ae83bc75c683e` to `b444d8e1d6e8e3768e0299beb947a95b9b6dc076`; review included uncommitted records. Inspected package revisions below are not installed runtime identities. `pipaux` and `pipdata` had local changes. The separate December fixture used `pipdata` `4bb0ac74c663039c6124483789b4cf30e0485f27` and `stamp` `95890411e8bf9db842593c2b0ab68ec4f2a66b25`; historical download used `dlw` `b10f184ec68366fbb20f1a7c4454847dd33abe63`.

| First package | First revision | Second package | Second revision |
|---------|----------|---------|----------|
| pipdata | `c70ae403acde648aff1a49d8d3178ca0202c6064` | pipaux | `5f5e8531592ca7668b33bbd23564ef90f1c8c688` |
| stamp | `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d` | pipster | `828064e406e07e711c34d2ba725746e367d35f9b` |
| pipload | `4ef0d90a974cb6ff0725da69373bde421dd04ad5` | pipfun | `7d534516a8c17c33d537681610eccd4c29211762` |
| wbpip | `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` | metapip | `c4be592ac9008749dcb13627510ac24ccbeea2ed` |
| pipfaker | `5070978187e569bf8815e6514657d9ac57145942` | pipapi | `123f260b4802ff212c3df65097a42146417041d0` |

[real]: ../orchestration/outputs/pipdata/m2-mac-one-survey/20261130T223217Z-one-survey/handoff.md#L51-L149
