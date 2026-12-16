---
schema: pip-handoff-v2
project: pipsystem
task: m3-two-approved-changes
run: 20261216T224217Z-code
status: completed
updated: 2026-12-16T22:56:06Z
owner: Claude Code (the two changes Andres approved on 2026-12-16)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: fa5ac6fe48f45087570436073d1b5f497a614ece (start; this handoff is committed after)
plan: NONE (the task prompt was the half-page Plan)
next: the mean gap (new session); merges of the two branches wait for Andres
---

# M3: PFW decides GROUP use; gdm country line removed

## Summary

Both changes are done, committed and pushed on Andres's approval (same session). Nothing merged; nothing written to a shared store.

## Changes

- pipaux, branch `fix/gdm-no-country-exception` from `aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4`: `f07dc81a7c422f2fb6ee7119ef86340e225dabee`, CHN/IDN/IND line removed from `R/aux_gdm.R`.
- pipdata, branch `feat/m3-save-by-purpose` from `a03c9609e4331df70f889f8add179aae1faf91e9`: `0491280a7f1176d5376de6befca7a530199478aa`. `R/pd_cpfw_merge.R` carries PFW `use_groupdata` on GROUP files; `R/pd_group_synth.R` refuses the file unless it is 1, so the survey is recorded as failed with that reason.
- Pushed: both branches; `git rev-parse HEAD origin/<branch>` → the two SHAs above match. No pull request opened; CI result UNKNOWN.
- Both main checkouts stay on these branches.

## Checks run

1. `Rscript --vanilla <this folder>/gdm-check.R` (from pipsystem, release 20261207_TEST; old code `aa712fb` against the edited file) → PASS. Before column selection, only 58 CHN/IDN/IND rows change `survey_coverage` (CHN 46, IDN 6, IND 6); 197 rows both times, other columns identical. Final `gdm` identical: it has no `survey_coverage` column.
2. New test in `test-pd-group-synth.R` (made-up data, real PFW merge and cleaning): `use_groupdata` 1 saved, 0 not saved with the reason → PASS.
3. Full pipdata suite once (`devtools::test`, main release library) → 761 tests, 45 fail: 39 need `PDM2_RUN`, 5 need a Windows `E:` drive, 1 lease test. Same causes and counts as handoff `m3-save-by-purpose-work/20261215T192218Z-code`; none in GROUP or PFW-merge tests. PASS against that baseline.
4. Syndesmos: `refresh` before and after; `impact aux_gdm` → no callers; `impact pd_group_synth` → unknown (a file name, not a function).

## Gaps

- The task said "10 known failures"; the cited handoff records 45 and says 10 came from a run stopped early. Compared by cause and count, not test by test: the old result files are on a share that was not mounted.
- The country line had no effect on the saved `gdm`, so this removal changes no number. Whether the old pipeline relied on such a line elsewhere is UNKNOWN.
- How many real surveys the `use_groupdata` rule now leaves out is UNKNOWN (no real run; out of scope). Files saved by earlier runs are not deleted.
- The pipaux branch starts from the frozen run commit, so merging it also brings that commit's two fixes.
- The release library still holds pipdata `7118a19`; neither change is installed.
- ClickUp not updated (the milestone is not closed).
- Out of scope, still open: GROUP mean gap, floor, other exceptions.
