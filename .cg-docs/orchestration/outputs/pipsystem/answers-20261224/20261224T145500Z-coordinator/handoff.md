---
schema: pip-handoff-v2
project: pipsystem
task: answers-20261224
run: 20261224T145500Z-coordinator
status: completed
updated: 2026-12-24T22:17:29Z
owner: main coordinator (Opus), thread "Portable Stamp Record Lookup"
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 68283269a22994259b521bbe811ce35486111bf0; the commits of question 11 follow it, pushed
plan: NONE
next: Andres starts the Windows steps below (NEXT.md, question 7)
---

# Andres's answers of December 24

## Summary
Andres, 2026-12-24T14:51Z: "go ahead with all your recommendations, including the pipsystem push. 1 A and push, 7 A, 8 B,
9 A, 10 A. I also added the datalibweb token. Please confirm." All five are carried out as far as this Mac allows. The
Windows part needs Andres. Later the same day he answered "13 A": see "The release on the Mac brought up to date".

## Changes
- **1 A.** 29 files say `<pip-server>`, `<temp-server>` or `<povcalnet-server>` in place of the addresses. New private file
  `.pip-kilo-temp` (ignored by Git), read by `kilo_temp_path()`. `.cg-docs/config.json` names the folders by their
  `/Volumes` path. The older history keeps the addresses, also in the pushed commit that added `planner-windows.R`.
- **8 B, 9 A.** `SYSTEM_DESIGN.md` sections 5, 6, 7, 10 and 12 (`d24a115`).
- **10 A.** pipdata `2074b080fadec14572d1b74f7a6b0d76d784d66e` (one file per survey, `pd_estimate_inputs()`),
  `d1e56184c8b1451bfba7181537ed36bed4e3a25f` (each validation worker loads haven; the fault session 2 found),
  `cf5f5746f272d58305be1bf1a33fec84f9446ebb` (stamp version in DESCRIPTION). The first two were written by Astra (medium)
  and read by this coordinator.
- **7 A.** `tools/release-run`: `main-library.R`, `run-release.R` and `install-main.R` also work on Windows; the installer
  takes every package from GitHub and names missing packages before it starts.
- **Pushed:** pipster `feat/m3-survey-estimates` `c0e404ffef9290de597081a371bf9868dfaafa2a`; pipdata
  `feat/m3-working-version` `cf5f5746f272d58305be1bf1a33fec84f9446ebb`; stamp `feat/rebuild-catalog`
  `1be54124c0de00447bb716de898168c3c12f9832` (its seventeenth check said PUSH); pipsystem, this branch.
- **dlw** `46a7121`, branch `feat/fileserver`, local: the token tests use a store of their own.

## Checks run
- pipdata full suite, own run on `cf5f574` with stamp `615d88b`: 3,854 checks, 0 failed, the same 44 old errors by name.
  New tests: 18 assertions failed before the change, 0 after (Astra's run).
- Test release, read only: BIN 400, GPWG 1,864, GROUP 166, HIST 110, no survey twice. The 110 surveys that use HIST have no
  GPWG file in Datalibweb's list. The seven method codes did not change through 10 A.
- `tests/release-run`: the three files pass after the change of address and of the runner.
- `git grep` for the three server names in the tracked files: none, except five letters of one in an old command.
- Commits to publish, read for addresses, credentials and emails: pipster 4, stamp 19, pipdata 36, pipsystem all: none new.
- Installer in a throwaway library (`~/temp/pip-runs/install-trial`): all eight packages at the right commits, 39 seconds.
- dlw: with a stand-in token the old tests delete it and the new ones keep it; the real token was the same before and after.
  All test files: 0 failed. `dlw_test_token()`: Datalibweb accepts the token (one call, no survey).

## The release on the Mac brought up to date (question 13 A)
Andres, 2026-12-24T15:30Z: "13 A. Also, these are the results in Windows". Done from 15:32Z to 15:43Z.

- **Install** in the Mac's release library: stamp `615d88b`, pipster `c0e404f`, pipdata `cf5f574` (before: `748bec3`,
  `dfd8387`, `593173c`).
- **`estimates`, all countries:** exit 0, 8.5 minutes, 2,540 files, 17,780 estimates, 0 failed. A second run would repeat 0.
- **Old tables against new:** 385 files left (381 BIN, 4 HIST; each survey also has the file PFW asks for), 0 added, 0
  held twice. Other numbers changed only in six imputed surveys (NGA 2010, 2012, 2015, SSD 2016, ZMB 2022, ZWE 2019),
  and there not in the mean or poverty.
- **`record`, all countries:** exit 0; 8,840 rows: 2,943 processed files (data, metadata and deflated), the seven
  estimate tables and 4 auxiliary files. Of the 2,943, 2,540 have estimates; the other 403 are files PFW does not ask
  for (385) and Table Maker files (18). Without a processed file: IND 1983 and IND 1987, as known.
- **Against public PIP** (`20260922_2021_01_02_PROD`): mean agrees 2,552, differs 30 (before 2,537 of 2,567; the 15 new
  ones all agree). Gini 2,581 and 5. Median 2,551 and 31. MLD 2,581 and 5. Polarization 2,580 and 6. Decile shares
  24,252 and 1,608 (the method, `SYSTEM_DESIGN.md` item 16). Headcount 7,658 and 88.
- **Records test (question 12):** Mac 4 of 4, Windows 24 of 24, Mac on the files Windows saved 12 of 12. The three
  results are in this folder. Its kilo_temp folder is deleted.

To undo: install the old versions, and make these earlier versions the current ones.

| Table | Before | Now |
|---|---|---|
| mean | f60e4a32dfb8fd7e | 93184373284a954c |
| median | 4cf93142605d19f0 | 0534b3563f5be5e5 |
| gini | 46cf9429927f3736 | 33c9b4c2650fd2ca |
| mld | 7b6a8d45f6167a37 | 67efed72a2cf35e5 |
| polarization | a8e4f349e16e3072 | b26fb8804738d277 |
| decile_shares | b3b9eb2b45b7a8fe | 66ef347bc1b866ad |
| poverty | 604aa3e95a032d77 | 66974a19fb3a0a0e |
| release record | 3424722d3de81116 | 67d23f16b0435d61 |

## Questions 2, 3, 4, 6 and 11
Andres, 2026-12-24T16:20Z: "2 and 3, do as you think is best. 4, wait. i still need to check. 6, I don't understand what I
need to do. 11, is not in NEXT.md."

- **2.** GitHub rules `30437454` (pipdata `PROD`) and `30437457` (pipsystem `main`): a pull request is required, no approval
  by a second person, no deletion, no forced push, no exception for administrators. Read back after saving. Both branches
  already got their changes only through pull requests, and no workflow writes to them. 19 people can push to each.
- **3.** Six commits, `e6c3c9f` to `f825c04`: 65 files, all read before. One address taken out (`records-test.R`). The
  three files of `tests/release-run` pass. `get-published.R` was used by committed scripts but was not in Git.
- **6 and 4.** `india-group-files.R` (read only). The file from Datalibweb against our originals in `PIP-Data_QA`:

| Year | Points | Label in the Datalibweb file | V01, Gini | V02, Gini | Public PIP |
|---|---|---|---|---|---|
| 1977 | 29 | yes | 0.3430 | 0.2940 | 0.2970 |
| 1983 | 26 | no | 0.3055 | 0.2692 | 0.2722 |
| 1987 | 24 | no | 0.3132 | 0.2734 | 0.2754 |

  The Ginis are lower bounds (everybody in a group has the mean of the group), with the urban share that public PIP's mean
  implies. The means of V02 by area equal our table of group means (gdm) exactly; those of V01 do not. The 1977 file has
  the same numbers as V01; those of 1983 and 1987 have the same weights as V01.
- **11.** The question was in the file. Markdown viewers count a list again, so its number changed. Now headings.

## The push, and one second try on our own drive (question 11 A)
Andres, 2026-12-24T16:28Z: "push pipsystem, and allow one second try on our drive".

- **Push:** `68283269a22994259b521bbe811ce35486111bf0`, read back from GitHub; seven commits, no address, email or secret.
- **Change:** `run_one_stage()` in `tools/release-run/run-release.R`. `validate`, `process` and `estimates` get one second
  try: at once when something failed, after 5 minutes when the drive was lost. The second result is final. Before, `process`
  got a second try, any stage that stopped was started again up to 4 more times, and without a limit when the drive was lost.
- **Design:** `SYSTEM_DESIGN.md` section 6 (Decided, with his words), and the two places that repeat it.
- **Why a second try repeats only what failed:** read in pipdata `cf5f574`. Only `valid` and `invalid` surveys enter the list
  of validated files (`R/pipdata_validate_gmd.R`), and only estimates that are not `current` are calculated
  (`R/pd_survey_estimates.R:203-223`).
- **Checks:** the three files of `tests/release-run` pass. New cases: each of the three stages passes the second time; a
  drive lost once and lost twice; the other stages are called once; a real error in each of the six stages stops the chain
  at once. Made-up packages and folders on the Mac; not run on the real drive or on Windows.
- **What is lost:** when the drive goes away twice in one stage, or answers with an error while it stays attached, the
  stage ends and Andres gives the same command again.

## On Windows
`Rscript` there started R 4.5.2, whose folder is incomplete ("unable to open the base package"). R 4.5.1 is complete. In each
new PowerShell window, until the Path of Windows is corrected: `$env:Path = "C:\Program Files\R\R-4.5.1\bin;$env:Path"`.

In a terminal (PowerShell or Git Bash). A new folder, because the old checkout there is on `main` from November and has a
saved stash; whether it has uncommitted work could not be read from the Mac.

```
cd E:/PovcalNet/01.personal/wb384996/PIP
git clone --branch plan/m3-widen-to-all-surveys https://github.com/PIP-Technical-Team/pipsystem.git pipsystem-m3
cp pipsystem/.pip-local-root pipsystem-m3/
cd pipsystem-m3
Rscript --no-init-file tools/release-run/install-main.R
Rscript --no-init-file tools/release-run/run-release.R check
Rscript --no-init-file tools/release-run/run-release.R validate --modules=ALL
Rscript --no-init-file tools/release-run/run-release.R process --modules=ALL --bootstrap
```

- The installer writes to a new library in the user's application folder. It changes no other library. To undo: delete it.
- If it says that packages are missing, run the `install.packages()` line it prints, then repeat it.
- `check` must show stamp `615d88beed`, pipster `c0e404ffef`, pipdata `cf5f5746f2` and "registered: TRUE".
- Size of `validate`: 3,837 Table Maker (ALL) files are downloaded, 117 GB, and 108 are validated. It reads every version of
  a survey, not only the newest: 3,729 files wait, of which 1,556 are the newest of their survey. Its time on Windows is
  UNKNOWN. It works in 18 groups of countries and writes one line with the hour after each.
- `validate` and `process` may take several hours. If one stops, give the same command again: saved work is not repeated.
- Good end: "Finished" without failures, or a list of the surveys that failed with their reasons.

### First install on Windows (Andres, 2026-12-24, 12:04 there)
- `stamp`, `pipfun`, `pipload` and `wbpip` were installed. `dlw` stopped with "HTTP error 403. Resource protected by
  organization SAML enforcement", so `pipaux`, `pipster` and `pipdata` were not reached, and `check` stopped at `pipaux`.
- **Cause:** the repositories are public, but the installer sends the computer's GitHub sign-in, and the `worldbank`
  organization refuses one that it did not approve. The same file downloads without a sign-in (HTTP 200).
- **Fix (local, not pushed):** `install-main.R` leaves out a refused sign-in for that package and goes on. `auth_token = NULL`
  is not enough: `remotes` then looks for the stored one again. `check` now names the packages that are not installed, and
  the last line says "give the same command again" only when the drive was lost.
- **Checks:** throwaway libraries on the Mac, `wbpip`, `dlw` and `pipster`: a made-up sign-in that GitHub refuses (401) and
  the normal one both give the right commits. The three files of `tests/release-run` pass. Windows NOT RUN.
- **To go on there without the push:** the line that installs `dlw` alone, then `install-main.R pipaux pipster pipdata`.
- **Second try (Andres, 17:11 there):** `dlw` is installed. `pipaux` was not ("non-zero exit status"), cause UNKNOWN: the
  installer hid the message, went on to `pipster` and `pipdata`, and only `check` stopped. pipdata needs `pipaux`; that it
  gave no warning suggests that another library there has a `pipaux`, of a version not known. Do not run `validate` before
  `check` passes.
- **Fix of the installer (local, not pushed):** after each package it looks whether the asked commit is installed; if not, it
  installs once more with every message, and stops. Tried on the Mac in throwaway libraries: four packages install; with a
  made-up `data.validator` that cannot load, it stops at `pipaux` and prints the reason.
- **Asked of Andres:** one line that loads each package `pipaux` needs and installs `pipaux` with every message.
- **Path:** `Rscript` comes from one entry, `C:\Program Files\R\R-4.5.2\bin`; whether it is the user's or the computer's
  list is UNKNOWN, because the two lines printed no label.

## Gaps
- Nothing of this was run on Windows. The library folder and the start of the stages there are read from the code only.
- The records test ran with stamp `71a137b`. The installed `615d88b` contains it, but was not tested on Windows itself.
- Only 18 Table Maker files are in the release record. After the Windows run `record` must run again for all countries.
- Validation also reads old versions that no release uses (about 2,170 of the 3,729 files). Whether to skip them is not
  decided; it only costs time.
- If a survey's GPWG exists but was refused in cleaning and it also has HIST, HIST would be used. No such survey today.
- The approval and the plan of 2026-12-14 (superseded) no longer match their recorded code, because an address was taken out.
- Astra's pipdata tests and this run are local; the packages have no automatic check on GitHub for these branches (UNKNOWN).
- Untracked `m3-continue/20261223T013443Z-coordinator/records-test.R` holds an address. Do not commit it as it is.
- ClickUp sync: 2026-12-24T15:55Z, verified by read-back. 1gar0bknz25: comments 1700670000066420 (key
  `[host-op:pipsystem-m3-answers-20261224-v1]`) and 1700670000066445 (`[host-op:pipsystem-m3-20261224-25-release-current]`,
  corrected twice in place). 1gar0bknz55: comment 1700670000066435 (`[host-op:pipsystem-m3-20261224-55-records-both]`).
  10 calls today. Pending for the next milestone: the cause of the three India
  surveys, on 1gar0bknz25.
- Scratch that can be deleted: `~/temp/pip-runs/q10a`. The install trial is already deleted.
