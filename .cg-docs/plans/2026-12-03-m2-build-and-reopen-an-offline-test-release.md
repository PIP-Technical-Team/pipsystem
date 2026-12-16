---
date: 2026-12-03
title: "Build and reopen an offline TEST release"
status: closed  # 2026-12-16 process-reset: M2 done 2026-12-11 (roadmap.json; pull request #8); slices not rechecked
scope: "Standard"
brainstorm: null
language: "R"
estimated-effort: "medium"
deviation-policy: "autonomous"
artifact-schema-version: 1
execution-report: .cg-docs/work-reports/2026-12-07-m2-build-and-reopen-an-offline-test-release-2.md
current-phase: 1
phases: 4
tags: [m2, offline, release, synthetic]
---

# Plan: Build and reopen an offline TEST release

## Objective
Build a release through the public package workflow. Prove exact readback and selective recalculation with small synthetic surveys. This tests software, not Colombia's mean.

## Context
The December 2 Colombia plan and December 3 records-only report are background only. Do not run, edit, relax or complete that plan. Existing starting points: `pipdata/R/pd_run_pipeline.R:274` (runner), `experiments/pip-pipeline.qmd:386,451` (fixture and clean workflow), `compound-gpid.md:23-39` (owners and Open row-change question). Reuse the installed auxiliary-save pattern, not its data (`.cg-docs/plans/2026-11-20-m2-installed-auxiliary-save-proof.md`).

Planning baseline (`git rev-parse --show-toplevel HEAD`; `git status --short --branch --untracked-files=all`; registered paths in `tools/pipsys/packages.csv:2-7`):

| Checkout | Existing branch | Full revision | Existing edits |
|---|---|---|---|
| pipsystem | main | db9f04a9d80d1064ebda227ddba64b174bcc75a6 | Colombia plan modified before this plan; preserve |
| pipdata | fix/m2-cpi-admission-checkpoint | ca2e210faab2e578bc2bae244ff628a12f4355a9 | none reported |
| pipster | PROD | 828064e406e07e711c34d2ba725746e367d35f9b | none reported |
| pipload | feat/m2-stamp-adapter | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 | none reported |
| pipaux | fix/m2-aux-validator-checkpoint | 456cdd4bbb038f5df342754db1118b0d6c6ff3ee | none reported |
| stamp | ready_cran | db1b29cd248a3a6cb737c71db176ae6bd76d2a1d | none reported |

## Requirements
| ID | Requirement | Source |
|---|---|---|
| R1 | One survey through acquisition, validation, clean pair and price adjustment; invalid input writes nothing. | Approved contract V1-V2 |
| R2 | Save a distinct TEST release; reopen exact mean and inputs by name, never latest. | V3-V4 |
| R3 | Count actual work and compare versions for three independent changes from baseline. | V5 |
| R4 | Add a second survey only after one-survey checks pass. | V6 |
| R5 | Comparable offline platform evidence, reviewed phases and sanitized report. | V7 |

## Implementation Steps
Start with the smallest public path. Use installed tools; one focused check per change. Run existing relevant offline tests before making changes. Keep an already working path unchanged. No second engine, new general design or mandatory notebook.

## Phase 1: Connect one survey
### 1. Check existing behavior, then connect the missing calls
- **Requirements**: R1, R5
- **Files**: `pipaux` and `pipdata` public functions under `R/` and their `tests/testthat/`; `pipload` exact reader.
- **Tests**: Start with the L-aux CPI/PPP/PFW fixture and pipeline guard tests. Extend the owning offline integration test only where proof is missing.
- **Details:** Confirm installed package sources match the intended working code in both parent and child R processes. Use the permitted isolated TEST store. Supply all needed auxiliary rows through `pipaux`. Replace only the `dlw` download with synthetic survey data. Run real validation, cleaning and price adjustment through `pipdata`.
- **Acceptance criteria**: In fresh R reopen clean and metadata by exact version and resolve their input references. Check adjusted welfare against a hand calculation with a non-unit price factor. For a separate invalid survey ID require the specific missing-weight rejection, not an unrelated exception. Compare before/after files and versions: no new, replaced or partial clean, metadata, adjusted, mean or release outputs. Distinguish required acquisition/validation diagnostics from products; if the existing contract requires a persisted record that violates the approved no-output gate, report the conflict, not PASS.

## Phase 2: Save and reopen the named release
### 2. Calculate the mean and register exact members
- **Requirements**: R2
- **Tests**: `pipdata/tests/testthat/` installed-package release integration; real `pipster` calculation. Before building, independently list required survey/module, used auxiliary inputs, clean and paired metadata, adjusted welfare and mean; capture exact versions from producer saves and verify all release members or transitive input links against that list.
- **Files**: `pipdata`, `pipster`, `pipload` public calls and owner tests; `stamp` version storage. Choose a previously unused valid TEST name in the isolated store, never `20260401_TEST`. Submit the full request via `pipdata::pd_run_pipeline(..., recipes = ...)`, not its legacy selector (`pipdata/R/pd_run_pipeline.R:310-384`). Pass the actual saved clean pair into the package-owned adjustment and route its output to a package-owned real `pipster` mean. If missing, connect these paths in their owners within Decided contracts; never preselect work in the test or bypass recipe restrictions. `stamp` alone decides reruns.
- **Tests and acceptance:** Arrange the Phase 1 inputs to give adjusted welfare 2 and 8 with final weights 1 and 2. `pipdata` orders the calls, `pipster` computes; save actual output (mean 6), member versions and input references through existing package interfaces. Do not inject the expected mean or adjusted data.
### 3. Read without calculating
- **Requirements**: R2
- **Tests**: In an independent store copy, save release B with different inputs, mean and exact versions alongside A. Fresh readers must distinguish A and B and reject an unknown name. After removing A's pinned member only in the damage copy, B must still read correctly.
- **Files**: `pipload` reader and owner test, `pipdata` integration test. Start `Rscript --vanilla` with only installed packages, store configuration and the release name; no saved workspace, supplied version list or writer objects.
- **Tests and acceptance:** Compare the returned value, member IDs, versions and resolved inputs with the writer's expected record outside the reader. Observe zero calculation calls. In a separate physical copy remove only one generated pinned member, leave a newer readable version, and require a missing-member error naming the missing member; no fallback or repair.

## Phase 3: Measure one-survey reruns
### 4. Replay three independent cases
- **Requirements**: R3
- **Tests**: For each price edit read back the new CPI version, key and value through the public API. Show from baseline inputs which key was used. Reopen A by name inside each mutated copy as well as the untouched baseline. For all count tests including fresh readers, observe actual executor-to-calculation invocations outside the locked recipe body; verify the observer sees a known real invocation in the same process setup, clear only the count before measurement, and do not change the observer between runs. Unobservable counts are NOT RUN.
- **Files**: `pipdata/tests/testthat/` for integration, existing `stamp` planner, calculation functions in their owning packages. Close the successful store and keep it unchanged. Make three independent copies; verify reads and writes resolve inside each copy, not the original.
- **Tests and acceptance:** Count calls at actual calculation entry points without replacing their results. Confirm counters fire in the initial build. Record by step and survey: expected and observed counts, before/after output versions, numerical result. No change: zero calls, same versions. Change one used CPI price: only price adjustment and dependent mean run once each; verify independently calculated new values and versions. Change one unused CPI price: zero survey calculations and unchanged survey output versions. Track auxiliary versions separately. After both mutations reopen the baseline by name and compare all original pins and values. Do not tune a general row-change rule to make these fixtures pass.

## Phase 4: Isolate two surveys
### 5. Change one survey and close the evidence
- **Requirements**: R4, R5
- **Tests**: Build and reopen both survey baselines. Change one source at the simulated download boundary, predict its new adjusted values, mean, affected steps and call counts from the fixture before replay. Submit both complete requests unforced; compare both with the recorded predictions and original pins.
- **Files**: extend the same `pipdata` integration test, not a parallel workflow. Use two distinct valid synthetic survey IDs. Change one survey input only.
- **Tests and acceptance:** The affected survey changes as independently predicted. The other has zero calculation calls and unchanged versions and values. Run eligible checks on macOS and Windows using identical package source, including uncommitted changes. Report platform gaps without blocking independent checks.

## Testing Strategy
Use targeted `testthat` files and clean-process installed-package checks. Record commands, loaded package paths/versions, source revisions and patch identities, fixture inputs, counts, actual errors, and expected/observed pins and values. No skip counts as a pass. Close each eligible phase with review, `/cg-fix-triage P0 P1 P2 P3`, then `/cg-review mode:verify`; rerun affected tests after fixes. Do not advance dependent work with unresolved findings.

## Documentation Checklist
Keep fixture-only public calls and results in the existing development evidence documents where applicable; those documents describe, not drive, execution. Start a new sanitized hub handoff per `.cg-docs/orchestration/CONTRACT.md`; save a separate run-specific `.cg-docs/work-reports/` report. Include changes by package, decisions and reasons (including workers), findings/fixes/rechecks, platform matrix, gaps, and exact next action. Never overwrite an earlier run.

## Risks & Mitigations
| Risk | Check |
|---|---|
| Wrong checkout or stale installed code | Verify registered roots, branches, revisions, loaded libraries and existing edits before use. |
| Read succeeds from latest or from original store | Exercise a newer alternative in a physically separate, isolated missing-member copy. |
| Same numbers hide unnecessary work | Count real calls and compare versions, not just values or planner messages. |
| Change depends on Open M1 R1 | Preserve failing case; do independent work without deciding the rule. |

## Out of Scope
Real-data runs or retries, live downloads, official means, April inputs, old QA/clean-cache inputs, production writes, publication, commits, checkout changes, ClickUp/roadmap changes, governing-document edits and Open design decisions.

## Completion Contract
### Outcome
One named synthetic release reopens exactly without recalculation. Measured changes demonstrate which work reruns for one survey and, once eligible, two surveys.

### Verification Surface
| ID | Evidence Required | Command/Artifact | Required |
|---|---|---|---|
| V1 | Exact clean pair, input IDs and adjusted values | Phase 1 fresh-R test | yes |
| V2 | Invalid input, no output | Error and store before/after | yes |
| V3 | Weighted mean 6 | Public calculation and saved mean | yes |
| V4 | Exact reopen; missing pin fails; no calculation | Phase 2 child-process tests | yes |
| V5 | Three counts/version comparisons and intact baseline | Phase 3 results table | yes |
| V6 | Independent second survey | Phase 4 counts/versions/values | yes |
| V7 | Platform evidence and verified review fixes | Run report and handoff | yes |

### Constraints
| ID | Constraint | Check |
|---|---|---|
| C1 | Existing public path, owners and installed tools | One check per change; no notebook prerequisite or PIP logic in `stamp` |
| C2 | Offline synthetic storage only | Verify permitted scratch, roots and TEST target before writes |
| C3 | Preserve work | Compare initial/final Git state; never revert, stash or switch |

### Boundaries
- Allowed: registered package changes, isolated offline tests, reviews, fixes and evidence only.
- Out of scope: all exclusions above; do not seek wider authority to obtain a pass.

### Iteration Policy
1. Use goal mode for all eligible phases; make reversible in-scope decisions and record the reason without asking.
2. Prefer independent internal workers for disjoint tasks, one writer per file set; verify their evidence in the target checkout.
3. Resolve all P0-P3 findings, verify and record the gate before the next dependent phase. Label every check PASS, FAIL or NOT RUN with evidence or reason.

### Blocked-Stop Conditions
- Stop on wrong hub root or branch; never switch. Stop affected work on package mismatch, conflicting edits, unavailable approved storage, permission denial or a required unapproved gate. Finish independent authorized checks and reporting.
- If row-level behavior needs an Open decision, show the failing case, counts, versions and source lines; do not implement a general rule. Mark dependent checks NOT RUN. Do not mark an unverified release complete.

## Gaps
Runtime checks and Windows availability are not established during planning. All V1-V7 execution checks start NOT RUN.

Report each check by host with revision and patch identity. If either host is unavailable or sources differ, report partial; cross-platform verification pending. If a one-survey gate prevents V6, report partial; two-survey verification pending. Report completion of independent work separately from completion of the contract.
