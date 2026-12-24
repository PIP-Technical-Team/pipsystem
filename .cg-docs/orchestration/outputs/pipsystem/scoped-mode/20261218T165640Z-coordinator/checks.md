# Scope, failures and stored versions · December 18, 2026

## Checkouts and versions

`git status -sb` and `git rev-parse HEAD` returned 0 in the registered
checkouts below. The last two rows are read-only. For the installed code,
`packageDescription(package, fields = "RemoteSha")` in the release library
identified the commits in the last column. `git show SHA:R/file.R` used
those revisions. Local package tests load source from the main checkout.

| Package | Branch and checkout revision | Installed revision |
|---|---|---|
| pipsystem | plan/m3-widen-to-all-surveys · 4004da6ac37714fe3db80f2b2c98a6a1878a6420 | Not a package |
| pipdata | feat/m3-save-by-purpose · 0491280a7f1176d5376de6befca7a530199478aa | 0491280a7f1176d5376de6befca7a530199478aa |
| pipload | feat/m2-stamp-adapter · 83a187acb402477faa97f574aef5907bf6262f67 | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 |
| stamp | ready_cran · a9413131b4ef0302ff3ab7b4803f98ed9249af35 | df67ba4b5a8ce37990a14acd008fbdbad62e1c97 |

The existing local report and test changes were the starting point.
The prior pipdata floor changes in R/pd_deflation.R, R/code_fingerprint.R
and tests/testthat/test-pd-welfare-floor.R remain local. Untracked
guidance files in the three package folders were left as found.
No branch switch, install, commit, push or shared release run.

## Step 04 · Report

`Rscript --vanilla tests/release-run/test-survey-status.R` → 0, 39 cases
with 118 expectations. Before fixing missing reference means, the new
case exited 1 with “Test failed with 10 failures and 10 successes.”
Before fixing version selection, the new test failed with “Expected
`files$version_id` to have the same values as `c("v1", "v2")`.”
The failing process was stopped during shutdown. All four added cases
passed together after the edits (test file lines 486 onward).

- `tools/release-run/survey-status.R:77–101,222–248` preserves competing
  versions. The six-survey result never uses the first row to decide
  between ambiguous candidates. One survey with two saved versions
  remains NOT RUN in either order. Both versions remain in the file detail.
- Lines 150–216 distinguish unavailable computed means from unusable
  published references. An unusable reference fails the comparison with
  a reason. A relative difference cannot be computed against zero.
  The tolerance stays at 0.01%.
- In a three-survey example with one required input missing, an optional
  warning and an unaffected survey, the report retains the reason, the
  warning and the two passes. This tests reporting only.

## Step 02 · Exact versions

The [read-only check](stored-versions.R) reads inventory version
`dca85f79b5708bcd`. It uses the installed package versions above.
The private stamp registration function changes only process memory
(stamp R/aaa.R:61–66). This avoids creating directories on the share.
The public reader calls stamp (pipload R/pip_read-write.R:63–81,133–134).
The check also reads the exact saved file directly, independently of
the reader's restoration of table attributes (stamp R/version_store.R:645–728).
Only aggregate counts leave memory.

`Rscript --vanilla <handoff folder>/stored-versions.R` → 1,
**FAIL** “all(evidence$raw_match) is not TRUE”. The 20 earlier versions
and one current example from the older store were readable. All 21
disagreed with their recorded content hashes, the short values used to
check that data have not changed. The inventory, catalog and version
metadata agreed. In every case the columns from the direct read and the
package reader were identical. The two current examples from the newer
stores passed. Independent file hashes were absent in these 23 cases.

The pilot branch of the same code, run separately in memory, exited 0.
Reproduce with `Rscript --vanilla <handoff folder>/stored-versions.R --pilot`.
All 76 calculator and 27 Table Maker versions agreed with the inventory,
catalog, saved version metadata and both content checks. Direct and
package reads returned identical columns. These checks concern formatted
files only. No price-adjusted file or comparison mean was produced.

An in-memory diagnostic varied only the R writer version in the serialized
representation across 4.5.1–4.5.3 and 4.6.0–4.6.2. None reproduced the
21 older hashes. This does not establish the original writing environment
or prove that survey observations changed. No replacement hash was saved.
Retain the strict check in pipdata R/pd_deflation.R:550–562. The survey
report requires the correct purpose-specific store (lines 431–456).
The old store is not an acceptable substitute for a verified current file.

## Price inputs and survey selection

- `Rscript --vanilla <handoff folder>/source-labels.R` → 0. Lines 65
  onward compare the two September 22 references. In each, all 46
  household module labels match after removing PC-, none of the
  collection labels match, and 44 pairs of source versions match.
  The two differences are in GPWG. Only counts were printed.
- `Rscript --vanilla <handoff folder>/one-survey-plan.R` → 0. Three
  surveys gave nine actions. The unrestricted plan stopped on unknown
  history. Selecting one survey kept three actions and one reason.
  An empty selection kept none. The original columns were unchanged.
  An initial hand-built example failed with “Invalid dependency plan
  shape.” The real planner creates search indexes as it filters.
  “identical(plan, prior) is not TRUE” prompted separate checks of
  all columns with indexing on and exact object identity with it off.
- In pipdata R/pd_deflation.R:1085–1167, a missing common round used
  to return a table without converted welfare. The two new cases failed
  with “Expected adjust(survey, c("2017_national" = 1), ppp, NULL) to
  throw a error.” The first change raised “CPI and PPP have no common
  price year for this survey.” but stopped the whole worker test.
  The worker accepts only known survey errors
  (R/pd_deflate_pipeline.R:567–617). The final code uses the existing
  error families and passes them directly to the worker. No change
  to stored input checks, numerical thresholds or the policy on retries.
- `Rscript --vanilla -` from pipsystem with the following input → 0.
  Six welfare examples (37 checks), four worker examples (18) and two
  planning examples (15) passed. The new case at
  tests/testthat/test-pd-welfare-floor.R:71 replaces the exact reader
  and save function in memory. The three bad examples never reached
  the save function. The valid one returned 0.28 and 0.46. A first
  test setup missed the replacement reader and failed with
  “Alias \"pip_pc\" not found.” Binding the unchanged worker to its
  package allowed the test replacements to work. No package install.
  The two planning cases use the installed revision. This does not
  verify a complete release, a restart or an actual write.

```r
source("tools/release-run/main-library.R")
use_main_library()
setwd("../pipdata")
library(testthat)
library(data.table)
project <- new.env(parent = asNamespace("pipdata"))
sys.source("R/pd_deflation.R", envir = project)
sys.source("R/code_fingerprint.R", envir = project)
sys.source("R/pd_deflate_pipeline.R", envir = project)
environment(project$pd_execute_deflate) <- asNamespace("pipdata")
tests <- new.env(parent = globalenv())
for (name in c("deflate_wlf", ".deflation_pipmd_core", ".deflation_pipgd_core",
               "pd_execute_deflate", ".PD_FINGERPRINT_COMPONENTS")) {
  tests[[name]] <- project[[name]]
}
sys.source("tests/testthat/test-pd-welfare-floor.R", envir = tests)
more <- new.env(parent = asNamespace("pipdata"))
more$test_that <- testthat::test_that
for (f in getNamespaceExports("testthat")) {
  if (startsWith(f, "expect_")) more[[f]] <- getExportedValue("testthat", f)
}
run_selected <- function(file, starts) {
  exprs <- parse(file.path("tests/testthat", file))
  eval(exprs[[1L]], more)
  for (start in starts) {
    selected <- Filter(function(x) {
      is.call(x) && identical(x[[1]], as.name("test_that")) &&
        startsWith(x[[2]], start)
    }, as.list(exprs))
    stopifnot(length(selected) == 1L)
    print(selected[[1]][[2]])
    eval(selected[[1]], more)
  }
}
run_selected("test-pd-deflate-pipeline.R",
             c("authoritative deflation uses", "authoritative deflation fails",
               "unknown worker errors", "recoverable deflation failure"))
run_selected("test-dependency-execution.R",
             c("a survey not validated now", "a scope set before"))
```

## Shared temporary folder

`ps -p 99525,99572,1746,6589,3815,8211 -o pid,etime,state,time` → 0.
At 12:20 ET all five jobs were still waiting. Process samples showed
file operations stalled on the approved temporary share. No new test
folder was substituted. Recheck live processes and collect any results
before repeating work. No verdict from these commands.

| R process | Command or location in pipdata tests/testthat | Waiting for |
|---|---|---|
| 99525 | test-pd-run-pipeline.R:2076, country selection | Rename |
| 99572 | test-pd-run-pipeline.R:2128, unrelated missing inputs | Cleanup process 3815 |
| 1746 | test-m2-engine-authority.R:568, unchanged failures | Open file |
| 6589 | test-dependency-execution.R:592, missing validation | R startup. The separate in-memory check above passed. |
| 8211 | Read-only temporary folder check | Folder information |

The first four used `testthat::test_file(file, desc = title, package =
"pipdata", load_package = "source")` with the matching test title and
the approved temporary folder. The engine example also sets PDM2_RUN.
These jobs started before the final local price edits. Rerun affected
checks after storage recovers. Never assume that a vanished job passed.

## ClickUp updates waiting for access

The hosted connector returned the daily limit of 1,000 calls during
task verification around 12:05 ET on December 18. Its estimate put
the next check around 10:37 ET on December 19. Zero of three approved
comments posted. No status, date, or GitHub changes authorized. Before
posting, recheck the task, actual comments, marker and current authority.
The following drafts are for separate existing tasks.

- [03](https://app.clickup.com/t/1gar0bknz5d) · Three made-up price failures stopped before saving. Only the valid survey reached the save step. The shared test folder stalled. Next, check how unchanged failures behave on restart. [Project issue](https://github.com/PIP-Technical-Team/pipsystem/issues/3) [host-op:pipsystem-scope-20261218-5d-v1]
- [04](https://app.clickup.com/t/1gar0bknz5e) · All 39 reporting examples passed. Two competing saved versions stay visible and count once as unresolved. Invalid published means now carry a reason. Next, reconcile the report against the approved pilot when available. [Project issue](https://github.com/PIP-Technical-Team/pipsystem/issues/3) [host-op:pipsystem-scope-20261218-5e-v1]
- [05](https://app.clickup.com/t/1gar0bknz5f) · Choosing one of three surveys kept only its three actions. Choosing none kept zero. Two planning examples also passed. Next, confirm other countries stay unchanged once the test folder responds. [Project issue](https://github.com/PIP-Technical-Team/pipsystem/issues/3) [host-op:pipsystem-scope-20261218-5f-v1]

## Coordinator continuity

At 12:23 ET, the process check above still returned all six process
IDs. The five command sessions had not returned exit codes. The
coordinator stopped starting jobs on the affected share. No disconnect,
replacement share or new storage location was attempted.

- `git diff --check` on changed M3 report, roadmap and step files
  and `git -C ../pipdata diff --check` → 0. R parsed all edited
  source and test files and the three evidence scripts. A Python
  file check resolved all 50 local links in the plan, notes and
  checkpoint records. `python3 -m json.tool roadmap.json` → 0.
- `syndesmos refresh` followed by `context status_means_lines`
  returned ok at the same snapshot after the final code changes.
- `ls -l ~/.codex/AGENTS.md` and `grep -n my-style.md ~/.claude/CLAUDE.md`
  → 0. Both load the same personal rules (my-style.md:30–52).
  The dispatch skill covers model choice and review
  (SKILL.md:50–82, references/routing.md:13–19). The common rules
  also cover provider limits and moving a coordinator to a fresh
  session. No helper or new coordinator was started at this checkpoint.

## Gaps

- Do not extrapolate the 21 older mismatches to all 4,053 old entries.
  Reproduce the original writer's calculation on a verified example,
  including metadata and table attributes. Compare with a fresh clean
  copy only after authorization for any shared output.
- The separate calculation route at pipdata R/pd_run_pipeline.R:495–509
  uses recorded outcomes. The release route has a different check
  that explicitly retries a recoverable failure after a forced run
  (tests/testthat/test-pd-run-pipeline.R:1502–1518,1562–1578).
  That example does not classify a missing required price. For Open 14
  (SYSTEM_DESIGN.md:212–214,245,380), propose holding missing required
  inputs until reviewed and corrected, preserving optional warnings and
  allowing another attempt after an external outage on the next
  analyst-started run. Test the release route separately before adoption.
