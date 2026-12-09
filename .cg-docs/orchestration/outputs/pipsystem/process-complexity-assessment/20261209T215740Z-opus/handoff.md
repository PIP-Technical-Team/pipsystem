---
schema: pip-handoff-v2
project: pipsystem
task: process-complexity-assessment
run: 20261209T215740Z-opus
status: completed
updated: 2026-12-09T22:15:00Z
owner: independent reviewer (Opus sub-agent, read only)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 25d4e6648191ef82c7e7ca1a4805ed38c2c66406
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (read, not changed)
next: Andres reads section F and E and picks which recommendations to adopt; the main session finishes run 4 first.
---

# Are we overcomplicating the release run? Independent review

## Summary

Partly yes. Most faults came from our own record-keeping code, not from the
data. The process also went broad (all 52 Colombia files) before going deep
(one survey through every step). Details in F; evidence in C.

Repositories read (read only):

| Repo | Path | Branch | Full SHA | Uncommitted |
|---|---|---|---|---|
| pipsystem | `/Users/acastanedaa/Developer/pip/pipsystem` | `feat/release-run-20261207` | `25d4e6648191ef82c7e7ca1a4805ed38c2c66406` | ` M .cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not used) |
| pipdata | `/Users/acastanedaa/temp/pip-release-20261207/pipdata` | `feat/process-what-we-have` | `bea6cb8a5aded4f9144f0fc9a9302b3f92c10d4e` | none |
| stamp | `/Users/acastanedaa/temp/pip-release-20261207/stamp` | `run/release-20261207-test` | `df67ba4b5a8ce37990a14acd008fbdbad62e1c97` | none |

## A. Product complexity (the code)

Size: pipdata's record-keeping files (`R/dependency_*.R`,
`R/code_fingerprint.R`, `R/pipeline_*.R`, `R/reconcile_pip_inventory.R`,
`R/pd_run_pipeline.R`) are 6,519 lines. The files that clean, attach
metadata and price-adjust are 4,261 lines (`wc -l`). The bookkeeping is
bigger than the economics.

Important context: the charter's objective *is* an incremental build system
(`compound-gpid.md:12`), and incremental mode and code fingerprints are
Decided (`SYSTEM_DESIGN.md:206,219,292`). So the machinery is not optional in
the long run. The question is what this test needs now.

| Piece (plain words) | What failure it prevents | Almost irreversible? | Faults it caused here | Verdict for now |
|---|---|---|---|---|
| Dependency manifest: pipdata's own record of what was built from which inputs | Redoing unchanged work | No (a rerun costs time only) | F22 (kept on one Mac), F25 (every run re-cleans all 49; cause UNKNOWN), forces `--bootstrap` every run (`R/dependency_bootstrap.R:3`) | Needed by the charter, but in this task it saved no work. Postpone fixes. Note: `SYSTEM_DESIGN.md:202` says *stamp* decides what reruns; pipdata keeps a second record. Owner may want to reconsider (Decided item, not changed). |
| Execution fence: after each save, re-check that no store changed since planning (`pd_revalidate_snapshot`, `R/dependency_execution.R:1019-1069`; 25 call sites) | Another writer changing the shared stores during a run | No. stamp keeps every version; D7 and D10 show pointers are repaired in minutes | F13 (stopped run 1), F23 (stopped the dry run before run 3); first F13 fix cost 350 s per file, now 13 s (handoff `20261209T161500Z`, lines 122-124) | Biggest cost for no benefit in a one-person test. Stop investing; if it stops another run, make it warn, not stop (needs owner). |
| Lease/lock (a "who is writing" flag) | Two runs at once | No | None directly. It lives in the Mac cache (F22), and stamp locking is off on the share anyway: log line "File locking is not supported ... Saving without a lock" (`process-COL-20261209T200009Z.log`, end) | Protects only against two runs on the same Mac. Leave as is. |
| Code fingerprints (hash of the code that made a file) | Stale outputs after a code change | No | F23 (compare of whole tables with `identical()`) | Decided (`SYSTEM_DESIGN.md:219`). Keep. |
| Checkpoints: save the shared list and release list after every survey | Losing progress if a run dies | No (rerun, ~30 min) | F10, F20 (456 columns in the shared production list), F21, F24; 54 of 81 saves in run 3 were the two lists (handoff `20261209T193523Z`, lines 138-144) | Too frequent. Postpone redesign; propose "once per step" later. |
| Invalidate a failed survey's pointers (`pd_invalidate_failed_action`) | A release using an old output after its rebuild failed: wrong numbers published | Yes, for a real release | None | Keep. |
| stamp versioned store | Losing history; reproducibility | Yes | F17, F18 (Mac/share) | Decided (`SYSTEM_DESIGN.md:254,282`). Keep. |
| Separate run library with pinned versions (`tools/release-run/install-main.R`) | Running unknown code; gives exact SHAs | Supports reproducibility | None | Keep (114 lines, cheap). |

Would a simpler design have reached the comparison sooner? For the
*numbers*, yes: no step of F13, F19, F20, F22, F23 or F24 touches a welfare
value; each stopped the run before metadata and price adjustment could start.
An estimate from the logs: the dry run cleans a file in 14-25 s
(`process-dry-run-COL-20261209T194402Z.log`); the real run took 31.5 min for
52 files, about 38 s each. So roughly 15-20 s per file goes to saves, list
writes and checks (estimate, not measured).

Earlier in the same task, two pipdata catalog checks refused normal
datalibweb data and had to be relaxed (handoff `20261208T162355Z`, lines
34-61), and a strict type check lost a 32-minute validation run (handoff
`20261208T212000Z`, lines 141-145, 250-251). Same pattern: strictness that
blocks real data.

## B. Process complexity (how we work)

Volume: 13 handoffs, 2,456 lines (132 KB) in about 46 hours. pipsystem since
2026-12-07: 3,262 lines of Markdown added, 1,072 lines of R (`git log
--numstat`). The plan is 355 lines; AGENTS.md asks for about two pages
(rule 5). Three real runs happened in one day, so the loop itself is not slow.
The cost is in writing and in owner reading time.

| Practice | Earned its cost? | Evidence |
|---|---|---|
| No-write check before each run (`process-dry-run.R`) | Yes | Caught F14 and F23 before any write. But it predicts "new content" badly: 48 predicted before run 3, 27 actually saved (logs `194402Z` and run 3). Trust its stop/no-stop answer only. |
| Printing every error (F11 fix) | Yes | Run 1's messages were lost without it. |
| Read-only checks of the stores after a run | Yes | Found the 456 columns (F20) and the half save (F18). |
| Per-run owner approval | Required | Runs write to the shared production stores; AGENTS.md Autonomy gate. Cost is waiting time, not avoidable while runs write there. |
| Mutation checks on new tests | Cheap, fine | Minutes each; proved tests fail on old code. |
| Full-suite reruns after each fix | Partly | Caught one changed test (V10, D9). 45 baseline errors on the Mac make each rerun noisy. |
| Numbered findings and decisions | Yes, but trim | Useful for the owner. 4 of 25 "findings" are plain facts (F5, F6, F7, F12). |
| One long handoff per run, plan updates, ClickUp comment per run (15 so far), long comments in `install-main.R` (lines 62-75) | No | The same facts are written 3-4 times. No fault was caught by this text. |

## C. Classification of F1-F25

Classes: (i) our own safety/bookkeeping code; (ii) core data logic; (iii)
Mac or network share; (iv) run scripts; (v) other (package wiring or the data
itself); "fact" = not a fault.

| # | Short | Class | Stopped a real run? |
|---|---|---|---|
| F1 | Guard stops when a survey processed before is not validated now | (i) | Would have (fixed before run 1) |
| F2 | Three tests pinned that stop | (i) | - |
| F3 | pipdata reads release from options pipfun never sets | (v) wiring | Would have |
| F4 | `pip_deflated` store not registered by the process function | (v) wiring | Would have |
| F5 | Bootstrap can limit a run to chosen surveys | fact | - |
| F6 | Stage writes the shared list from the table it gets | fact | - |
| F7 | PFW and list counts | fact | - |
| F8 | Every version of a survey would be cleaned (newest-version rule missing) | (ii) | Would have |
| F9 | Planning checked all 4,148 rows; 354 lack PCE/CPI | (i), data trigger | Would have |
| F10 | Release inventory written as a full copy at every checkpoint | (i) | No |
| F11 | Script hid error messages | (iv) | No |
| F12 | What run 1 wrote | fact | - |
| F13 | Receipt matched to store row by address as text | (i), Mac trigger (iii) | Yes, run 1 |
| F14 | haven not loaded | (ii) | Would have |
| F15 | Missing-welfare check before the drop step | (ii) | Would have |
| F16 | Three old GROUP files lack `gd_type` | (v) data | No (expected) |
| F17 | Mac rounding gives new hash and version | (iii) | No |
| F18 | Share refused a folder rename | (iii) | Yes, run 2, with F19 |
| F19 | One failed save stopped the whole run | (i) | Yes, run 2 |
| F20 | Checkpoint join added 19 columns per survey | (i) | No, but damaged the shared list |
| F21 | 22 rows lost metadata pointers | (i) consequence | No |
| F22 | Manifest and lock on one Mac | (i) | No |
| F23 | Index left on fingerprint table; `identical()` failed | (i) | Yes, dry run before run 3 |
| F24 | New rows without `welfare_type` blocked metadata planning for all 49 | (i) | Yes, run 3 |
| F25 | Every run re-cleans every file | (i), cause UNKNOWN | No; costs ~30 min per run |

Totals: (i) 12, (ii) 3, (iii) 2, (iv) 1, (v) 3, facts 4. Of the 21 real
faults, 12 (57%) are in our own bookkeeping. Of the 5 run stops (runs 1-3 and
the pre-run-3 dry run, counting run 2 once), 4 involve class (i); only F18 is
purely the share, and F19 turned it into a full stop. No fault so far was a
wrong number.

## D. Shortest honest path to "one Colombia mean compared"

State at 21:58Z (temp-share logs, read only): D10 was saved (shared list
`729c4a59ce8687d2`, `repair-welfare-type-20261209T215832Z.log`) and run 4
started. The target survey is already cleaned: run 3 saved
`COL_2023_GEIH_INC_GPWG` as version `8682cf8f1f999284` (run 3 log).

1. **If run 4 finishes metadata and price adjustment:** run the ready script
   `compare-published-COL.R` (temp share). Done.
2. **Read-only number check, possible now, no writes:** load the cleaned
   survey and call `pipdata::pd_deflation(dt, cpi, ppp, pop)` with this
   release's aux tables (legacy mode, `R/pd_deflation.R:488-499`), then the
   weighted mean of the 2021 PPP welfare column against 18.981452868896.
   Do not use mode B (`pip_id` only): it falls back to the newest stored
   metadata, which is the August one built from August aux
   (`R/pd_deflation.R:303-345`). UNKNOWN whether legacy mode still runs on
   this data; a read-only run settles it. A PASS checks the numbers, not the
   pipeline route.
3. **If run 4 stops in metadata or price adjustment:** fix that fault, then
   run one survey, not 49: `pd_run_pipeline(inv = <the validated row of
   COL_2023_GEIH_V01_M_V02_A_GMD_GPWG>, bootstrap = TRUE)`. Pass `inv`, not
   `countries = "COL"` plus `bootstrap_entities`: planning computes facts for
   every list row in `scope_surveys = inv$survey_id`
   (`R/pd_run_pipeline.R:620,705,755`; `R/dependency_execution.R:760-761`),
   so with all of Colombia in scope one bad row stops planning for all (as
   F24 did). Blocker: `run-release.R` passes only `verbose`, `bootstrap`,
   `countries` (lines 248-252); it needs a small option. By reading, the one
   survey would still be re-cleaned (F25), about 20-40 s. Not verified by a
   run.

## E. Recommendations, ranked by time saved

1. **Stop doing: testing later steps with full-country runs.** Use one survey
   end to end (D, path 3), then Colombia once. Saves ~30 min per try and 50+
   list versions per run. Risk: faults that appear only with many surveys
   (F20 showed at the 2nd checkpoint) are found one run later. Owner: each
   real run still needs approval (writes shared stores); the script option
   does not.
2. **Keep, do now: the read-only number check (D, path 2).** Minutes. Tells
   whether the economics is right, apart from the bookkeeping. Risk: legacy
   route may differ from the pipeline route. Owner: not a gate (read only).
3. **Postpone to Later: more hardening of the fence, manifest, lease and F25.**
   Do not fix F22 or redesign checkpoints before the first PASS. If the fence
   stops another run with no real change, propose turning that stop into a
   warning. Risk: a concurrent writer goes unnoticed; near zero with one
   operator, and stamp keeps every version. Owner: yes for any behaviour
   change pinned by tests.
4. **Stop doing: per-run long handoffs and restating facts.** One handoff per
   day or per decision point, plan cut to two pages (move F/D tables to an
   appendix), ClickUp once a day. Saves owner reading time and agent writing
   time. Risk: thinner trail; Git and logs keep the facts. Owner: yes, it
   changes AGENTS.md rules.
5. **Postpone: full-suite reruns after every fix.** Run the touched test
   files plus the no-write check; full suite once before merge. Risk: a
   regression found later, before merge. Owner: no.
6. **Keep:** no-write check (stop/no-stop only), printing all errors, the
   pinned run library, stamp versions, invalidation of failed surveys,
   per-run approval while runs write to production stores.
7. **Postpone, for the owner to reconsider after the first PASS:** (a)
   pipdata's own manifest next to stamp, given `SYSTEM_DESIGN.md:202`
   (Decided: stamp decides what reruns); (b) checkpoints once per step, not
   per survey; (c) whether test releases should write to the shared
   production stores (F20 damaged the shared list). Owner: yes, design.

## F. Verdict

Partly yes. The code is overbuilt for this stage: 12 of 21 real faults, and
4 of 5 run stops, came from our own safety and bookkeeping code (fence,
checkpoints, manifest), not from data or economics; none produced a wrong
number. That code is the charter's goal, so it is not waste, but it is being
hardened before one survey has gone end to end. The process is also heavy:
about three lines of text per line of code, and each run tests all 49 files
when one would do. The per-run approvals, the no-write check and the stamp
store are necessary and should stay. The fix is order, not deletion: one
survey to a published-PIP comparison first, then breadth, then hardening.

## Changes

NONE, apart from this report.

## Checks run

Read only: the files listed in the task; `git rev-parse`, `git status
--short`, `git log`, `git log --numstat`, `wc -l`, `grep`, `sed` on the
checkouts above; `ls`, `cat`, `grep` on logs in
`kilo_temp/release-run-20261207/`. No R, no tests, no runs.

## Gaps

- Time per part of a run (saves, list writes, fence) was not measured; the
  15-20 s per file is an estimate from two logs.
- UNKNOWN: whether `pd_deflation()` legacy mode runs on current data, and
  whether a one-survey `inv` run plans cleanly. Both need a run.
- UNKNOWN: cause of F25. Untested idea: the store catalog has two rows per
  file (Windows and Mac address; handoff `20261208T162355Z`, lines 223-225),
  and `pd_catalog_receipt()` picks by `created_at`
  (`R/dependency_execution.R:601-610`).
- Run 4 was in progress; its result is not in this review.
- Full-suite run time and owner waiting time are not in any log.
- Classification of F14 as (ii) and F3/F4 as (v) is a judgement call.
- `compound-gpid.md` was last reviewed 2026-11-25; its Current Focus may be
  out of date.
- New terms were not added to `GLOSSARY.md`: this review was read only.
