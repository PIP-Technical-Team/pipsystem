---
schema: pip-handoff-v2
project: pipsystem
task: unrecorded-files
run: 20261224T093049Z-coordinator
status: completed
updated: 2026-12-24T09:33:15Z
owner: coordinator (Opus), timer thread b604a50b-b78a-4fe0-b4d7-2a0b35dfa22b (session of 09:30Z)
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 8caaf12 (start of the session)
plan: NONE
next: nobody; the next approved run of the ALL files (NEXT.md, question 7) records the 17 files again
---

# Why 17 price-adjusted files have no recorded version, and whether a copied folder ever took a save

## Summary
Two read-only questions of NEXT.md (ready items 2 and 3). Nothing was changed in a store or a package.
1. The 17 files come from a trial run that was stopped halfway. Nothing downstream reads them, and the next
   run that includes them records them again by itself. No repair is needed.
2. The fault with copied folders has not touched a registered store, and cannot today: it needs a file
   in a subfolder, and every file is directly in its store's main folder. The fault in stamp stays open, with low priority.

## The 17 files: evidence
- They are the 17 Colombian Table Maker files (ALL) of 2002 to 2020 in `pip_deflated`, saved 04:25Z to 04:34Z of
  December 23 (`list17.R`). Each has one recorded version, of December 10.
- The log `process-pilot-4.log` (scratch `working-version`, last write 04:34:51Z) names the same files with "Saved" and
  ends in the middle of the group, without an end or an error. Who or what stopped it: UNKNOWN.
- Root cause: in a batch (many saves whose records go to the list in one write at the end) stamp writes the file and its
  note first and the list last. A run stopped between the two leaves files that the list does not know. That is by
  design: the list never names something incomplete.
- Why they stayed: the later runs of that day used only the modules GPWG, BIN, GROUP and HIST, not ALL.
- Repair by itself, seen: the same stop left 17 GPWG files too. The next trial (`process-pilot-5.log`) says "No retained
  version matches ...; saving it again to record one" 17 times and saved them. stamp `R/IO_core.R`, `st_save()`, reason
  `unrecorded_version` (since `4d06f4f`).
- Downstream: the shared list and the release list hold the 17 as `deflated = FALSE` without a version (`master.R`). The
  estimates read an exact version (pipdata `R/pd_survey_estimates.R:488-491`) and take only files with one
  (`R/pd_release_record.R:346-352`).

## Copied folders: evidence
- `depth.R`, lists only, 13 registered stores, 23,691 files: 0 in a subfolder, 0 places listed twice, 0 places that are the end
  of another. stamp's `.st_artifact_id_legacy()` takes a file for another only when its recorded place ends like the new one
  (`R/version_store.R:70`), so it needs a subfolder.

## Changes
This folder and NEXT.md. No package, store or release file.

## Checks run
- `list17.R pip_deflated <1..6> 6`: 2,964 files read, 17 without a recorded version, all listed.
- `master.R`: the 17 rows in both lists, read-only. `depth.R`: as above.
- Commits read: pipdata 965511cb1bcc245353348bec1d403b7816eeaba2, stamp cba8dbc4e1ffd6b8f9004fdde03e63c978794072, pipload 83a187acb402477faa97f574aef5907bf6262f67.

## Gaps
- A reader that names no version gets the file on the drive, also when no version was recorded, and pipload's message
  calls it "latest" (pipload `R/pip_read-write.R:127-134`; the help of `st_load()` says so). No call in pipdata, pipster, pipload,
  pipapi or pipsystem's tools reads `pip_deflated` that way (text search). Somebody at a console could.
- That the next ALL run records the 17 is expected from the GPWG case, not run (real data).
- The ready item on copied folders stays in NEXT.md as a stamp repair, after the push of `feat/rebuild-catalog`.
- ClickUp sync: none, 0 calls. Nothing pending from this part.
- Scratch: `/Users/acastanedaa/temp/pip-runs/deflated-17`, can be deleted now.
