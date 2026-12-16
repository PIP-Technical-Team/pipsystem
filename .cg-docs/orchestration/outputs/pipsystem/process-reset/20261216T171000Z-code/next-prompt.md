# Draft prompt: the two approved changes (first task under the reset rules)

Not run. Andres starts it in a new Claude Code session.

Setup card:

- **Repo and branch:** `/Users/acastanedaa/Developer/pip/pipsystem`, branch
  `plan/m3-widen-to-all-surveys` (existing); package work in the pipaux and
  pipdata main checkouts (see the block).
- **Worktree:** No. The pipdata step needs the main checkout on
  `feat/m3-save-by-purpose`, so Andres first removes the worktree
  `/Users/acastanedaa/temp/pipdata-m3-save-by-purpose` (clean; its commits
  are on GitHub).
- **Model:** Standard, high effort.

```text
Goal: apply the two changes Andres approved on 2026-12-16, one step each, one check each.

Before work: confirm repo root /Users/acastanedaa/Developer/pip/pipsystem, branch plan/m3-widen-to-all-surveys, head afe02f6 or later. Report a mismatch; do not switch.
Read: AGENTS.md (rules of 2026-12-16); .cg-docs/orchestration/outputs/pipsystem/m3-decisions-and-next/20261216T152623Z-code/handoff.md, "Decisions".
Plan: this prompt is the half-page Plan (two packages); review it once yourself before starting.

Step 1, pipaux: remove the CHN/IDN/IND exception (AGENTS.md, "No exceptions").
- Main checkout /Users/acastanedaa/Developer/pip/pipaux, no uncommitted work. New branch fix/gdm-no-country-exception from aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4 (the code release 20261207_TEST runs). Syndesmos refresh, then impact aux_gdm --depth 3.
- Change: delete the fifelse on country_code %in% c("CHN", "IDN", "IND") in R/aux_gdm.R (lines 120-121 at aa712fb); survey_coverage then comes from pop_data_level for every country.
- Check: build gdm in memory from the same input before and after, save nothing, and print for CHN, IDN and IND the row count by survey_coverage; then the pipaux tests that cover gdm. PASS when only those rows change and no test that passed before fails.

Step 2, pipdata: PFW use_groupdata decides whether a GROUP file is used.
- Main checkout /Users/acastanedaa/Developer/pip/pipdata, no uncommitted work, switched to feat/m3-save-by-purpose. If Git refuses because a worktree holds that branch, stop this step and report it. Syndesmos refresh, then impact on the GROUP synthetic function (R/pd_group_synth.R).
- Change: a GROUP file becomes synthetic data only when its PFW row has use_groupdata == 1; otherwise it is not saved, and the log gives the reason. Production rule, read-only: pip_ingestion_pipeline 38d066e42b5b913b520c7d533d10ff63006030b6, R/from_gd_2_synth.R:52.
- Check: one pipdata test on made-up data (use_groupdata 1 saved, 0 skipped with its reason), then the full pipdata suite against the baseline in handoff m3-save-by-purpose-work/20261215T192218Z-code. Then, read-only, count the GROUP files of 20261207_TEST by PFW use_groupdata.

Reviewer: both steps can move published numbers, so one Opus reviewer reads both diffs once.
Records: commit each step on its branch (no approval needed; read the staged diff first). One handoff at /Users/acastanedaa/Developer/pip/pipsystem/.cg-docs/orchestration/outputs/pipsystem/m3-two-approved-changes/<UTC start>-code/handoff.md, format in .cg-docs/orchestration/CONTRACT.md. One row per step in experiments/m3/steps.md (create it). No ClickUp comment.
Needs Andres: push, merge, and any run that writes to a shared store or release target. Everything else goes ahead without asking.
Minimal first: smallest change that works; safeguards only against nearly irreversible failures; one check per step; installed tools only.
Out of scope: the GROUP mean gap, the bottom floor, other exceptions, reruns of the test release.
Estimated time: 1 to 1.5 hours.
```
