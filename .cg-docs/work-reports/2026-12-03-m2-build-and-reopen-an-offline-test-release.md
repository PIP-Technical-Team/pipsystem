# Offline TEST release execution report

## Run 20261203T235626Z

- Plan: `.cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md`; starting Git blob `2681b2aac525d61581e0d52e291d0c8828cfeff5`.
- Policy: stored `autonomous`; runtime `deviate:auto` resolves to `autonomous`. `review:auto`.
- Preflight: PASS, `cg-render-artifact --validate-only` on the exact saved plan. No roadmap or ClickUp changes authorized.
- Git preflight (`git rev-parse --show-toplevel HEAD`, `git status --short --branch --untracked-files=all`):

| Checkout | Branch | Full HEAD | Starting edits |
|---|---|---|---|
| pipsystem | main | db9f04a9d80d1064ebda227ddba64b174bcc75a6 | Modified Colombia plan (blob `53f7f4f53a9afb04ba40df15f964f257ac7b633e`); selected plan untracked |
| pipaux | fix/m2-aux-validator-checkpoint | 456cdd4bbb038f5df342754db1118b0d6c6ff3ee | None |
| pipdata | fix/m2-cpi-admission-checkpoint | ca2e210faab2e578bc2bae244ff628a12f4355a9 | None |
| pipster | PROD | 828064e406e07e711c34d2ba725746e367d35f9b | None |
| pipload | feat/m2-stamp-adapter | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 | None |
| stamp | ready_cran | db1b29cd248a3a6cb737c71db176ae6bd76d2a1d | None |

- macOS inventory (`Rscript --vanilla`, `packageDescription`): R 4.6.2, testthat 3.3.2, pkgload 1.5.2, dlw 0.2.0 (`b10f184ec68366fbb20f1a7c4454847dd33abe63`); the five target packages were not visible in the default library search path.
- Scratch: `mount -t smbfs` confirmed the documented share. A fresh run directory and a confined write probe succeeded. The independent test ran on a new disk image stored in that directory, with `sandbox-exec` denying network and limiting file writes to the test volume and `/dev/null`. No production or historical survey inputs opened.
- Prior lesson: the November auxiliary-save review (`.cg-docs/reviews/2026-11-20-m2-installed-auxiliary-save-proof-review.md:45-55`) warns that path checks and a restricted environment alone do not enforce offline operation or limit writes.

## Existing checks and decisions

| Phase | Check | macOS | Windows |
|---|---|---|---|
| 1 | Install exact local Stamp 0.1.1 (`R --vanilla CMD INSTALL --library=<scratch library> <registered stamp>` under confinement) | FAIL: dependencies `secretbase`, `nanoparquet` are not available for package `stamp` | NOT RUN: no verified Windows executor |
| 1 | Existing L-aux fixture and pipeline guards (`test-m2-stamp-cpi-ppp-pfw.R`, `test-pd-run-pipeline.R`) | NOT RUN: imports unavailable | NOT RUN: no verified Windows executor |
| 2 independent | Existing `pipster` `test-identify_pip_type.R`, `testthat::test_dir` with `filter="^identify_pip_type$"`, `load_package="installed"`, seed 123, `Rscript --vanilla` | PASS: 4 cases, 15 passing assertions, 0 failures, errors, warnings, or skips; corrected run exited 0 | NOT RUN: no verified Windows executor |
| 2 independent | Existing `pipload` adapter exact read tests | NOT RUN: requires Stamp and other unavailable imports | NOT RUN: no verified Windows executor |

- `wbpip` 0.1.4 (clean PROD, `ae0d3937bc61b27fa4566e72a75c56e562ac7f88`) and `pipster` 0.0.0.9002 installed from the recorded local checkouts and resolved under the isolated library in fresh R. An initial test invocation counted 15 passing assertions but exited nonzero because the shell check tried to sum a data-frame column; corrected only the command's exit check and reran the same tests. Installation emitted OpenMP temp-file warnings, not test warnings.
- R dependency inventory via local `DESCRIPTION` Imports/Depends/LinkingTo and `installed.packages()` also identified `readxl`, `joyn`, `data.validator`, `assertr`, and `labelled` as missing. The local pak cache returned no matching entries and no matching dependency checkout was found. `pipfun` was read for dependency inventory only (clean PROD, `7d534516a8c17c33d537681610eccd4c29211762`).
- Root decision: preserve package sources and stop dependent implementation rather than download missing dependencies, substitute another Stamp build, or change code without the required baseline. Continue the independent `pipster` check on a fresh disk image because direct SMB installation timed out and the first image could not be reattached normally.
- Internal `explore` worker: inspected the pinned `pipload` and `pipdata` reader surfaces without running tests or opening survey data. It identified an independent exact-version adapter test and did not treat it as named-release evidence. Root confirmed `pipload/R/pip_read-write.R:63-135` forwards exact artifact versions to Stamp and `pipload/R/load_pip_data.R:283-313` reads the configured working release's inventory, not a release name argument. The worker found no name-only full-release reader in the inspected public path. This is a source finding, not a phase review result. The worker could not write its assigned report, so the root saved the findings at `.cg-docs/orchestration/outputs/pipload/m2-offline-test-release/20261203T235626Z-reader/handoff.md`.

## Evidence and gates

| Phase | Evidence | macOS | Windows |
|---|---|---|---|
| 1 | V1 exact clean pair, inputs, adjustment | NOT RUN: Stamp installation failed | NOT RUN: no verified executor |
| 1 | V2 missing weight and no product writes | NOT RUN: Stamp installation failed | NOT RUN: no verified executor |
| 2 | V3 saved weighted mean 6 | NOT RUN: Phase 1 gate not met | NOT RUN: no verified executor |
| 2 | V4 fresh exact reopen, damage and zero counts | NOT RUN: no built release | NOT RUN: no verified executor |
| 3 | V5 three rerun cases and unchanged baseline | NOT RUN: no Phase 2 baseline | NOT RUN: no verified executor |
| 4 | V6 independent second survey | NOT RUN: one-survey gates not met | NOT RUN: no verified executor |
| All | V7 comparable host evidence and verified reviews | NOT RUN: no phase completed or package changes to review | NOT RUN: no verified executor |

Completed steps/phases: none. Accepted exceptions: none. No package changes, commits, ClickUp writes or roadmap writes. `review:auto`, P0-P3 triage and verify review were not run for any phase; no phase reached its review gate. No review fixes or findings by severity to claim. C1 public release path NOT RUN. C2 isolated scratch setup PASS for the independent check; isolated TEST product path NOT RUN. C3 PASS: final Git status comparison found all packages still clean, and the Colombia plan blob matched its starting fingerprint.

## Remaining uncertainty

No release name, saved versions, mean, or calculation counts were observed. An unobserved count is not zero. No Open design decision was made. Windows execution and matched source remain unverified.

Run status: blocked. Next: project owner makes the missing dependencies available in an approved offline library, then resumes the exact plan at Phase 1 using the command in `.cg-docs/active-state/current.json`.

## Resume 20261204T115655Z

- The seven missing imports were found in the existing project R library: secretbase 1.3.1, nanoparquet 0.5.2, readxl 1.6.0, joyn 0.3.0, data.validator 0.2.1, assertr 3.1.0, labelled 2.16.1. No downloads. The exact local copies of Stamp 0.1.1, pipfun 1.0.1, pipload 1.0.0, pipaux 0.3.0, wbpip 0.1.4, pipster 0.0.0.9002 and pipdata 1.0.0 installed and loaded from isolated scratch in `Rscript --vanilla`. This supersedes the prior install blocker, not the release evidence.
- First baseline attempt: auxiliary parent test failed before child evidence; the scratch volume was no longer writable, and the result formatter stopped before subsequent files. Required proof remains NOT RUN. Retry as separate checks in a fresh approved run directory.
- The internal runtime worker found no current authorized Windows executor in the records. `README.md:19-25,41-50,76-82` describes a Windows workstation setup, not a currently available host. The prior Windows run and library are not this run's evidence.
- macOS existing `pipaux` fixture bodies: PASS, 3 cases / 88 assertions, zero warnings, skips, errors or failures. Ran `testthat::test_dir`, filter `^m2-stamp-cpi-ppp-pfw$`, installed package and the file's explicit child marker in a fresh `Rscript --vanilla`. Parent-to-child wrapper verification is recorded separately; this result covers the fixture bodies.
- macOS existing `pipload` adapter tests: PASS, 45 cases / 965 assertions, zero warnings, skips, errors or failures. Ran `testthat::test_dir` with `load_package="installed"`, filter `^m2-adapter-contracts$`, in fresh confined R. This is exact-artifact adapter proof only, not full named release evidence.
- The macOS pipeline guards (`^pd-run-pipeline$`, installed namespace) ran 20 cases, 314 passing assertions, 0 assertion failures, 0 test errors, 0 skips and 14 warnings; the harness exited nonzero while formatting results. Not a clean gate. The engine-authority checks that assume `PDM2_RUN` or a prebuilt `current-parents.rds` were not correctly configured in the combined invocation. Do not infer a product failure from those checks or supply old parents.
- macOS existing `pipdata` deflation guard file: PASS, 12 cases / 36 assertions, zero failures, errors, warnings or skips (`testthat::test_dir`, filter `^pd-deflate-pipeline$`, installed namespace).
- macOS independent public recipe guard and exact single-artifact smoke check: PASS with synthetic integer `1L`. `Rscript --vanilla <approved scratch image>/check-recipe.R` rejected an unconfigured TEST root with `pipdata_engine_recipe_error`. After explicit canonical-root configuration, `pd_run_pipeline(recipes=...)` reported `built`, and `pipload::pip_read` retrieved the exact version and value. This is not the survey or named release test.
- Public-path worker found that `pipfun::setup_working_release()` uses remote release metadata even for an explicit TEST date (`pipfun/R/working_release.R:79-119`), and `pipdata::pipdata_dlw_process()` calls it again (`pipdata/R/pipdata_dlw_process.R:681-685`). Public standalone acquire/validate and cleaning calls are a testable alternative if their real local context can be configured without substituting package functions. The legacy deflation route and input lineage must not be presented as the decided recipe route. The worker recommended a separate missing-weight survey and comparison of product files and versions independently from required raw acquisition/validation diagnostics. The Phase 1 test worker is pursuing that bounded alternative.
