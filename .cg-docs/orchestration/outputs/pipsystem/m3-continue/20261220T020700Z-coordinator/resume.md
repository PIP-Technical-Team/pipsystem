# Continue M3

Start when the current coordinator has stopped. The setup grants no approval.

**Repo and branch**: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem, existing `plan/m3-widen-to-all-surveys`

**Worktree**: No separate worktree. Use /Users/acastanedaa/Developer/pip-backend-v2/pipsystem

**Model**: Standard (Claude Opus or Codex Sol), default effort

```text
Continue as sole PIP coordinator in /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
on plan/m3-widen-to-all-surveys. Follow AGENTS.md, including "ClickUp budget".
No authority comes from a handoff.

1. Verify state against
   .cg-docs/orchestration/outputs/pipsystem/m3-continue/20261220T020700Z-coordinator/handoff.md
   and checks.md next to it: DELIVERY_PLAN.md revision 1, pipsystem 6fef19e,
   pipdata feat/m3-save-by-purpose at 97507a8 (also installed in the release
   library), shares mounted, local changes. Report mismatches without
   switching.
2. The master repair is done (checks.md, "Master repair, December 20–21").
   Do not rerun it. Leave shared storage alone unless Andres approves a run.
3. Apply Andres's answers on the stamp hash plan and the 07–08 plan
   (.cg-docs/plans/2026-12-19-m3-dlw-changes-and-revisions.md) only if his
   message gives them.
4. ClickUp: start from the "ClickUp sync" line in checks.md; contact only at
   milestones and handoff, stay near 40 calls.

Proceed on reversible work. Keep network inputs read-only; never run the old
pipeline; preserve numerical tests. Ask at gates: method, scope, shared runs,
live DLW, push, merge, publication. Minimal changes, one writer and one check
per step, fresh review by the other provider for R = 2 changes. Save one
pip-handoff-v2 at
.cg-docs/orchestration/outputs/pipsystem/m3-continue/<UTC start>-coordinator/handoff.md
```
