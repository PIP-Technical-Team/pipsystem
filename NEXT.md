# What comes next

**Status: RUN** (write PAUSE to stop: a session that finds PAUSE ends at once)

**Running now:** nobody

**Last daily page:** 2026-12-23

The timer's sessions read this file first and update it last. Rules:
`AGENTS.md`, "Working without Andres". The full task list is
`DELIVERY_PLAN.md`; this file only points to it. "Andres" is the user;
"coordinator" is the AI session.

## Taken: two sessions Andres asked for on December 23

The timer's sessions leave these alone, and do not edit `pipdata`, `pipster` or `dlw`
while they run. Andres, 2026-12-23, thread "Portable Stamp Record Lookup": "I think we
need to divide the work in to different sessions, apart from the main coordinator session:
SESSION 1: 5 average, 7 yes, 8 yes." and "SESSION 2 [...] work on adding that
functionality into `dlw`" (the `fileserver` option of the Stata package `datalibweb`).

- **Session 1**, thread "PIP session 1: imputations, Table Maker, storage". Owns `pipdata`
  and `pipster`. Question 5 in code; the way to the Windows run of question 7; for question
  8 only a timing on made-up files.
- **Session 2** finished locally. Direct drive access works for all 16 surveys.
  See question 4 and handoff `session-2-dlw-fileserver/20261224T005540Z-coordinator`.

## Ready, in this order

1. **M3 task 11, step 6:** stamp's records between Windows and this Mac.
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
2. **stamp numbers its saves.** Plan `.cg-docs/plans/2026-12-24-stamp-version-order.md`,
   revision 3, steps 1 to 5, on a new branch `fix/version-order` from `71a137b`. Two fresh
   Astra helpers checked the plan ("agree with changes", all taken), so it may start.
   Root cause: stamp works out the newest version from the clock. Not urgent: never seen in
   the test release. A prototype is in the handoff `version-order/20261224T002900Z-coordinator`.
3. **Waits for the end of session 1, which owns `pipdata`: repair its
   `data-raw/rebuild_stamp_catalog.R`,** which writes a store's list of
   files again when it is damaged. Do not run it before that. Root cause: it starts from an
   empty list, so it loses the store's ID, and it asks stamp for identifiers without
   naming the store. Evidence: the same handoff, Gaps. Test on made-up damaged stores.
4. **Next unblocked task** in `DELIVERY_PLAN.md`. Its checkpoint text is of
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

4. **Approve one drive run for the 16 missing surveys?** The online service
   refused these downloads (674, “Not subscribed”). The Mac opened all 28
   exact files on the drive, reading one row each. Eight complete files from
   five other surveys matched PIP. Only the 16 surveys are blocked.
   - A (recommended) lets the coordinator push only `dlw` branch
     `feat/fileserver` at `602de5b`, install that version in the test release
     library and run download, validation, processing and estimates once for
     these 16 surveys in test release `20261207`. Use the saved list of 28
     files and drive access, with no live API calls. Full reads can still
     fail. The run adds saved versions. The old package and previous results
     can be restored, but public code may remain visible.
   - B leaves the test release unchanged while Andres requests subscriptions.
   The 16 are BRA 2024, CAN 2022, CHE 2024, COM 2020 and 2024, CRI 2025,
   ECU 2025, IND 1987, ISR 2022, MDA 2024, MEX 2024, MLT 2024, UGA 2023,
   USA 2024, UZB 2025 and ZAF 2022.
5. **Imputed welfare: average or pool?** Six surveys (NGA 2010, 2012 and 2015, SSD
   2016, ZMB 2022, ZWE 2019). Root cause: the old pipeline calculates each number
   once per imputation and averages (rules R136, R137, without a mark); the new
   code puts all imputations together. The Gini moves by up to 0.23%.
   Recommended: average, as public PIP does and as is usual for imputations.
   Blocks the push of pipdata, because the review counts it as an open finding.
   **Answered 2026-12-23: "5 average".** Session 1 makes the change.
6. **India 1983 and 1977: which file?** 1983: the grouped file mixes rural and
   urban points without saying which is which, and gdm has a mean for each only, so
   there is no estimate. 1977: the mean agrees with public PIP, the Gini does not
   (0.322 against 0.297), and no use of this file gives 0.297. Blocks these two.

7. **Run the files with all variables (Table Maker) for the whole world?** They
   work for Bangladesh, 15 of 15 files. They are larger than the calculator's. Both
   packages are repaired (stamp `71a137b`, pipdata `db06e93`), but the release library
   still holds the old ones, which can record an incomplete file as good. Recommended:
   yes, on the Windows computer, after an install of both in the release library; a
   "yes" covers that install and this one run on the test release. The code changed, so the
   next full `process` calculates every survey again once; the numbers should stay the
   same. stamp keeps what was there. Blocks M3 task 16.
   **Answered 2026-12-23: "7 yes"**, to the text of commit `6ad4224`: the run on the Windows
   computer, on the test release. That text did not name the install in the release library.
   Still open: may both repaired packages be installed there for this run?
8. **Who decides when an estimate is calculated again?** The design says stamp
   (Decided); the code of December 23 lets pipdata decide, with seven tables, one per
   estimate. Root cause: two places decide, and pipdata's list of reasons was not
   complete (it ignored a change of coverage). Blocks nothing: the repair is right
   with both answers.
   - A (recommended): stamp decides, as designed, with one saved result per survey and
     estimate. About 20,000 small files, so first a timing on made-up files.
   - B: keep the seven tables and let pipdata decide. This changes the design.
   - Andres answered "8 yes" on 2026-12-23 to the older text of commit `6ad4224`: one table
     per estimate, so that a change in one method repeats only that estimate. That aim is
     settled and holds in A and in B. A or B is still open: do not read the yes as either.
9. **Shares of each tenth of the population (deciles): keep the published method?**
   When people at the limit of a tenth have the same income, the share depends on the
   order of the rows. Root cause: wbpip gives a whole observation to one tenth instead
   of dividing its weight. Against public PIP, 1,556 of 25,300 shares differ, by 0.002
   percentage points in the middle case and 0.13 at most (the order may not explain
   all). Blocks the push of pipster, and so of pipdata.
   - A (recommended): keep the published method now, push pipster, and list the change
     as a method to decide before a release.
   - B: divide the weight now. More exact, but it changes published numbers.
10. **Two files of one survey in the estimates.** 385 surveys appear twice: 381 with
    BIN and GPWG, 4 with HIST and GPWG. Root cause: the design prefers GPWG but does not
    say where the choice is made, so nothing chooses. Blocks the push of pipdata.
    - A (recommended): the estimates use only the file PFW asks for (`use_microdata`,
      `use_bin`, `use_groupdata`, `use_imputed`).
    - B: keep both, with the kind of file in the name, and choose when the release is
      put together.
11. **May the release runner try again by itself?** `run-release.R` tries failed surveys of
    `process` once more, and starts a stage that stopped with an error up to four more
    times. Root cause: the network drive can fail for a moment, but the design (section 6,
    Decided) says "no automatic runs or retry loops", and nobody settled which one rules.
    Blocks nothing. The other stages now only tell their failures.
    - A (recommended): allow it in the design for one case, work that reads and writes our
      own drive: one second try of what failed in `validate`, `process` and `estimates`.
      Saved work is not done again, and Datalibweb is not asked twice. A stage that
      stopped with an error starts again only when the drive was lost.
    - B: follow the design as written: take out both, and Andres starts the stage again.

## Sessions started by the timer

| Start (UTC) | Item | Result | Handoff |
|---|---|---|---|
| 2026-12-23T02:28Z | M3 task 11, step 5 | done: three errors found and fixed, stamp `63eb100` pushed; step 6 on hold | `m3-continue/20261223T025500Z-coordinator` |
| 2026-12-23T19:29Z | Push of the package branches | held: three reviews found real faults; saved numbers not damaged as far as checked; repair plan ready | `package-push/20261223T192900Z-coordinator` |
| 2026-12-23T20:29Z | Repair stamp | repairs made; the last check was still running when the next session began | `package-push/20261223T204839Z-coordinator` |
| 2026-12-23T21:28Z | Repair stamp, going on | done: reviews 5 to 9 found more, all repaired; review 10 clean; stamp `71a137b` pushed to `perf/batch-saves` | `package-push/20261223T204839Z-coordinator` |
| 2026-12-23T22:29Z | Repair pipdata, steps 4 and 5 | done: `db06e93` on `feat/m3-working-version`, fresh review clean; push waits for questions 5, 9 and 10, and pipster | `package-push/20261223T223000Z-coordinator` |
| 2026-12-23T23:29Z | The runner reports failed estimates | done: the fault was in four stages, not one; all tell their failures now (`64a0b0d`, local); question 11 is new | `runner-failed-estimates/20261223T232900Z-coordinator` |
| 2026-12-24T00:29Z | Plan: the order of versions in stamp | done: plan checked twice and corrected; a prototype works on made-up files; no package changed | `version-order/20261224T002900Z-coordinator` |
