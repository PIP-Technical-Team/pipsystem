---
schema: pip-handoff-v2
project: pipsystem
task: unattended-sessions
run: 20261223T022750Z-coordinator
status: completed
updated: 2026-12-23T02:27:50Z
owner: Claude coordinator (Opus 5.6, T3 Code)
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: cdcaac617338228e60098bee3e755176913d2e49 (this run is committed on top of it, not pushed)
plan: NONE (Andres approved the design in chat with "go", 2026-12-22, thread "Portable Stamp Record Lookup")
next: The timer's first session takes item 1 of NEXT.md (M3 task 11, steps 5 and 6). Andres answers the questions there.
---

# PIP sessions start without Andres
## Summary
A T3 Code timer starts a fresh coordinator session every hour in one thread. NEXT.md holds what is ready and what waits for Andres. AGENTS.md, "Working without Andres", says what a session may do alone.
Root cause: on December 22 the two longest waits between sessions (18:22Z to 21:14Z, 22:34Z to 01:28Z) were for a choice, and both times Andres took the recommendation; waits for a pasted prompt alone were 2 and 20 minutes. So the permission changed, not only the start.
Path not chosen: an AI "super coordinator" above the coordinators. Its memory fills up too, each layer loses detail and it uses more of the allowance.
## Changes
- New: NEXT.md, this folder (`timer-prompt.md` is the timer's text).
- AGENTS.md: new section "Working without Andres"; "Short sessions" now names the timer. Left uncommitted: the file holds edits of December 18-22.
- `~/.agents/my-style.md` (outside Git): two exceptions, for the helper plan and for starting sessions. Copies from before: `/Users/acastanedaa/temp/pip-runs/rules-before-20261222/`.
## Checks run
- Probe of the timer, every minute, `/Users/acastanedaa/temp/pip-runs/timer-probe/log.txt` -> starts by itself in the project folder; each run has an empty memory; model claude-opus-5-6; a run that comes due during another waits until it ends (start 02:24:35Z, after the end at 02:24:29Z).
- Effort: the thread copied "xhigh"; set to "high" and still "high" after the next run started.
- Main branches on GitHub (read only): stamp master protected; pipdata PROD and pipsystem main not.
## Gaps
- The limits are rules in text, not locks: sessions run with full access.
- Not tested: what the timer does when the Mac sleeps, T3 Code is closed or an allowance runs out; how many runs wait in line during a session of several hours (at most one was seen).
- Undo: turn the timer off (or PAUSE in NEXT.md), delete the section in AGENTS.md, restore my-style.md from the copy.
- ClickUp sync: none, 0 calls; nothing pending from this run.
