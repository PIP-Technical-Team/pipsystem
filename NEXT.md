# What comes next

**Status: RUN** (write PAUSE to stop: a session that finds PAUSE ends at once)

**Running now:** nobody

**Last daily page:** 2026-12-22

The timer's sessions read this file first and update it last. Rules:
`AGENTS.md`, "Working without Andres". The full task list is
`DELIVERY_PLAN.md`; this file only points to it. "Andres" is the user;
"coordinator" is the AI session.

## Ready, in this order

1. **M3 task 11, steps 5 and 6:** stamp accepts its own records from any address.
   - Plan: `.cg-docs/plans/2026-12-22-stamp-records-any-address.md`, revision 1.
     Start from handoff `m3-continue/20261223T013443Z-coordinator` and verify it:
     stamp on `fix/portable-records` at
     `9f2e04b8e84615b11044e7d2c25e6554e5640320`, not on origin.
   - Order: settle the handoff's open point about old records; fresh Opus review
     at high (brief ready); fix at the root and rerun the checks; one push;
     step 6 on this Mac; then ask Andres for the Windows part, with one script
     and the exact lines.
   - Rules of this task: a record from a different store or file must still be
     refused; never weaken the check for missing or damaged files; network inputs
     read-only; never commit `records-test.R` while it holds the server's address.
   - Andres's approval (2026-12-22, thread "Portable Stamp Record Lookup"):
     "steps 1 to 6; both helpers (Astra at high writes, a fresh Opus at high
     reviews); made-up files in kilo_temp; one push of the new stamp branch
     fix/portable-records". "Not approved: merge, pull request, release, install
     in the release library, switching a stage, any real-data run."
   - Done means: every check in the plan's table has a result, origin shows the
     branch, and Andres has the Windows result. Then one ClickUp comment on
     1gar0bknz55.
2. **Next unblocked task** in `DELIVERY_PLAN.md`. Its checkpoint text is of
   December 18: read the latest handoffs and `experiments/m3/steps.md` first, and
   check that the task is still open and needs no real-data run.

## Waiting for Andres

Answer in the timer's thread or in any PIP session, for example "1 A, 2 yes".

1. **The server's address is in public files.** Nine files on GitHub hold it, and
   one more (`planner-windows.R`) is in a commit that is only on this Mac. Root
   cause: scripts for Windows carry the address, because Windows has no copy of
   the private `.pip-storage-map.md`. Blocks: the next push of pipsystem.
   - A (recommended): take it out of today's files and let scripts read it from a
     private file. The old history on GitHub keeps it.
   - B: also remove it from the history. That rewrites a shared branch, and work
     can be lost.
   - C: decide that this address is not private, and change the rule.
2. **Lock the main branches on GitHub?** stamp's `master` is protected; pipdata's
   `PROD` and pipsystem's `main` are not. Root cause: the rule "no merge without
   Andres" is only text. Recommended: yes, allow changes there only through a pull
   request. It can be undone in the settings. Blocks nothing.
3. **The uncommitted pipsystem files of December 18 to 22** (AGENTS.md with its
   new rules, roadmap.json, experiments/m3/steps.md and others). Root cause: each
   session left the edits of others alone, so nobody commits them. Recommended:
   one session reads the full difference, commits it in logical parts on the
   current branch, and pushes nothing. Blocks nothing, but a loss could not be
   repaired.

## Sessions started by the timer

| Start (UTC) | Item | Result | Handoff |
|---|---|---|---|
