# What comes next

**Status: RUN** (write PAUSE to stop: a session that finds PAUSE ends at once)

**Running now:** nobody.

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

Questions 2, 3, 6 and 11 were not named then.

Andres, 2026-12-24T15:30Z, same thread: "13 A." It covers the install of the versions of `install-main.R` in the
Mac's release library, and one run of `estimates` and `record` for all countries of `20261207_TEST`, with the 15
surveys of question 4 (option C). He also ran the test of question 12 on Windows: PASS, 24 of 24.

Done the same day, 15:32Z to 15:43Z, same handoff:

- **13 A:** the Mac's release library has the new versions. All estimates were calculated again (2,540 files, 0 failed).
  The 385 extra files, which made surveys count twice, are gone. The worldwide record `67d23f16b0435d61` holds 2,943
  processed files, with the 15 surveys of question 4. The approval is used up.
- **12:** the records test passed on both computers. Its folder is deleted. M3 task 11, step 6 is done.

Andres, 2026-12-24T16:20Z, same thread: "Regarding the questions in NEXT.md: 2 and 3, do as you think is best. 4, wait. i
still need to check. 6, I don't understand what I need to do. 11, is not in NEXT.md." Done the same day, same handoff:

- **2:** pipdata `PROD` and pipsystem `main` now change only through a pull request, for everybody. No approval by a
  second person is asked. To undo: delete the rule in the repository's settings, under Rules.
- **3:** the old uncommitted files are committed in six parts (`e6c3c9f` to `f825c04`), pushed.
- **6 and 4** have one cause, found the same day: see question 6. **11** was here, but a viewer showed it as 7.

Andres, 2026-12-24T16:28Z, same thread: "push pipsystem, and allow one second try on our drive". Done the same day, same
handoff. The approval of the push covers these commits only.

- **11 A:** `validate`, `process` and `estimates` get one second try, also when the drive was lost. No other stage does, and
  nothing repeats without a limit. Written in `SYSTEM_DESIGN.md`, section 6; code in `run-release.R`.
- **pipsystem** is pushed.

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

Each question is a heading with its number. Never write them as a numbered list: a viewer counts a list again from its first
number, so Andres saw 2, 3, 4, 5, 6, 7 for 2, 3, 4, 6, 7, 11.

### Question 6 (with question 4): India 1977, 1983 and 1987

**Root cause:** Datalibweb gives an old version (V01) of these three grouped files. Our originals in `PIP-Data_QA` also have a
newer one (V02), which has the rural or urban label on every point and the means of our table of group means. Public PIP
fits V02: with V01 the Gini of 1977 is 0.343, with V02 0.294 (both a little low by construction), and public PIP has 0.297.
In the files from Datalibweb for 1983 and 1987 the label is missing altogether, so there is no estimate.
Of 175 grouped surveys, only these three and Morocco 1990 and 1998 are older in Datalibweb than our original; no published
grouped result uses the two of Morocco.

- **A (recommended):** Andres asks the person who loads the grouped files into Datalibweb to load V02 of the three. This
  repairs the source for everybody. Then one normal download and run for India, which needs a new approval.
- **B:** leave it for now: 1977 keeps a different Gini, 1983 and 1987 have no result.
- Not proposed: reading these three from our own drive. It would be an exception by survey, which the design forbids.

Blocks only these three surveys. Andres said about question 4: "wait. i still need to check".

### Question 7: Andres's step, the Table Maker run on Windows

M3 task 16. Approved ("7 yes" on 2026-12-23, "7 A" on
2026-12-24): one worldwide run for `20261207_TEST` and the install on Windows. The Mac has finished, so it can start.
Only Andres can start it: no computer with Windows is linked to T3 Code. The commands are in the handoff of December
24, "On Windows". Until Andres says that it ended, no session saves to the release from the Mac. Afterwards the
worldwide `record` must be saved again, so that the Table Maker files enter it: a new run, which needs a new approval.
On 2026-12-24 `Rscript` on that computer started an incomplete R 4.5.2; the handoff has the lines that use R 4.5.1.
The first install there stopped at `dlw`, because GitHub refused that computer's sign-in; that is solved. The second stopped at
`pipaux`, cause not known yet: Andres has a line that shows it. `validate` waits until `check` passes. The installer now goes
on without a refused sign-in, and stops with the reason when a package fails, in commits that are not pushed: **may the
coordinator push `pipsystem`?**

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
