---
schema: pip-handoff-v2
project: pipsystem
task: package-push
run: 20261223T192900Z-coordinator
status: blocked
updated: 2026-12-23T19:43:33Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 6ad422454fe9cd6a66c2e5510c2685faf36ef59f
plan: .cg-docs/plans/2026-12-23-repair-before-push.md, revision 2
next: next session, plan steps 1 to 3 (stamp); Andres, questions 5, 8, 9 and 10 in NEXT.md
---

# The push of the three package branches is held

## Summary
Nothing was pushed. Three fresh Astra reviews (high) each said HOLD. This coordinator
ran their scripts again and saw the main faults. The checks of the saved test release
found no damage. A repair plan is ready and was checked by a fourth Astra helper.

## Changes
- Plan `2026-12-23-repair-before-push.md`; `proofs/` (scripts of the reviewers
  and three read-only checks); `NEXT.md`; rows in `experiments/m3/steps.md`.
- No package file changed. HEADs read, clean but for untracked instruction files:
  pipdata `593173cf01951d984c787d4863ada558f7a97154` (23 commits not on GitHub),
  pipster `dfd83876025bff0bc140f147e59361e301e4ce0f` (1), stamp
  `748bec3fb19c7352479061b2d395cb6c1ca41364` (3).

## Checks run
- Search of the 27 commits for addresses, personal paths, credentials: none.
- Suites: pipdata 803 blocks, 3,603 checks, 0 failed, 44 errors; the same 44 tests
  fail at its base `0be39cf` (39 `nzchar(run)`, 5 `^E:/`). pipster 19 blocks, 82
  checks, 0 failed, 2 errors, also at its base `1a35556` (`test-pipgd_lorenz.R`, in
  `wbpip:::check_curve_validity_lq()`). stamp 449 blocks, 4,713 checks, 0 failed.
- Reviewers' scripts run again: `stamp-*.R` 4 of 4, `pipdata-*.R` 4 of 4, exit 0,
  faults seen; `pipster-ties.R`: decile shares change with the order of equal incomes.
- `saved-sizes.R`, versions saved on December 23, 8 stores: 10,029 versions, 0
  missing, 0 with another size than recorded.
- `saved-findings.R`: one method per table; one set of poverty lines per PPP year;
  2,910 files in each of 7 tables; 0 files with two columns for one PPP year; 0
  estimates of an old version; 0 of 2,910 with the wrong coverage; 15 surveys with
  two welfare types, PFW rows equal in the fields compared; 385 surveys with two
  modules in the estimates (381 BIN+GPWG, 4 GPWG+HIST).
- `saved-group-means.R`: DOM 1992, GNB 1991, KEN 1992, MRT 1993, SLV 1989, SWZ 1994:
  mean after zeroing within 0.06% of gdm.
- Decile shares against public PIP (`saved-compare.csv` of the working-version task),
  surveys whose mean and Gini agree: 1,556 of 25,300 differ, 453 surveys; median gap
  0.002 percentage points, largest 0.13.

## Gaps
- The size check would not show a file with the right size and wrong bytes.
- That the order of equal incomes explains all 1,556 decile gaps is NOT shown.
- How often the network drive fails in these ways is UNKNOWN; the faults were shown
  with simulated failures.
- Evidence for `SYSTEM_DESIGN.md`: "stamp decides what reruns" (section 6) is Decided,
  but the estimates stage decides itself (pipdata `R/pd_survey_estimates.R:352-357`):
  question 8. Module selection rule (:139, Open): nothing chooses one file per survey
  (`R/pd_survey_estimates.R:285-287`): question 10.
- Dropping people with an income but no weight (pipdata `c22324e`) has only the
  unmarked rule R025 behind it.
- `experiments/m3/steps.md` has rows of this session, not committed: the file holds
  uncommitted edits of others (question 3).
- An odd folder `main:` is beside the `main` library; origin UNKNOWN, not touched.
- ClickUp sync: no call this session. Pending: one comment on 1gar0bknz25 (M3): push
  held, repair plan ready; 1gar0bknz55 when task 11 ends.
