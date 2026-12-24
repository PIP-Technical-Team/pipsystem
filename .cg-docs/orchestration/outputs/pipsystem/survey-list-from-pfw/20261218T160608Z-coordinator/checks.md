# Check evidence · December 18

Run the R checks with the project libraries. Package tests use the approved
scratch folder for this task. No check calls the live survey service. The
source checkout has local changes, and the installed version is unchanged.

## Pipsystem

- `Rscript --vanilla tests/release-run/test-survey-status.R` → 0, 35 checks.
  The six-survey example has ten files, three PASS, two FAIL and one NOT RUN.
- `Rscript --vanilla survey-counts.R` using this folder's script from the
  project root. Ran lines 1–212 together, then the historical checks and
  Colombia comparison separately with their prerequisites, all exit 0.
  The combined script parsed. The first draft of the historical check
  failed when the unmatched area result had fewer columns. The final
  check reports unavailable national means separately. An exploratory
  file lookup failed on a non-data entry. The check uses only the exact
  cache IDs in the reference. No raw values or identifiers were saved.
- See [survey coverage](../../../../../../notes/m3-survey-coverage.md) and
  [welfare floor](../../../../../../notes/m3-welfare-floor.md) for the counts.
  The stored references are 20260922_2017_01_02_PROD and
  20260922_2021_01_02_PROD. Thresholds, local amounts and PPP amounts
  matched for 20,183,889 rows per round. Twenty-three national means per
  round were NOT RUN. Only two rounds were present in this vintage.
- Python compared all table rows with `git show HEAD:notes/old-pipeline-methods.md`
  and verified that only the six marks changed. It expanded the rule ID
  ranges in the M4 note and checked membership in the table. Both exit 0.
- The release record predates the latest pilot. No new public snapshot,
  release output, live downloads or full worldwide comparison.

## Pipdata

- `testthat::test_local(".", filter="^pd-welfare-floor$")` before change
  → 1, 16 failed and 3 passed. “Expected `weighted.mean(result$welfare_ppp_2021_01_02, result$weight)` to equal 0.37.”
  Actual 0.28 in both routes. Negative and zero values stayed below the
  minimum, bad prices did not throw, and the conversion function was
  missing from the list used to identify code changes.
- Same test after change → 0, 19 passed. With filter
  `^(pd-welfare-floor|pd-deflation|code-fingerprint)$` → 0, 19 + 147 + 53
  passed with no warnings, skips or failures. The release route runs
  through `R/pd_deflate_pipeline.R:513`, `R/pd_deflation.R:565–567,644–696,1097,1112–1153`.
  The separate restricted test calculation at `R/pd_deflation.R:131–194`
  still requires nonnegative welfare and uses direct division. It is not
  the release worker. The release retains the existing welfare_ppp_* naming
  (`R/pd_survey_means.R:172–174`), different from the welfare_YYYY design
  (`SYSTEM_DESIGN.md:184`). Resolve that difference separately.
- The pre-edit broader run used the filter in the M3 log. I interrupted it
  after ten minutes in the scratch store during “V10 crash restart matrix
  preserves authority and converges” (exit 1, “Execution halted”). No
  broad verdict. The December 16 record reports 45 earlier failures,
  39 requiring PDM2_RUN, five requiring a Windows drive and one access
  lock test. These have not been rechecked as a full suite.
- `testthat::test_file("tests/testthat/test-<name>.R", desc=<one description>, package="pipdata", load_package="source")`
  → 0 for each example below. An initial multiple-description selection
  was rejected by the test runner. Running them separately succeeded.

| Test file | Example in that file | Checks |
|---|---|---:|
| pd-run-pipeline | a survey not validated now is reported and the run goes on | 15 |
| pd-run-pipeline | recoverable clean failure is durable and remains aggregateable | 6 |
| dlw_validation_engine | optional-column-omitted skips cleanly | 1 |
| dlw_validation_engine | reports of an all-pass survey and a failing survey can be combined | 2 |
| dependency-execution | failed units never enter checkpoints | 1 |
| dependency-execution | completed validation filter excludes invalid and retry rows and rejects malformed rows | 8 |
| dependency-execution | a scope set before the bootstrap check drops unknown provenance outside it | 4 |
| pipdata_dlw_compare | country scope is NULL or upper-case three-letter codes | 9 |

## Versions and gaps

`packageDescription(..., fields = "RemoteSha")` in the release library
reported pipdata `0491280a7f1176d5376de6befca7a530199478aa`,
pipaux `f07dc81a7c422f2fb6ee7119ef86340e225dabee`,
pipload `4ef0d90a974cb6ff0725da69373bde421dd04ad5`,
pipfun `a5b8ca60d180921a373080f6a1da0299ebc2629f`,
stamp `df67ba4b5a8ce37990a14acd008fbdbad62e1c97`,
wbpip `a9be74974f41510372dfda2d20f61b5210df0bf5`.
The old logic is documented at `38d066e42b5b913b520c7d533d10ff63006030b6`
in the existing methods table. No old code executed.

The selected checks do not prove isolation through a full run or that an
unchanged failed survey is skipped. Run the two country restriction examples
in `test-pd-run-pipeline.R:2076,2128` and the mixed-input rerun separately.
Check missing whole price years as well as individual invalid price values.
The current year selection uses the intersection at `R/pd_deflation.R:1037`.
No design or selection rule was changed.
