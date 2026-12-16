---
type: verification-profile
status: draft
---

# Verification profile

How this project is run and checked (principle P4). The status stays `draft` until the Run command has been run from start to finish. Fix this file before using it whenever it no longer matches the project.

## Run

The one command that produces the outputs from the inputs:

```
Rscript --no-init-file tools/release-run/run-release.R <stage> [country ...]
```

Run once per stage, in this order: check, release, aux, download, validate, process, means, record (`tools/release-run/run-release.R:3-28`). A run that writes to a shared store or a release target needs Andres's approval for that run (`AGENTS.md`, "Autonomy").

After `process`, the processing status (C5 of the plan below):

```
Rscript --no-init-file tools/release-run/survey-status.R --countries-file tools/release-run/m3-test-countries.txt --times m3-step1/stage-times.csv --out m3-step1/status-processing.csv
```

Stage times stay in `stage-times.csv` only; the status files hold no clock time.

After `record`, the M3 step 1 tools (plan `.cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md`), each run from the project root:

```
Rscript --no-init-file tools/release-run/find-missing-price.R --write tools/release-run/m3-test-countries.txt
Rscript --no-init-file tools/release-run/get-published.R --out m3-step1/published-pip.csv --countries-file tools/release-run/m3-test-countries.txt
Rscript --no-init-file tools/release-run/survey-status.R --published m3-step1/published-pip.csv --countries-file tools/release-run/m3-test-countries.txt --out m3-step1/status-means.csv
```

## Doctor

One command that only reads, and shows the environment is fit to run (package versions, data vintage present, credentials valid):

```
Rscript --no-init-file tools/release-run/run-release.R check
```

It only reads: the drive, the package versions, and whether the release exists (`tools/release-run/run-release.R:21`). It reads the pipeline share and GitHub.

## Outputs map

| Output | Where it lives | What proves it right |
|---|---|---|
| Survey means | release store, `pip_means` | Published PIP mean within 0.01%; only a Colombia script exists (`compare-published-COL.R` on the temporary share) |
| Release record | release store, `pip_inv`, `pip_release_record.qs2` | `record` stage refuses a file with no version, or a saved PFW that differs from GitHub; a survey outside the record is refused |
| Price-adjusted survey files | release store | nothing of their own yet; checked through the mean |
| Auxiliary data (25 datasets) | release store, aux | read back after saving |
| Test countries file | `tools/release-run/m3-test-countries.txt` | C1 of the M3 step 1 plan |
| Published PIP means, saved once | `kilo_temp/m3-step1/published-pip.csv` | C6: every country has rows, 2021 PPP, read date and versions |
| Survey status table and stage times | `kilo_temp/m3-step1/status-processing.csv`, `status-means.csv`, `status-summary.csv`, `stage-times.csv` | C5 and C7 |
| pipsys tool | `tools/pipsys/` | `tests/pipsys/test-pipsys.R` |

The acceptance narrative is `experiments/pip-pipeline.qmd`.

## Evidence

Evidence is kept in `.cg-docs/work-reports/`. It holds commands, exit codes, digests and counts, and never data.
