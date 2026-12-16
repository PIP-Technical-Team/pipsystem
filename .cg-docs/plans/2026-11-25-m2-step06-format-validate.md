---
date: 2026-11-25
title: "M2 Step 06: Format and validate one survey"
status: closed  # 2026-12-16 process-reset: M2 done 2026-12-11 (roadmap.json; pull request #8); slices not rechecked
scope: Lightweight
brainstorm: .cg-docs/brainstorms/2026-11-25-m2-step06-format-validate.md
language: R
estimated-effort: small
deviation-policy: ask
artifact-schema-version: 1
tags: [m2, pipdata, validation]
---

# Plan: M2 Step 06

## Objective

Produce one fresh-session example, `experiments/m2/phase-02/step-06-format-and-validate.qmd`. Show when one survey can be saved as clean. Use synthetic inputs first; a Mac survey result is not required for fixture acceptance.

## Context

The approved brainstorm fixes the scope. Step 05 (`experiments/m2/phase-02/step-05-download-one-survey.qmd:65-71`) records readability only. The umbrella specification (`2026-10-10-m2-walking-skeleton.md:316-326`, blob `585a92a14760ca41062031c4af84108b6ddb1204`) requires validation before saving. Neither document authorizes real execution.

## Requirements

| ID | Requirement | Source |
|---|---|---|
| R1 | Use existing package rules. Preserve daily welfare, row identity and weights. | Confirmed brainstorm; umbrella Plan lines 322-326 |
| R2 | Read back both valid outputs at their saved versions. Prove invalid input makes no clean output. | Confirmed brainstorm, Requirements |
| R3 | Keep normal renders synthetic; separate real reads and writes from fixture execution. | Confirmed brainstorm, Decision |

## Implementation Steps

### 1. Establish the fixture path (R1, R3)

- **Requirements**: R1, R3
- **Tests**: Fresh-session package discovery and isolated store configuration check before loading fixture inputs.

In a fresh R session identify the actual library, versions and available entry points for `pipdata`, `pipload`, `stamp` and the fixture dependencies. Do not install, source a checkout as the installed package, or assume that a package test helper is exported. The registered `pipdata` source is evidence, not the runtime. Use `tests/testthat/test-one-survey-upstream-acceptance.R:153-239` as the reference at `c70ae403acde648aff1a49d8d3178ca0202c6064`. Use synthetic identity, source period, class, auxiliary settings and recode inputs; point all fixture reads and writes to an isolated synthetic store. Do not invoke acquisition or the release pipeline. If no compatible installed path exists, report the missing component and stop fixture execution.

### 2. Demonstrate the save decision (R1-R3)

- **Requirements**: R1, R2, R3
- **Tests**: Fixture-only render of `experiments/m2/phase-02/step-06-format-and-validate.qmd` with the valid and invalid cases below.

Validate the synthetic input through the installed package; do not set eligibility by hand. Save the valid clean table (`pip`) and metadata (`pip_meta`); reopen each at its receipt's version, never latest. Check content hashes, class and survey identity. Order expected and read-back observations by household/person key and compare the entire tables of keys, LCU/day welfare and weights. Counts and key multiplicities must match: a comparison of matching rows alone cannot pass.

For the single negative case, start with a fixture that passed input validation. Introduce non-finite welfare at the formatted-table boundary in the synthetic harness only. Leave the installed post-format validator and save decision intact. Require evidence that the validator ran and rejected non-finite welfare (`pipdata_clean_validation_error`), zero calls at every clean-save entry point, and identical actual clean catalog/version inventories before and after. An earlier rejection or unrelated error fails this test. See `test-m2-one-survey-acquire-format.R:583-605,660-665`. If the installed path cannot exercise this boundary without bypassing the validator, report the limitation, not PASS.

## Testing Strategy

After implementation authorization, render only the step document in a fresh fixture session with no real store available. Disable caching and freeze for this check. Report fixture PASS only when both cases pass. Report an unexpected package failure as FAIL with the diagnostic (omit any row values); dependent checks are NOT RUN. An expected validation rejection with both no-save proofs is a passing negative case. A partial save or failed readback is never PASS.

## Documentation Checklist

Name the installed package functions used, fixture limits, expectations and current-run result. Keep `Mac survey: NOT RUN` separate. Any future manual real-data cells must be excluded from rendering, not just hidden. Never print household rows or cache or copy microdata into Git or local storage.

## Risks & Mitigations

The approved real input is the original `COL_2010_GEIH_V02_M_V09_A_GMD_GPWG.dta` in the Step 05 network folder. First establish a supported file-to-validation path, including identity, source period, class, validation status and required auxiliary inputs. Never infer those from file readability or synthetic defaults. Ask before each real run and separately before each real write, including setup that creates storage. Verify the mounted share and keep all real outputs and staging off local disk; clean and metadata go under `/Volumes/pip/pipsystem/step-06-clean/`, never over the original. If the package combines processing and saving, obtain both approvals before that call.

## Out of Scope

No redownload, survey substitution, DLW checksum work, rule changes, data repair, deflation, pipeline run, package changes or publication. Minimal first: one document, one check, installed tools only. Ask before changing scope or design, deleting files or taking an almost irreversible action.

## Completion Contract

### Outcome

One fixture result demonstrates the valid and invalid paths. It is not acceptance of a real survey.

### Verification Surface

| ID | Evidence required | Command/artifact | Required |
|---|---|---|---|
| V1 | Complete keyed observations, units and weights; exact clean and metadata readbacks; post-format welfare rejection, zero clean calls and unchanged inventory | Fresh fixture-only render of the Step 06 QMD | yes |

## Gaps

Step 06 QMD fixture: **NOT RUN**. Mac survey: **NOT RUN**. The earlier package checks (`compound-gpid.md:37-39`) do not establish either result. Fresh R did not resolve `pipdata` or `stamp` in the libraries checked. Until a compatible installation is identified, name the missing component and retain fixture NOT RUN. The real input route is also unverified; this does not prevent a synthetic-only result.
