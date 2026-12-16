# Central Development Coordination Contract

Version: `pip-coordination-v2`, rules reset with Andres on 2026-12-16;
history is in Git. Reports written under earlier versions stay valid as
history.

## Scope

This contract sets where handoffs go and what they hold. It covers
development coordination for the PIP packages, not pipeline execution
(`SYSTEM_DESIGN.md`, sections 6 and 10). The coordination directory is
`.cg-docs/orchestration/` under the registered main `pipsystem` checkout,
also when a session runs in a worktree. When to write a handoff, and every
other shared rule, is in `AGENTS.md`.

## Output Layout

```text
outputs/<project>/<task-id>/<run-id>/handoff.md
```

- `project`: package or repository slug, such as `stamp`, `pipdata`,
  `pipsystem` (`pipsystem` for hub work).
- `task-id`: stable slug for one piece of work.
- `run-id`: UTC timestamp plus a label, such as `20261029T162630Z-code`. One
  run folder, and one handoff, per session on the task.

Check results go inside the handoff. A long reviewer result may go in a
file in the same run folder. Keep temporary run files and raw logs in the
location named under "Temporary PIP files" in `AGENTS.md`, and link to them
when needed.

## Handoff Format (`pip-handoff-v2`)

```markdown
---
schema: pip-handoff-v2
project: pipdata
task: m2-engine-work
run: 20261029T162630Z-code
status: completed          # running | blocked | partial | completed | cancelled | no-change
updated: 2026-10-29T16:40:00Z
owner: <session label>
repo: <absolute repository path>
branch: <branch>
head: <full commit SHA, or UNKNOWN>
plan: <Plan path and revision, or NONE>
next: <one line: next action and who does it>
---

# <Title>

## Summary
What was done and the result.

## Changes
Files changed and commits made, or NONE.

## Checks run
One line per check: command, exit code, one-line result. Name required checks that did not run.

## Gaps
Limits, unknowns and open decisions. Never empty.
```

- Save it once before you stop. On a run longer than about an hour, save
  it early with `status: running` and update it in place.
- Keep it to about 30 lines. Link to long output instead of copying it.
  When Andres types `/cg`, cg writes its own work report and the handoff is
  a short pointer to it.
- Each fact traces to a file and line, or is marked UNKNOWN; a run-time fact
  traces to the command and result recorded here, with the full SHA.
- Never overwrite another run's report.
- Timestamps in reports and run IDs are UTC (`Z`). Status tools, the site and
  messages to people show them in New York time (`America/New_York`, "ET").

## Paused records

`registry.json`, `projects/`, `STATE.md`, `REQUESTS.md` and `templates/`
here, and `tools/pip-orchestration.mjs` with its tests, belong to a paused
workflow. Keep them; do not use or update them. `templates/handoff.md` is
the v1 template; the format above replaces it.

## Gaps

- pipsys `handoffs` (`/pip-handoffs`) reads v2 and v1 handoffs; older
  reports show UNKNOWN status. v2 frontmatter that is not valid YAML is read
  line by line, and multi-line fields then show UNKNOWN.
- Older runs under `outputs/` may hold an `assignment.md`; they are records,
  not instructions.
