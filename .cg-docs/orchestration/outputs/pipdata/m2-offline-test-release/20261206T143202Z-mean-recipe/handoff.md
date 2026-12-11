---
schema: pip-handoff-v2
project: pipdata
task: m2-offline-test-release
run: 20261206T143202Z-mean-recipe
status: completed
updated: 2026-12-06T15:07:15Z
owner: Connect the exact survey mean
repo: /Users/acastanedaa/Developer/pip/pipdata
branch: fix/m2-cpi-admission-checkpoint
head: ca2e210faab2e578bc2bae244ff628a12f4355a9
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md:57-67 at hub db9f04a9d80d1064ebda227ddba64b174bcc75a6 (working blob eb51329f074b8d6e35cad3f1666922bd26fb70e6)
next: Coordinator reviews the scoped patch and records the installed two-recipe result without closing the named-release gate.
---

# V3 exact mean recipe connection

## Summary
Phase 2 Step 2 recipe connection only. One `pipdata::pd_run_pipeline(recipes = ...)` call took the saved clean data, paired metadata and PFW through pipdata adjustment, then saved the real pipster weighted mean of **6**. Stamp selected the two recipes, resolved the deferred same-alias parent and saved the exact adjusted version in the mean's execution receipt. No named release was created.

## Changes
Start: registered checkout and 19-file reviewed diff `4c698052ba168934c17285eab0bfc4ed4a316c5d` verified with `git rev-parse`, `git status`, and `git diff --binary | git hash-object --stdin`. Prior work retained. Final combined diff: `8849c093995cd6ebd210007110fdf1cad8d28e06`; no commit, staging or publication.

| Pipdata file | Change | Final Git blob |
|---|---|---|
| `R/pd_deflation.R:213-260` | Existing adjustment recipe unchanged. Private mean recipe reads its single exact Stamp parent and selects the explicit PPP-year column and final weights. | `eafe18236835f774865987b61a858c7cf749c283` |
| `R/code_fingerprint.R:248-356,434-531` | Reserved, locked mean adapter binds and checks the reviewed `pipster::pipmd_mean` body and fixed dependencies, including the installed collapse numeric methods and native library hash. The ordinary recipe package-call list, read boundary and deflation adapter stay unchanged. | `8c6f5a5309500cbc1b24ed0cbe11116e18b7df93` |
| `DESCRIPTION:35-40` | `pipster` is optional for other routes. | `a477ddaa785c2b49fafd3102941a0f93c3b06904` |
| `R/pd_run_pipeline.R:387-414` | Existing help source describes the bounded mean. | `22c13ab37037469a7c8cdaf643f6b44f7e80656c` |
| `man/pd_run_pipeline.Rd:143-170` | Matching help. | `5dacac563771f2c59e1a09176a13a4d7e72d03fd` |
| `tests/testthat/helper-one-survey-upstream-acceptance.R:489-518` | Add the mean first in the request list only when requested; Stamp orders the work. Existing one-adjustment calls have the same default. | `df0197da5f7ced344a19f5b1294c9df289724329` |
| `tests/testthat/test-one-survey-upstream-acceptance.R:500-562` | Separate fresh Phase 2 fixture checks two built/attempted outputs, exact saved values, parent paths/versions and mean producer fingerprint. Phase 1 expectations unchanged. | `b292390f28a929e31f753dcfcf9aef737d261f8a` |

No Stamp or pipster changes by this worker. Installed sources: Stamp `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d` plus reviewed diff `e8db30f272ab349226190a20ab1eb9c1cc34749c`; pipster PROD `828064e406e07e711c34d2ba725746e367d35f9b` plus `R/pipmd_mean.R` blob `883bedcff63fa6026d9e755d71ee2bb53316b6c8`. Verified clean source revisions: pipaux `456cdd4bbb038f5df342754db1118b0d6c6ff3ee`, pipload `4ef0d90a974cb6ff0725da69373bde421dd04ad5`, pipfun `7d534516a8c17c33d537681610eccd4c29211762`, wbpip `ae0d3937bc61b27fa4566e72a75c56e562ac7f88`. Existing offline dependencies (including DLW) were read-only code; DLW transport alone was replaced by the synthetic fixture.

## Checks run
- Before runtime edits, confined `Rscript --vanilla` sourced `R/pd_deflation.R` and called the new constructor from the test: expected red, `could not find function "pd_engine_mean_recipe"`. This was a source check, not a full integration red.
- On macOS R 4.6.2, ran `R CMD INSTALL --no-multiarch --library=<image-lib>` for the seven verified source packages, then fresh `Rscript --vanilla` with `testthat::test_dir(..., filter = "^one-survey-upstream-acceptance$", load_package = "installed", package = "pipdata")` and `PIPDATA_UPSTREAM_PHASE1_CHILD=1`. Final result: new Phase 2 case **15 passed**, zero failures/errors/skips, 12 existing `tidyselect` deprecation warnings at public validation. Phase 1 **78 passed** with zero failures/errors and 22 of the same warnings. Four older fixture cases skipped by their separate opt-in. Installation and startup also emitted a native OpenMP `/tmp` warning under the write policy.
- Both outputs were built and reopened by the returned version IDs. In image folder `mean-recipe-final.o2vyFgGC`, fixture block `acceptance-block-7fc150cae589/stores/pip_deflated`: `ZXA_2012_SYNPHASE_INC_GPWG.rds` version `be39cd0b0744702c` (content `a162d6af510e06ad`), `ZXA_2012_SYNPHASE_INC_GPWG-mean.rds` version `973210cb97339966` (content `0c79f07b7ef78769`). Adjusted welfare `2, 8`, final weights `1, 2`; exact mean read `list(mean = 6)`. The mean's receipt matches the adjustment's exact path and version, and the adjustment's receipt matches the prelisted clean, metadata and PFW paths/versions. The test compares the mean producer fingerprint to the installed public function body and formals.
- Separate focused installed regressions at the same final pipdata diff: `code-fingerprint` **12 cases / 51 passes** and `dependency-api-contract` **6 cases / 59 passes**, zero errors, failures, warnings or skips for those files. In that combined run the Phase 2 fixture was interrupted when the first image detached, so it was repeated successfully on the fresh final image above. `git diff --check` passed after the final run.
- Storage: exact full server/share/subfolder from `.pip-storage-map.md:36` matched one live `smbfs` mount. Fresh sparsebundle name chosen with `mktemp` on the approved share; HFS mount parsed from `hdiutil attach` output. Installs and R used `sandbox-exec` with `deny network*`, writes limited to the selected image and `/dev/null` (the constructor red used its own fresh SMB scratch folder). No old artifact, local fallback, or root Stamp image reused or touched. Initially busy at cleanup, the final worker image was then detached by exact image identity.

## Gaps
- No release name, capture, historical lookup, retention, or result schema decision. This is not V3 full named-release acceptance or Phase 2 completion. No V4+, independent fresh reader by release name, rerun-count verification, complete package suite, or Windows run.
- The pre-existing shared closure-policy fingerprint includes `pd_engine_proof` itself (`R/code_fingerprint.R:513-514`), so this code update changes requests that were recorded under the old policy even if they use no mean adapter. Stamp still decides if they need work. Coverage is limited to this fixed calculation; no general dependency discovery or proof of all runtime options is claimed.
- No ClickUp, roadmap, production or governing edits. Synthetic image directories remain under the approved temporary share for coordinator evidence; they are not release stores.
