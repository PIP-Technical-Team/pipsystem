# What comes next

**Status: RUN** (write PAUSE to stop: a session that finds PAUSE ends at once)

**Running now:** the main coordinator, since 2026-12-24T14:55Z, in Andres's thread "Portable Stamp Record
Lookup". It carries out the answers just below and holds `pipsystem`, `pipdata`, `pipster` and `stamp`. A timer
session that starts now ends at once.

**Last daily page:** 2026-12-24

The timer's sessions read this file first and update it last. Rules:
`AGENTS.md`, "Working without Andres". The full task list is
`DELIVERY_PLAN.md`; this file only points to it. "Andres" is the user;
"coordinator" is the AI session.

## Andres's answers of December 24

In the thread "Portable Stamp Record Lookup", 2026-12-24T14:51Z, in Andres's words: "go ahead with all your
recommendations, including the pipsystem push. 1 A and push, 7 A, 8 B, 9 A, 10 A. I also added the
datalibweb token. Please confirm."

These settle questions 1, 7, 8, 9 and 10. Questions 2, 3, 4, 6, 11 and 12 were not named and stay open.

## Finished: two sessions Andres asked for on December 23

Both have finished, so `pipdata`, `pipster` and `dlw` are free again. Andres, 2026-12-23, thread "Portable Stamp Record Lookup": "I think we
need to divide the work in to different sessions, apart from the main coordinator session:
SESSION 1: 5 average, 7 yes, 8 yes." and "SESSION 2 [...] work on adding that
functionality into `dlw`" (the `fileserver` option of the Stata package `datalibweb`).

- **Session 1** finished locally with a clean review. See questions 5, 7 and 8 and handoff
  `session-1-answers/20261224T004103Z-coordinator`. No release files changed.
- **Session 2** finished 4 A. The drive worked. Estimates are saved for 15 of 16 surveys.
  See question 4 and handoff `session-2-dlw-fileserver/20261224T010006Z-coordinator`.
  The main coordinator reports that a separate dlw test run removed the Mac's
  saved Datalibweb token, so isolate future tests with `R_KEYRING_BACKEND=env`.

## Ready, in this order

1. **Push the repair of a store's damaged list of files.** Stamp `1be5412`, branch `feat/rebuild-catalog`, only on this Mac.
   The seventeenth fresh Astra said PUSH on 2026-12-24 at 11:29Z, after the sixth session of the day, so it was not
   pushed. Confirm that the head is still `1be5412`, read the diff for private addresses, push that branch and nothing else, and
   close handoff `rebuild-catalog/20261224T062905Z-coordinator`. Its two small corrections of the help go in a later commit.
   pipdata `965511c` stays local (questions 5, 9 and 10). Do not run the repair on a real store: that needs Andres.
2. **stamp takes a hand-copied folder for the original.** When somebody copies `sub/x.rds` to `x.rds` inside a store
   and saves `x.rds`, the save joins the versions of `sub/x.rds`. Cause: `.st_artifact_id_legacy()`. Low priority: checked
   on 2026-12-24, no registered store has a file in a subfolder, so it did not happen and cannot today. Repair in stamp
   after the push of item 1. Evidence: `unrecorded-files/20261224T093049Z-coordinator`.
3. **Plan: one rule for addresses in stamp.** One folder can be written in many ways (`~`, `//`, a short name), and each part of
   stamp compares them in its own way. Several of the checks 12 to 17 of item 1 met this cause. Plan first, then code. PIP
   records no parent links today, so this is not urgent. Evidence: Gaps of the handoff of item 1.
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

4. **Drive run for the 16 missing surveys.** Andres answered “4 A. Please go ahead.”
   on 2026-12-23 in “PIP session 2: files from the drive in dlw”. One run only.
   The approved scope is in `b359b5b`. Session 2 pushed `dlw` branch
   `feat/fileserver` at `602de5b` and installed it in the Mac test library.
   In `20261207_TEST` the drive supplied all 28 files without the online
   service. All passed validation. Of the 27 processed, 12 are for Table
   Maker and 15 gave all seven estimates. None of the 16 uses imputed welfare.
   India 1987 has 24 points with no area labels and separate urban and rural
   means. Obtain the original area labels before attempting an estimate.
   The newest worldwide release record still contains none of the 16.
   Saving a record for just these countries would replace the worldwide list.
   **Should the next worldwide record include the 15 or wait for India?**
   - C (recommended) includes the 15 at the next approved worldwide update
     and leaves India pending. The previous record can be restored.
   - D waits for verified labels and a separately approved India run. This
     delays listing the 15 other surveys. Neither option repeats the download.
   The 16 are BRA 2024, CAN 2022, CHE 2024, COM 2020 and 2024, CRI 2025,
   ECU 2025, IND 1987, ISR 2022, MDA 2024, MEX 2024, MLT 2024, UGA 2023,
   USA 2024, UZB 2025 and ZAF 2022.
5. **Imputed welfare.** Andres answered "5 average" on 2026-12-23 in
   "Portable Stamp Record Lookup" (`6ad4224`). The label survived cleaning and
   price conversion but estimates ignored it. Now each draw counts once.
   All 162 public comparisons passed at 0.01%, and the other 2,904 files
   were unchanged. Local pipster `c0e404f` and pipdata `baccc33`. Questions
   9 and 10 still hold publication. See the Session 1 handoff for R136 and R137.
6. **India 1983 and 1977: which file?** 1983: the grouped file mixes rural and
   urban points without saying which is which, and gdm has a mean for each only, so
   there is no estimate. 1977: the mean agrees with public PIP, the Gini does not
   (0.322 against 0.297), and no use of this file gives 0.297. Blocks these two.

7. (News of 2026-12-24: stamp `615d88b`, branch `fix/version-order`, holds the repaired stamp plus
   the save numbers. Recommended as the stamp to install in A.)
   **May the Windows test release use the repaired packages?** Andres
   answered "7 yes" on 2026-12-23 in "Portable Stamp Record Lookup" to
   `6ad4224`. That covers one worldwide Table Maker run on Windows for
   `20261207_TEST`. Installing packages was outside the question. The old
   code can accept an incomplete save. This blocks M3 task 16.
   - A (recommended) installs stamp, pipster and pipdata in the Windows
     release library after publication and version checks. A wrong version
     can affect later runs. Prior packages can be reinstalled.
   - B leaves the library unchanged and defers the run. See the handoff
     for the order of checks and the Windows commands.
8. **Who decides when to repeat an estimate?** Andres answered "8 yes" on
   2026-12-23 in "Portable Stamp Record Lookup" to `6ad4224`. A method change
   repeats only that estimate. The storage choice remains open. Two places
   currently decide when to repeat work and once missed a coverage change.
   - A keeps stamp responsible as designed. At the Mac test rate, 20,000
     separate results would take about 17 h 40 min to save and 1 h 36 min
     to read. Recommended before committing to A, repeat the timing on Windows.
   - B keeps seven tables and gives pipdata responsibility. This requires
     changing the design. The same 60 made-up rows took 3.17 s to save
     together and 0.36 s to read, against 63.62 s and 5.74 s in 20 files.
   - Neither choice blocks the estimates repair. No design change was made.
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

12. **Run one test on Windows** (M3 task 11, step 6). stamp must accept its own records when a
    store is opened from Windows and from this Mac. Root cause it tests: records used to name a
    store by its address, which differs between the two. The half on this Mac passed on
    2026-12-24. Made-up files only; it installs nothing and takes a few minutes. Andres
    approved step 6 on 2026-12-22. In R on Windows, with the kilo_temp folder of
    `.pip-storage-map.md` in place of `<kilo_temp>`:
    `source("<kilo_temp>/m3-records/records-test.R"); records_test()`
    Then reply with the RESULT line. After that a session runs it on this Mac again, deletes the
    folder and writes one ClickUp comment on 1gar0bknz55. Blocks the end of task 11.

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
| 2026-12-24T05:29Z | M3 task 11, step 6 (the part on this Mac), then stamp numbers its saves | done: the Mac half passed, question 12 is new; stamp `615d88b` pushed to `fix/version-order` after two clean reviews | `version-order/20261224T052900Z-coordinator` |
| 2026-12-24T06:29Z | Repair pipdata's `rebuild_stamp_catalog.R` | built, reviewed and repaired; two last checks were running when the next session began | `rebuild-catalog/20261224T062905Z-coordinator` |
| 2026-12-24T07:29Z | The same, going on | Astra said HOLD with 4 real faults; all repaired (`d011c19`, local), suite and 12 real stores clean; the last check could not be started from that session | `rebuild-catalog/20261224T062905Z-coordinator` |
| 2026-12-24T08:29Z | Last check of the catalog rebuild, then its push | eight checks (2 to 9) said HOLD, each with real faults, all repaired (`6262855`, local) | `rebuild-catalog/20261224T062905Z-coordinator` |
| 2026-12-24T09:30Z | Tenth check of the catalog rebuild; meanwhile, read-only, the 17 files of `pip_deflated` | tenth check said HOLD: 2 faults, reproduced, a third found, not repaired yet; the 17 files come from a trial run stopped halfway, nothing to repair | `rebuild-catalog/20261224T062905Z-coordinator`, `unrecorded-files/20261224T093049Z-coordinator` |
| 2026-12-24T10:29Z | Repair after the tenth check of the catalog rebuild | done, not pushed: checks 10 to 16 said HOLD, all repaired (`1be5412`, local); check 17 said PUSH after the session | `rebuild-catalog/20261224T062905Z-coordinator` |
