---
schema: pip-handoff-v2
project: pipsystem
task: session-1-answers
run: 20261224T004103Z-coordinator
status: completed
updated: 2026-12-24T01:07:23Z
owner: Session 1 (Codex Astra)
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 4ae97ac3b46bc9883ba40c52b4a43ea0bb0db7da
plan: .cg-docs/plans/2026-12-24-session-1-answers.md at 035d9ff
next: Andres decides 1, 7 installation, 9 and 10 before publication and Windows preparation can finish. Question 8 remains open.
---

# Session 1, answers of December 23

## Summary
Andres answered "5 average, 7 yes, 8 yes" against `6ad422454fe9cd6a66c2e5510c2685faf36ef59f:NEXT.md`. All 162 public comparisons passed. No other estimate changed. Windows commands were checked for syntax only.

## Changes
- **R136 keep, Andres, 2026-12-23. R137 keep, Andres, 2026-12-23.** See `notes/old-pipeline-methods.md:144–145`, left with its existing edits. The separate survey mean rule R066 (line 74) weights draws by total weight. For these seven distribution estimates each draw counts once, even with unequal totals.
- pipster `feat/m3-survey-estimates` from `dfd83876025bff0bc140f147e59361e301e4ce0f` to `c0e404ffef9290de597081a371bf9868dfaafa2a`. `44aea39ecc7e482cfd878783c4124824f29df2b2` averages each statistic in `R/pipmd_estimates.R:215–252`. Separate compatibility repairs `189b78b5cdb9c77a5061671ff500d5d863a421b2` and the final commit supply the quadratic curve's own values to wbpip (change `47852c322526e39afd39c489a3a6ed611c65d63b`).
- pipdata `feat/m3-working-version` from `db06e93dbdd015c859f2e3cf4da17b800449346c` to `baccc33d38f0bdbe3342afb4ee1d9a672683b0b0`. `247fc1737244c8468ae845c92e85fc3b09a87927` keeps labels with rows through sorting. PFW sets the type (`R/pd_cpfw_merge.R:321–330`). The estimates step ignored the label, although it survived price conversion. Its own method check now includes the pipster function (`R/pd_survey_estimates.R:325–347,500–550`). No cleaning or conversion change. All seven methods will rerun once. The final commit updates DESCRIPTION only.
- pipsystem `035d9ff65d61bb63801e02d5d209d251de264d41` sets the stamp version. This handoff, proof scripts and NEXT follow. Existing edits in AGENTS.md, compound-gpid.md, steps and methods were present. Only Session 1 rows were appended locally to the shared steps file.

## Checks run
- First run of new examples failed on pooled means and four Ginis. Older Lorenz tests failed with unused arguments. New grouped examples failed with missing `key_values`. `testthat::test_file` per file as in the package-push runner, temporary stamp and source packages, exit 0 on final run. pipster 7 files, 24 blocks, 98 checks, all passed. pipdata 60 files, 825 blocks, 3,831 checks, 0 failed assertions, 5 skips, 44 errors. Sorted file and test names equal the 44 in `~/temp/pip-runs/pipdata-repair/suite-base.txt`. The full suite still has errors.
- `Rscript --vanilla <run-folder>/world.R` from the hub using the script here (exit 0, run via standard input before formatting). Practice loop 382 seconds. Temporary dependencies, repaired stamp and both packages loaded from source. First probe needed reference tables converted from data frames. 2,957 inputs, 62 refused in cleaning, 2,895 accepted yielding 2,910 files and zero estimate failures. All keys matched the seven saved tables for 20261207_TEST. Exact comparison across all price columns and levels found zero changes outside the six in 2,904 files. Five surveys have 100 draws and ZMB has 20.
- Public version `20260922_2021_01_02_PROD` from the December 23 `world3-compare.csv` and log, 27 numbers each for NGA 2010, 2012, 2015, SSD 2016, ZMB 2022, ZWE 2019. Largest relative difference 0.006147% or less. Largest Gini difference fell from 0.229293% to below 0.000000001%. No live calls. The world run used the imputation code at 44aea39 and 247fc17 before commit. The later grouped changes are outside the functions used by this run (`git grep 'pipster::' -- R` in pipdata and `git diff 44aea39..c0e404f` in pipster).
- Dependency revisions from package descriptions were stamp `71a137bc36d8a23080d334462b36ca66a916a7e7`, pipfun `a5b8ca60d180921a373080f6a1da0299ebc2629f`, pipload `4ef0d90a974cb6ff0725da69373bde421dd04ad5` (checkout `83a187acb402477faa97f574aef5907bf6262f67`), pipaux `f07dc81a7c422f2fb6ee7119ef86340e225dabee`, wbpip `a9be74974f41510372dfda2d20f61b5210df0bf5`, dlw `5315636f9a09d823af03f8a9a81f24d684071598`.
- Opus 5.6 high found no imputation issue and reproduced missing grouped curve arguments. After the repair a fresh Opus 5.6 high review found no open finding on the final package revisions. Its independent check matched all 144 synthetic values across three levels and two price years (largest relative gap 2e-15). Changing the averaging method invalidated all seven results. An unchanged run reused all seven. The reviewer stopped the last baseline test file early. This session ran all 60 current files and compared all error names with the complete earlier list.
- `Rscript --vanilla <run-folder>/timing.R` with the repair library and development dependencies, exit 0. A first attempt lacked secretbase and returned no version. Retried with that development library in the same scratch folder. One warm-up, then one batch each, one writer, exact version readback equal. The drive warned that locks were unavailable. No parallel writes.
- 60 synthetic rows together took 3.169 s to save and 0.359 s to read. In 20 files they took 63.621 s and 5.740 s (3.18105 and 0.287 s per file). Multiplying by 20,000 gives 17 h 40 min and 1 h 36 min. This is a Mac estimate for new files on kilo_temp only. No allowance for catalog growth. Neither option implemented.

## Windows after approval

1. `git ls-remote --heads` (exit 0) confirmed stamp perf/batch-saves at the revision above. Neither package task branch was on GitHub. Settle 9 before pipster, then 10 before pipdata. Obtain required reviews and push permissions, publish in dependency order, verify the actual remote revisions and update pipdata's reference if pipster moves.
2. Replace the two local references in `tools/release-run/install-main.R` with GitHub references to the verified package revisions (pending targets above). Resolve 1 and obtain approval before publishing pipsystem. The installer still assumes a Mac checkout at lines 21–30. On Windows use the verified GitHub versions in the library selected by `main-library.R`, after separate approval for stamp, pipster and pipdata in that order. Check the installed RemoteSha values and existing dependencies. No install was run.
3. Confirm the Windows drive and private Windows path in `.pip-local-root`, GitHub access, one writer and no concurrent heavy job. The cross-computer record check (M3 task 11 step 6) remains separate. Question 4 affects inclusion of the 16 missing surveys. The Mac launcher calls caffeinate and stat (`run-release.R:176,610–617`). The block below calls the same package operations directly, without downloads or retries (`:410–431,478–487`). Paste into a fresh R session in the Windows pipsystem folder **only after the above**.

```r
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
root <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(root))
options(pipfun.main_dir = root, pipdata.workers = 1L)
use_main_library()
pipfun::setup_working_release("20261207", "TEST", main_dir = root)
v <- pipdata::pipdata_dlw_process(
  get_dlw_data = FALSE, validate_dlw_data = TRUE,
  release = "20261207", identity = "TEST", modules = "ALL"
)
print(v$validation$summary[c("n_valid", "n_invalid", "n_failed")])
stopifnot(v$outcome %in% c("success", "no_work"))
p <- pipdata::pd_run_pipeline(
  modules = "ALL", bootstrap = TRUE, checkpoint_size = 100L
)
print(p)
print(table(p$stage_results$deflate$units$status))
stopifnot(!p$terminal, p$counts$failed == 0L, p$counts$blocked == 0L)
```

R parsing and function argument matching passed on Mac. Windows execution is untested. No Windows computer was linked for this session. Expect no invalid or failed validation, no terminal stop, blocked or failed work, and successful or cached price conversions for the eligible ALL outputs. Reconcile any missing files with PFW before acceptance. Do not count a zero-output run as success. Only ALL is selected (`pipdata/R/pd_run_pipeline.R:341–347,551–553`).

Allow several hours. Directory names alone gave 3,827 ALL versions for 1,584 distinct survey names. At three saves per name and the earlier Windows 0.7 s per small save, saving alone would take about 55 minutes (`m3-continue/20261222T211450Z-coordinator/handoff.md:24`). Each extra second per survey adds 26 minutes. Actual eligibility, file sizes and Windows processing time are unknown. Windows uses one worker (`pipdata/R/parallel.R:7–14`).

## Gaps
- The second reviewer reported 327 of 336 grouped comparisons with wbpip agreed. Four low-line quadratic headcounts were slightly negative. A long-tailed example gave four top-decile differences and one headcount difference. These pre-existing differences are outside the seven estimates. No grouped method decision was made. See pipster `R/pipgd_lorenz.R:78` and `R/pipgd_dist.R:125`. In pipdata, `git grep 'pipster::pipgd_' -- R` returned no matches (exit 1).
- The installer still selects old pipster and pipdata at lines 48 and 110. Do not install that pair with the new code. The task branches were still absent on a second GitHub check. The separate drive run in question 4 is Session 2's responsibility.
- No push, merge, release installation, Windows run, live download or release data write. The timing does not decide question 8. Recommend a Windows timing before choosing separate files or changing the design. Syndesmos refresh and callers returned ok, including pd_estimate_file calling pipmd_imputations. The map has unresolved calls, so the estimate callback was also checked directly in source.
- ClickUp sync unknown in this session, zero calls. Last verified in the supplied repair handoff at 2026-12-23T22:54:41Z. Pending comment for 1gar0bknz25, key `[host-op:pipsystem-session1-20261224-v1]` — Imputation averaging passed 162/162 comparisons, other 2,904 files unchanged. Fresh review found no open issue. Windows waits on 1, 7 installation, 9 and 10. Mac timing supports checking Windows before choosing storage. Keep M3 in progress.
