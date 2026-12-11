---
date: 2026-11-25
title: "M2 Step 06: Format and validate one survey"
status: decided
scope: "Lightweight"
artifact-schema-version: 1
chosen-approach: "Fixture first, with a dedicated network output folder"
tags: [m2, pipdata, survey-validation]
---

# M2 Step 06: Format and validate one survey

## Context

Step 05 records a successful file-read check, not survey validation (`experiments/m2/phase-02/step-05-download-one-survey.qmd:65-71`). The only real input is the read-only `COL_2010_GEIH_V02_M_V09_A_GMD_GPWG.dta` in the Step 05 network folder. No download, substitution, DLW checksum work, deflation or pipeline run belongs in Step 06. The umbrella Plan (blob `585a92a14760ca41062031c4af84108b6ddb1204`, lines 316-326) specifies behavior; it does not authorize execution.

## Requirements

Demonstrate one outcome in a fresh R session using synthetic inputs and an isolated fixture store. A valid fixture passes the existing validation rules. Check local-currency welfare per day and the weight for each observation. Reopen the clean survey and its metadata with their own saved version IDs, not the latest versions. An invalid fixture must cause zero clean-save calls and leave the clean version inventory unchanged. An error message alone does not establish this.

Reuse `pipdata` at the registered source checkout inspected at `c70ae403acde648aff1a49d8d3178ca0202c6064`: `R/pd_dlw_clean.R:70-75,134-170,190-205,636-654`; `tests/testthat/test-one-survey-upstream-acceptance.R:183-239`; `tests/testthat/test-m2-one-survey-acquire-format.R:397,546,583`. Keep cleaning rules in the package. Do not repair invalid values or remove rows to obtain a pass.

## Approaches Considered

### Approach 1: Dedicated network output folder

Keep clean data and metadata separate from the original and from other tests. A future approved real write must target the confirmed network folder, with no local fallback.

### Approach 2: Existing approved network test store

This could reuse an existing configuration, but requires identifying a suitable store and distinguishing this experiment's versions from other work.

## Decision

Use `/Volumes/pip/pipsystem/step-06-clean/` for future real outputs. Selecting the path does not authorize creating it or writing to it. Normal renders must not read real data. Ask before each real-data run and before each real-output write. Never print household rows or copy microdata to Git or local storage. Report fixture results separately from the real Mac survey result.

## Gaps

The fresh R library paths checked did not resolve `pipdata` or `stamp`. This does not establish that the packages are absent from the Mac. Step 05 also does not establish the validated input status, survey class, or source period required by the clean worker. Current Step 06 results: synthetic fixture NOT RUN; Mac survey NOT RUN.

## Next Steps

Prepare a Plan of about two pages for review. Identify the installed library and the package-supported path from the Step 05 input to validation without another download. Stop rather than assume a valid status or unit. Only after Plan review, implement `experiments/m2/phase-02/step-06-format-and-validate.qmd`. Start with synthetic data. No package changes, new dependencies, or wider design are approved.
