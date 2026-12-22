---
type: plan
title: "Return one data.table at the end of every run (task 04)"
date: 2026-12-21
status: withdrawn  # 2026-12-22: not task 04's scope; see .cg-docs/brainstorms/2026-12-22-m3-which-engine-decides-reruns.md
---

# Return one data.table at the end of every run (task 04)

Revision 1 · December 21, 2026 · M3 step 04 (due December 31) · Needs
Andres: it applies a choice to an Open item (exact columns). Keep
February 28, 2027 fixed.

**Problem.** SYSTEM_DESIGN.md:237 (Decided) says every run returns an R
`data.table` with a short summary, attempted-work outcomes, failure details
and blocked work; exact columns are Open. pipdata's `pd_run_pipeline()`
returns a classed list (`pipdata_pipeline_result`, pipdata
R/pipeline_run_result.R:99–138; counts as a list at :25–50). The per-stage
unit tables already hold most of what is needed (R/pipeline_stage_result.R:32–40:
stage, entity_id, survey_id, pip_id, status, action, reason_codes, hashes,
times). Reported as FAIL on December 19 (experiments/m3/steps.md).

**Proposal (Open item, for Andres).** `pd_run_pipeline()` returns one
`data.table`, one row per unit and stage, with columns `stage`, `survey_id`,
`pip_id`, `status`, `action`, `reason` (reason codes joined), `blocked`
(skipped because an earlier stage failed), `message` (the failure message
for that unit, or empty). The run summary (the current `counts`, `status`,
`run_id`) is the attribute `summary`, a one-row `data.table`. The full
record stays available as attribute `record`, unchanged, and is still
saved separately (the Decided rule keeps persistent records apart).

## Steps

1. **pipdata** (branch `feat/m3-run-report` from `feat/hash-method-v2`):
   add `pd_run_report(record)` building the table above; `pd_run_pipeline()`
   returns it. *Check:* new tests on made-up runs (all succeed; one failure
   with a blocked later stage; nothing selected); full suite: 0 newly failed.
2. **pipsystem:** `tools/release-run/run-release.R` reads
   `attr(result, "record")` where it now reads the list (lines 349, 477–479,
   522). *Check:* `tests/release-run/` pass; `run-release.R` parses.
3. **Record:** SYSTEM_DESIGN.md:237 Open part filled with the chosen
   columns (on Andres's approval), steps rows, handoff, ClickUp 04.

No real-data run. No install in the release library (the next approved
install picks it up).

## Gaps

- Other callers of `pd_run_pipeline()` in pipdata (R/pipdata_dlw_process.R
  and tests) are UNKNOWN until step 1 reads them.
- Whether failure messages can be matched to a unit for every failure kind
  is UNKNOWN; unmatched messages would go in `summary`.
