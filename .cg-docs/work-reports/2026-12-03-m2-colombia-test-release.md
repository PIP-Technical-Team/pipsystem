# Colombia TEST release: records-only preflight

2026-12-03 UTC. **Final status: blocked before Phase 1.** Plan: `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md`, working copy. Stored policy `ask`, runtime `deviate:auto` (autonomous), `review:auto`. No deviations or accepted exceptions. Both independent records searches finished. No phase started or completed. No candidate calculated or tolerance applied.

## Survey and comparator

The [acquisition record](../../experiments/m2/phase-02/step-05-download-one-survey.qmd#L28-L68) identifies `COL_2010_GEIH_V02_M_V09_A_GMD_GPWG.dta`. The [historical original-file check](../orchestration/outputs/pipdata/m2-mac-one-survey/20261130T223217Z-one-survey/handoff.md#L54-L60) records SHA-256 `e3e82daeaa843d5b263c561a387795a49ca87d88bcf4ab6441be7939b33687a5`. This is evidence about the acquired file, not an acquisition-stage version receipt or a fresh file check.

Inspected the legacy aggregate workbook `01.PovcalNet/00.Master/02.vintage/Master_20220225144033.xlsx`. `SurveyInfo!A384:L384` and `SurveyMean!C436:M436` identify national COL 2010 GEIH, type `y`, GPWG, series `COLN2010y`. **First unmatched field: master/harmonization revision.** Neither row links the estimate to V02/V09. Exact income definition, population/exclusions, weights and daily units are not established. `SurveyInfo!L384` refers to monthly CPI, not an April version. `SurveyMean!H436` is local currency; `L436` has no stored PPP mean. `PPP!D1:G1` does not identify a national 2021 PPP estimate. These cells supply neither the required independent value nor its precision. No local-currency value was substituted or converted. Under the plan, at most half a unit of the last decimal is allowed only for documented nearest rounding in matching units; no rounding allowance for an unrounded value.

## April inputs

Each row requires a release-owner record naming `20260401_TEST`, the role and its exact version. [Six-role recovery record, lines 105-112](../orchestration/outputs/pipaux/m2-aux-inputs/20261130T205304Z-isolated-recovery/handoff.md#L105-L112); [historical path check, lines 23-38](../orchestration/outputs/pipsystem/m2-step06-format-validate/20261127T204341Z-aux-readback/handoff.md#L23-L38); [historical real processing record, lines 71-146](../orchestration/outputs/pipdata/m2-mac-one-survey/20261130T223217Z-one-survey/handoff.md#L71-L146).

| Role | April catalog ID (file previously reported absent) | Retained April candidate | Used by historical bounded deflation | April admission |
|---|---|---|---|---|
| CPI | `02e66e507fb7946a` | `789321ae67419ba1` | May `ae38185bd7ff383c` | NOT VERIFIED |
| PPP | `13aa439a44297b23` | `46d035ce81c214bd` | May `c16e62d94f46e1bc` | NOT VERIFIED |
| PFW | `5a1af0d6edf7d639` | `91502ea88d0984ed` | Rebuilt in memory; no verified saved parent | NOT VERIFIED |
| Population | `44be5f221cdbd223` | `5adabeec945f1dfc` | May `c059b971f5fc70cc` | NOT VERIFIED |
| GDP | `9927e67693c42f7c` | `90b2926751cdc918` | Not used | NOT VERIFIED |
| PCE | `6fde46585a733db2` | `72ab444d3116ffd2` | Not used | NOT VERIFIED |

`pipfun/R/working_release.R:102-169` sets working locations; `pipfun/R/release_management.R:94-113` returns release information. `pipaux/R/update_aux_data.R:404-449` orders producers. Neither configuration nor a producer save certifies past membership. The [Step 04 recovery comment](https://app.clickup.com/t/1gar0bknz1t?comment=1700670000016236) records no versions saved or accepted in that recovery.

Search scope: local receipts, registered package sources, read-only release-name search and Step 04 comments, legacy master/vintage metadata. Compared `mount -t smbfs` with the full addresses in the private storage map and active-root record. Only the legacy share matched; the active pipeline share and separate temporary evidence share were not mounted. The live April store was not inspected. Absence from the searched records is not proof that no owner record exists elsewhere.

## Checkout and change record

Checked registered Mac roots (`tools/pipsys/packages.csv`) against `git rev-parse --show-toplevel`; branch, HEAD and pre-existing edits from Git branch/revision/status. All below are sibling checkouts under `/Users/acastanedaa/Developer/pip`. Revisions identify inspected working trees, not installed R packages.

| Root | Branch | Full HEAD | Initial edits | This run |
|---|---|---|---|---|
| pipsystem | main | `6e0db66c88d260c4b47829b8c9ec92e2334d1c3c` | Selected plan modified, unstaged | Report, plan report pointer only, active state and handoff |
| pipdata | fix/m2-cpi-admission-checkpoint | `ca2e210faab2e578bc2bae244ff628a12f4355a9` | None reported | None |
| pipaux | fix/m2-aux-validator-checkpoint | `456cdd4bbb038f5df342754db1118b0d6c6ff3ee` | None reported | None |
| pipfun | PROD | `7d534516a8c17c33d537681610eccd4c29211762` | None reported | None |

## Verification and constraints

| ID | This run | Evidence or missing prerequisite |
|---|---|---|
| V1 | NOT RUN | No connected release or verified clean pair. Historical real output `19fdc340bfa8a2d7` is not a release. |
| V2 | NOT RUN | Comparator and precision NOT VERIFIED; no candidate or difference. |
| V3 | NOT RUN | No accepted baseline for unchanged-run counts. |
| V4 | NOT RUN | No baseline or verified consumed CPI row. |
| V5 | NOT RUN | No baseline or verified unused CPI row. |
| V6 | NOT RUN | No original registered release or mutation receipts. |
| V7 | NOT VERIFIED | Records checked above; zero of six admissions verified; clean pair readback NOT RUN. |
| V8 | NOT RUN | No accepted mean or named baseline for exact reopen or missing-member check. |

C1: no alternate implementation or notebook execution. C2: records only; no survey opened, no real run/retry, no production or shared write, no isolated target verified. C3: no governing, design, roadmap or ClickUp change. No same-revision Mac/Windows package gate, synthetic test or real pipeline run in this attempt. Historical four-row engine and two-row example are synthetic (plan lines 30-32), not a Colombia mean. `cg-render-artifact --validate-only` passed before writing. No phase review, P0-P3 triage or fix verification was triggered; no findings or fixes to report. No Git publication.

## Gaps and restart

The estimate custodian must identify the exact archived V02/V09 national daily income mean at 2021 PPP, with source, definitions, weights, exclusions, price vintages and precision. The release owner must identify all six approved role/version links for April. Supply references or read access to those records first; recheck without processing. Even if both checks pass, Phase 1 also requires a verified isolated TEST destination and separate approval for the specific real run. No approval for a retry. No later phase is independent of V7; no row-change design decision was made.
## Follow-up: December 3, live records

See the [read-only follow-up](../orchestration/outputs/pipsystem/m2-colombia-test-release/20261203T214902Z-live-records/handoff.md). The active share became accessible. The March production record is V04/V01, not V02/V09. The live April catalog identifies all six intended versions in the table below; none exists at its recorded path. All six differently numbered retained files exist and their recorded fingerprints match, but their acceptance as replacements is not verified. V7 remains NOT VERIFIED. No phase or pipeline ran.
