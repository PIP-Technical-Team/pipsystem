# What comes next

**Status: RUN** (write PAUSE to stop: a session that finds PAUSE ends at once)

**Running now:** the main coordinator, since 2026-12-24T15:32Z, in Andres's thread "Portable Stamp Record
Lookup": question 13 A (install on this Mac, then `estimates` and `record` for all countries). It saves to the
release `20261207_TEST`. A timer session that starts now ends at once.

**Last daily page:** 2026-12-24

The timer's sessions read this file first and update it last. Rules:
`AGENTS.md`, "Working without Andres". The full task list is
`DELIVERY_PLAN.md`; this file only points to it. "Andres" is the user;
"coordinator" is the AI session.

## Andres's answers of December 24

In the thread "Portable Stamp Record Lookup", 2026-12-24T14:51Z, in Andres's words: "go ahead with all your
recommendations, including the pipsystem push. 1 A and push, 7 A, 8 B, 9 A, 10 A. I also added the
datalibweb token. Please confirm."

Done the same day, see handoff `answers-20261224/20261224T145500Z-coordinator`:

- **1 A and push:** the server addresses are out of today's files. Scripts read them from `.pip-local-root` and
  `.pip-kilo-temp`, which Git ignores. pipsystem is pushed. The older history on GitHub keeps the addresses.
- **7 A:** the installer and the runner now also work on Windows. Andres starts them there: see question 7.
- **8 B:** written in `SYSTEM_DESIGN.md`, section 6: seven tables, pipdata decides which rows are repeated.
- **9 A:** pipster `c0e404f` pushed to `feat/m3-survey-estimates`. The method of the shares is item 16 of the open
  questions in `SYSTEM_DESIGN.md`, to decide before a release.
- **10 A:** the estimates use only the file PFW asks for. pipdata `cf5f574` pushed to `feat/m3-working-version`.
- The token is saved again and Datalibweb accepts it. The `dlw` tests no longer touch it (`46a7121`, local).

Questions 2, 3, 4, 6, 11 and 12 were not named and stay open. Question 13 is new.

Andres, 2026-12-24T15:30Z, same thread: "13 A." It covers the install of the versions of `install-main.R` in the
Mac's release library, and one run of `estimates` and `record` for all countries of `20261207_TEST`, with the 15
surveys of question 4 (option C). He also ran the test of question 12 on Windows: PASS, 24 of 24.

## Ready, in this order

1. **Small corrections of the help of `st_rebuild_catalog()`** in stamp, findings 2 and 3 of its seventeenth check. The
   branch `feat/rebuild-catalog` is pushed at `1be5412`. Do not run the repair on a real store: that needs Andres.
2. **stamp takes a hand-copied folder for the original.** When somebody copies `sub/x.rds` to `x.rds` inside a store
   and saves `x.rds`, the save joins the versions of `sub/x.rds`. Cause: `.st_artifact_id_legacy()`. Low priority: checked
   on 2026-12-24, no registered store has a file in a subfolder, so it did not happen and cannot today. Evidence: `unrecorded-files/20261224T093049Z-coordinator`.
3. **Plan: one rule for addresses in stamp.** One folder can be written in many ways (`~`, `//`, a short name), and each part of
   stamp compares them in its own way. Several of the checks 12 to 17 of the catalog rebuild met this cause. Plan first, then code. PIP
   records no parent links today, so this is not urgent. Evidence: Gaps of `rebuild-catalog/20261224T062905Z-coordinator`.
4. **Next unblocked task** in `DELIVERY_PLAN.md`. Its checkpoint text is of
   December 18: read the latest handoffs and `experiments/m3/steps.md` first, and
   check that the task is still open and needs no real-data run.

## Waiting for Andres

Answer in the timer's thread or in any PIP session, for example "1 A, 2 yes".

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
6. **India 1983 and 1977: which file?** 1983: the grouped file mixes rural and
   urban points without saying which is which, and gdm has a mean for each only, so
   there is no estimate. 1977: the mean agrees with public PIP, the Gini does not
   (0.322 against 0.297), and no use of this file gives 0.297. Blocks these two.

7. **Andres's step: the Table Maker run on Windows** (M3 task 16). Approved ("7 yes" on 2026-12-23, "7 A" on
   2026-12-24): one worldwide run for `20261207_TEST` and the install on Windows. No computer with Windows is linked to
   T3 Code, so only Andres can start it. The commands are in the handoff of December 24, "On Windows". Do question 12
   first. While it runs, no session may save to the release from the Mac.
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

13. **Bring the test release up to date on this Mac?** The release library here still has the old packages. So the saved
    estimates still use the old average for six imputed surveys, still hold 385 surveys twice, and the release record
    lacks the 15 new surveys. The old stamp can also take a file saved in part for a good one.
    - A (recommended): install the versions of `install-main.R` in the Mac's release library, then run `estimates` and
      `record` for all countries. All estimates are calculated again once (about 15 minutes in the last full run). Do it
      before the Windows run, because only one computer may save at a time. It includes the 15 surveys of question 4
      (its option C). It can be undone: the earlier versions stay saved, and the old packages can be installed again.
    - B: wait until the Windows run has ended.
    Blocks a correct release record.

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
