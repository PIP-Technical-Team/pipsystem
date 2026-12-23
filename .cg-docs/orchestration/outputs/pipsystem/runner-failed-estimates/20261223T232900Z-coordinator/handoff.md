---
schema: pip-handoff-v2
project: pipsystem
task: runner-failed-estimates
run: 20261223T232900Z-coordinator
status: completed
updated: 2026-12-23T23:36:00Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b, session of 23:29Z
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 64a0b0df1a1dfa09b5c6a4982b513a3668303b34
plan: NONE (one change, one test)
next: coordinator, NEXT.md ready item 1 (plan for the order of versions in stamp)
---

# The release runner tells every failure

## Summary
`run-release.R` ended as a success when estimates failed. The cause was wider: only
`process` was asked for failures, so `aux`, `download` and `validate` lost theirs too.
Now each stage must state how many of its parts failed. The run goes on with the rest,
names the stages with failures at the end, and exits with 76 instead of 0. Local commit,
not pushed; no real-data run, no helper.

## Changes
- `64a0b0d`: `tools/release-run/run-release.R` (`count_failed`, one entry per stage; the
  script stops if a stage has none) and a new test, `tests/release-run/test-run-release.R`.
- Kept on purpose: `all` still goes on to `record` after failures. `SYSTEM_DESIGN.md`
  section 7 decides it ("The pipeline never stops for one failure"), and `record` lists the
  files that lack an estimate. NEXT.md had named this as part of the fault; it is not.
- Not extended on purpose: the second try stays with `process` alone, because section 6
  decides "no automatic runs or retry loops".

## Checks run
- `Rscript --no-init-file tests/release-run/test-run-release.R`: the real script with small
  stand-in packages. Before the change it failed at failures in `aux` (the script stops at
  the first failed test, so the later cases were not run then). After: 11 tests passed, 0 failed.
- The counting rules against the installed packages (pipfun; pipdata
  `593173cf01951d984c787d4863ada558f7a97154`): a real pipfun log with 2 failed datasets and 3
  errors counts 2; the field names the script reads for downloads, validation and estimates exist.
- `test-force-download.R` and `test-survey-status.R`: exit 0 (the second with the
  uncommitted edits of others in the working copy).
- Diff searched for addresses and credentials: none. Syndesmos map refreshed.

## Gaps
- **Contradiction with a Decided item:** the runner tries `process` a second time
  (`75042efce73683f71a3f0edf5d12f1cce7061df6`) and starts any stage that stopped with an
  error up to 4 more times (`run_one_stage()`). Section 6 allows no automatic retries. No
  approval was found in the plans or handoffs searched. Question 11 in NEXT.md.
- Not run on real data. A world download will now end with 76 while the 16 surveys without
  a subscription are asked for (question 4): true, but a script that reads 76 must expect it.
- The stage-times file still writes "finished" for a stage with failures.
- `experiments/m3/steps.md` has this session's row but is not committed, like all rows
  since December 18 (question 3).
- ClickUp sync: none this session, 0 calls. Pending: one line on this repair in the next comment on
  1gar0bknz25; 1gar0bknz55 when task 11 ends. Last verified sync 2026-12-23T22:54:41Z.
