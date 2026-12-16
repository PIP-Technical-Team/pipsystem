---
schema: pip-handoff-v2
project: pipsystem
task: process-reset
run: 20261216T171000Z-code
status: partial
updated: 2026-12-16T20:30:00Z
owner: Claude Code (process reset with Andres)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: afe02f6 (rules 50e8f2c, design a7dc83b, records afe02f6); not pushed
plan: NONE (task prompt from Andres, 2026-12-16)
next: Andres answers the charter and roadmap drafts, the worktree tidy-up and the push/merge; then next-prompt.md
---

# Process reset: a lighter way of working

## Summary
Opus review (15 cuts) → proposal → Andres: "1A 2A 3A 4A 5A 6A 7A (yes, add
the Decided item) 8A, 9 all. 10: yes, show me the text first", plus: the
roadmap must reflect the scope and process changes since Kilo; commit by
stage; a second review on Fable/high. That review (blind first) agreed with
all ten choices; one blocker (what may enter a commit, now that commits are
free) and 10 cheap fixes were applied before committing. Charter and
roadmap: revised drafts shown to Andres, not applied (gate).

## Changes
- 50e8f2c rules: AGENTS.md, ORCHESTRATOR.md (Kilo-only), CONTRACT.md
  (handoff home), kilo.json, pip-next.md, README.md, wiki banner,
  verification.md, .gitignore (+ .pip-storage-map.md), test wording;
  docs/handoffs.md deleted.
- a7dc83b SYSTEM_DESIGN.md §3.3 Decided: no exceptions by country,
  country-year or survey.
- afe02f6 records: 5 M2 plans closed, save-by-purpose plan completed,
  b6 run cancelled; pipsys counts "closed" as closed. The local-only
  (git-excluded) pipdata m2-mac-one-survey run also set to cancelled.
- next-prompt.md: draft prompt for the two approved changes (not run).

## Checks run
- Rule files (8) `wc`: 1136 → 969 lines, 14140 → 11578 words; AGENTS.md
  2812 → 2488 words.
- test-pip-next.R: 187 pass before; 187 pass after (one wording line
  updated to "half a page").
- test-pipsys.R: 1 fail + 13 errors after; the same 14 tests fail on an
  untouched copy of c83af30 (`git archive`) → existing failures, not new.
- `pipsys.R status pipsystem` → open plans: only the Colombia plan.
- `git grep` of 20 old-rule phrases in live files → none.

## Gaps
- Not touched: `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md`
  (uncommitted edits by someone else; still "active").
- Worktrees: 14 (10 package, 4 pipsystem), all clean, all commits on
  GitHub; Andres decides which to remove. Local-only commits: pipster
  `PROD` 1a35556, stamp `ready_cran` a941313.
- Unmerged M2/M3 branches: pipaux 2, pipdata 2, pipload 1, pipfun 2,
  pipster 1, stamp 3 (`for-each-ref` vs default branch).
- Local `main` is 58 behind `origin/main`; this branch is 21 ahead of
  `origin/main` (25 after the 4 commits here), 0 behind.
- Left as is: pip-doc.md/pip-next.md save their report at the start
  (command procedures); `tests/pip-orchestration.test.mjs` already failed.
- Charter: Key Deliverables and "pipsystem is the design and evidence
  workspace" do not mention `tools/release-run` or test releases (flagged).
