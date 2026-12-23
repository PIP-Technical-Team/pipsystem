# What comes next

**Status: RUN** (write PAUSE to stop: a session that finds PAUSE ends at once)

**Running now:** nothing. The goal of 2026-12-23T02:38Z, a pipeline that works
from download to estimates, was met at 2026-12-23T18:59Z: handoff
`working-version/20261223T023800Z-coordinator`.

**Last daily page:** 2026-12-23

The timer's sessions read this file first and update it last. Rules:
`AGENTS.md`, "Working without Andres". The full task list is
`DELIVERY_PLAN.md`; this file only points to it. "Andres" is the user;
"coordinator" is the AI session.

## Ready, in this order

1. **Push the package branches of the working pipeline.** They are only on this
   Mac: pipdata `feat/m3-working-version` (`593173c`), pipster
   `feat/m3-survey-estimates` (`dfd8387`), stamp `perf/batch-saves` (`748bec3`).
   First the independent check of `AGENTS.md`, "Working without Andres". No merge,
   no pull request.
2. **On hold: M3 task 11, step 6:** stamp's records between Windows and this Mac.
   Next to do after the push.
   - Steps 1 to 5 are done: stamp `fix/portable-records` is on GitHub at
     `63eb100d07edeb9754903b756d3f43f6e50f93fd`, not merged or installed.
     Handoff `m3-continue/20261223T025500Z-coordinator`; its Gaps say how to run step 6.
   - Andres's approval (2026-12-22, thread "Portable Stamp Record Lookup"):
     "steps 1 to 6; both helpers (Astra at high writes, a fresh Opus at high
     reviews); made-up files in kilo_temp; one push of the new stamp branch
     fix/portable-records". The push is used. "Not approved: merge, pull request,
     release, install in the release library, switching a stage, any real-data run."
   - Done means: Andres has the Windows result. Then one ClickUp comment on
     1gar0bknz55.
3. **Next unblocked task** in `DELIVERY_PLAN.md`. Its checkpoint text is of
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

4. **16 surveys of PFW cannot be downloaded.** Root cause: Datalibweb says "Not
   subscribed" (code 674) for this account, on December 7 and again on December 23.
   Only Andres can ask for the subscriptions: BRA 2024, CAN 2022, CHE 2024, COM
   2020 and 2024, CRI 2025, ECU 2025, IND 1987, ISR 2022, MDA 2024, MEX 2024, MLT
   2024, UGA 2023, USA 2024, UZB 2025, ZAF 2022. Then
   `run-release.R download` for those countries, `validate`, `process`,
   `estimates`. Blocks only those surveys.
5. **Imputed welfare: average or pool?** Six surveys (NGA 2010, 2012 and 2015, SSD
   2016, ZMB 2022, ZWE 2019). Root cause: the old pipeline calculates each number
   once per imputation and averages (rules R136, R137, without a mark); the new
   code puts all imputations together. The Gini moves by up to 0.23%.
   Recommended: average, as public PIP does and as is usual for imputations.
   Blocks nothing.
6. **India 1983 and 1977: which file?** 1983: the grouped file mixes rural and
   urban points without saying which is which, and gdm has a mean for each only, so
   there is no estimate. 1977: the mean agrees with public PIP, the Gini does not
   (0.322 against 0.297), and no use of this file gives 0.297. Blocks these two.

7. **Run the files with all variables (Table Maker) for the whole world?** They
   work for Bangladesh, 15 of 15 files. They are larger than the calculator's.
   Recommended: yes, on the Windows computer. It is a real-data run on the test
   release; stamp keeps what was there. Blocks M3 task 16.
8. **One table per estimate: is that the design?** The estimates are saved as seven
   tables, each with its own versions. `SYSTEM_DESIGN.md` leaves it Open.
   Recommended: yes, because a change in one method then repeats only that
   estimate. Blocks nothing.

## Sessions started by the timer

| Start (UTC) | Item | Result | Handoff |
|---|---|---|---|
| 2026-12-23T02:28Z | M3 task 11, step 5 | done: three errors found and fixed, stamp `63eb100` pushed; step 6 on hold | `m3-continue/20261223T025500Z-coordinator` |
