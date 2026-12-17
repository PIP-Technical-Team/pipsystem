---
schema: pip-handoff-v2
project: pipsystem
task: m3-install-groupdata
run: 20261217T194500Z-code
status: completed
updated: 2026-12-17T19:50:00Z
owner: Claude Code (coordinator; install and rerun asked by Andres 2026-12-17)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: f7677c0 (start); install pin 32dd175; this handoff is committed after
plan: NONE
next: propose merges of pipdata feat/m3-save-by-purpose, pipaux fix/gdm-no-country-exception and wbpip DEV_v2 state to Andres; methods harvest
---

# pipdata use_groupdata and pipaux gdm change installed; 4 test countries rerun

## Summary

Release library `/Users/acastanedaa/Library/Application Support/pipsystem/R/arm64/4.6/main` now holds pipdata `0491280a7f1176d5376de6befca7a530199478aa`, pipaux `f07dc81a7c422f2fb6ee7119ef86340e225dabee`, wbpip `a9be74974f41510372dfda2d20f61b5210df0bf5`. The clean-only rerun of COL JPN BGD CHN saved 103 files, 0 failed, 0 conditions. No GROUP file was refused: the 30 GROUP saves equal the 30 PFW rows of these countries with `use_groupdata` = 1 (BGD 3, CHN 23, COL 4), so the rule changes no saved file here.

## Changes

- `tools/release-run/install-main.R`: overrides pinned to pipaux `f07dc81` and pipdata `0491280` (commit `32dd175`).
- Release library: `Rscript --vanilla tools/release-run/install-main.R pipaux pipdata` → both RemoteSha as above.
- Shared stores `pip_pc`, `pip_tm` (release 20261207_TEST): new versions of 103 files (kilo_temp `m3-install-groupdata/process-saves.csv`). Andres in this thread: "Yes, run COL JPN BGD CHN process with --bootstrap."

## Checks run

1. `run-release.R process COL JPN BGD CHN --clean-only --bootstrap --times=m3-install-groupdata/stage-times.csv` → exit 0, 19:31-19:44 (log time); `selected=103, succeeded=103, failed=0`.
2. Saves by module: ALL 27 (pip_tm), GPWG 27, GROUP 30, BIN 13, HIST 6 (pip_pc).
3. PFW of release 20261207_TEST, rows by `use_groupdata` (read-only, counts): BGD 1:3 0:7; CHN 1:23; COL 1:4 0:26; JPN 0:13. Installed pipdata RemoteSha checked in the same R session.

## Gaps

- The count match (30 = 30) is by country totals, not survey by survey.
- pipaux was installed but the `aux` stage was not rerun; the earlier check showed the gdm change alters no saved column (handoff `m3-two-approved-changes`).
- Nothing merged: pipdata, pipaux branches still separate from their bases. Local wbpip PROD still holds the unpushed merge `8f6a730`.
- COL GROUP area label `urban` versus national: still not analysed.
- Andres asked to allow `run-release.R` in project permission settings; Claude may not change its own permissions, so it gave him the two lines to add to `.claude/settings.local.json`. Not done as of this handoff.
- ClickUp not updated (milestone not closed). No Open-item evidence.
