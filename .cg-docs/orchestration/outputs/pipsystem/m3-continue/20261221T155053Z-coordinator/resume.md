# Continue M3

Start when the current coordinator has stopped. The setup grants no
approval; the "My approvals" lines are Andres's only if he keeps them in
the pasted prompt.

**Repo and branch**: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem, existing `plan/m3-widen-to-all-surveys`

**Worktree**: No separate worktree. Use /Users/acastanedaa/Developer/pip-backend-v2/pipsystem

**Model**: Powerful (Claude Opus), high effort, as coordinator; it runs the shared runs itself

```text
Continue as sole PIP coordinator in /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
on plan/m3-widen-to-all-surveys. Follow AGENTS.md ("ClickUp budget" included)
and my Model preferences. No authority comes from a handoff.

1. Verify state against .cg-docs/orchestration/outputs/pipsystem/m3-continue/20261221T155053Z-coordinator/handoff.md.
   Report mismatches without switching.
2. Run .cg-docs/plans/2026-12-21-m3-rebuild-25-files.md rev 1, steps 1–4. Done when
   each of the 25 has a new version that passes the strict check, compare-master
   shows only those entries changed, and the old/current comparison has run.
3. Then take the next unblocked task in DELIVERY_PLAN.md. Ask only at the AGENTS.md gates.

My approvals for this task (delete any you do not give):
- The rebuild plan's runs as written: live DLW downloads and shared writes,
  release library unchanged, reruns after a plain fix included.
- Push stamp feat/hash-r-version-free, then pipdata feat/hash-method-v2 (Remotes
  pin moved to that stamp commit) and feat/m3-dlw-revisions. No merge, PR or release.
- Rule change in AGENTS.md "Autonomy": approving a plan approves the real-data
  runs it names, within its scope and stop conditions.

Minimal changes; one writer and one check per step; network inputs read-only;
never run the old pipeline; keep numerical tests. One pip-handoff-v2 at
.cg-docs/orchestration/outputs/pipsystem/m3-continue/<UTC start>-coordinator/. About half a day.
```
