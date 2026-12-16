---
schema: pip-handoff-v2
project: pipsystem
task: process-reset
run: 20261216T171000Z-code
status: completed
updated: 2026-12-16T21:30:00Z
owner: Claude Code (process reset with Andres)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: c76d1a5 before the last two commits; then push, pull request into main, merge (Andres: "YOU merge")
plan: NONE (task prompt from Andres, 2026-12-16)
next: Andres starts next-prompt.md (the two approved changes) in a new session
---

# Process reset: a lighter way of working

## Summary
Andres approved 1A-8A and 9 (reviews by Opus and, at his request, Fable;
Fable found one blocker, fixed). Then, word for word: "Charter: yes as
shown. Roadmap: yes as shown." Q2: `tools/release-run` must be in the
charter (created by Claude Code on 2026-12-07, `fbcacdc`, 33 commits).
Q3: no planning sessions; fewer checks and reviews ("just build it ... then
we can refine") → AGENTS.md Minimal first 6: no reviewer unless he asks.
Q4 A, Q5 A ("push and open the pull request; YOU merge").
Q1, his account of the old pipeline: Stata pre-cleans DLW data by hand
(formatting, e.g. annual to daily), outside the R repo; the R pipeline loads
all surveys, builds cache data (deflation, formatting, synthetic data from
GROUP), computes survey estimates (mean, median, Gini, deciles...), then
lineups, then API folders; no Table Maker. So the M3 harvest covers cache
data and survey estimates; lineups stay in M4. He is adding {targets}
support to Syndesmos.

## Changes
- 50e8f2c rules; a7dc83b Decided item (§3.3, no exceptions); afe02f6
  records; c76d1a5 handoff and draft prompt.
- Charter: Current Focus (text as shown), last-reviewed, Constraints
  citation, `tools/release-run` in Key Deliverables and in pipsystem's role.
- roadmap.json: M3 in-progress, new objective, 6 new features first,
  ALL module active, 2 retitles, reorder; M4 harvest retitled.
- AGENTS.md rule 6; next-prompt.md: one check per step, no reviewer.
- Worktrees removed (11, all clean): pipaux 1, pipdata 3, pipfun 1,
  stamp 2, pipsystem 4. Kept: `~/temp/pip-release-20261207/{pipaux,pipdata,stamp}`.

## Checks run
- Rule files (8) `wc`: 1136 → 969 lines, 14140 → ~11500 words.
- test-pip-next.R → 187 pass. test-pipsys.R → same 14 failures as an
  untouched copy of c83af30 (`git archive`): existing, not new.
- `pipsys.R overview` → exit 0, "M3 Widen to all surveys | in-progress | 1/23".
- `git worktree remove` × 11 → all removed, none refused.
- `git grep` of 20 old-rule phrases in live files → none.

## Gaps
- Stata pre-cleaning rules are not in `pip_ingestion_pipeline`; if a FAIL
  traces there, that code is needed. UNKNOWN where it lives.
- Colombia plan 2026-12-02 untouched (someone else's uncommitted edits).
- Local-only commits: pipster `PROD` 1a35556, stamp `ready_cran` a941313.
- Unmerged M2/M3 package branches: pipaux 2, pipdata 2, pipload 1, pipfun
  2, pipster 1, stamp 3; merge proposals follow the cadence rule.
- Date risk: M3's ClickUp window ends 2027-01-22; no planning session
  (Andres); speed is the plan.
