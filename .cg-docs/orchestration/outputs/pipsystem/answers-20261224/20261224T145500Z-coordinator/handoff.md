---
schema: pip-handoff-v2
project: pipsystem
task: answers-20261224
run: 20261224T145500Z-coordinator
status: completed
updated: 2026-12-24T15:12:00Z
owner: main coordinator (Opus), thread "Portable Stamp Record Lookup"
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: c1040c73adb958dc27bfa93ed5fdeb35f6fb372c pushed; the commit that adds these last lines follows it
plan: NONE
next: Andres answers question 13 and starts the Windows steps below (NEXT.md, questions 12 and 7)
---

# Andres's answers of December 24

## Summary
Andres, 2026-12-24T14:51Z: "go ahead with all your recommendations, including the pipsystem push. 1 A and push, 7 A, 8 B,
9 A, 10 A. I also added the datalibweb token. Please confirm." All five are carried out as far as this Mac allows. The
Windows part needs Andres. Nothing was installed in a release library, no stage was run, nothing was saved in the release.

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

## On Windows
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
- `validate` and `process` may take several hours. If one stops, give the same command again: saved work is not repeated.
- Good end: "Finished" without failures, or a list of the surveys that failed with their reasons.

## Gaps
- Nothing of this was run on Windows. The library folder and the start of the stages there are read from the code only.
- The Mac's release library still has stamp `748bec3`, pipster `dfd8387`, pipdata `593173c` (question 13).
- If a survey's GPWG exists but was refused in cleaning and it also has HIST, HIST would be used. No such survey today.
- The approval and the plan of 2026-12-14 (superseded) no longer match their recorded code, because an address was taken out.
- Astra's pipdata tests and this run are local; the packages have no automatic check on GitHub for these branches (UNKNOWN).
- Untracked `m3-continue/20261223T013443Z-coordinator/records-test.R` holds an address. Do not commit it as it is.
- ClickUp sync: 2026-12-24T15:08Z, verified by read-back: comment 1700670000066420 on 1gar0bknz25, key
  `[host-op:pipsystem-m3-answers-20261224-v1]`; it covers the notes that were pending since December 23. 4 calls. Pending:
  1gar0bknz55 when M3 task 11 ends (question 12).
- Scratch that can be deleted: `~/temp/pip-runs/q10a`. The install trial is already deleted.
