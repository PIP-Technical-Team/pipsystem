---
schema: pip-handoff-v2
project: pipsystem
task: session-2-dlw-fileserver
run: 20261224T010006Z-coordinator
status: partial
updated: 2026-12-24T02:31:56Z
owner: Session 2 (Codex Astra)
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: b359b5bc95e4942ac46a9899e504c27857ab1427
plan: .cg-docs/plans/2026-12-24-session-2-drive-run.md revision 1
next: Coordinator seeks verified India 1987 area labels. Andres decides when to include the other 15 in a worldwide record.
---
# Question 4 A, one drive run on 20261207_TEST
## Summary
Andres approved the one branch push, Mac installation and one test run for the 28 files in NEXT.md question 4. No live API or release publication. The branch is published and installed. All 28 files were read in full, saved and validated. Of 27 processed, 12 are for Table Maker and 15 gave seven estimates each. India 1987 remains blocked. No jobs running.
## Changes
- dlw feat/fileserver 602de5b76638b475d9adeb79e13adde191e0d758. Hub b359b5bc95e4942ac46a9899e504c27857ab1427 updated tools/release-run/install-main.R, the plan and NEXT.md. This handoff and NEXT.md close the run. No other package changed. Session 1 edits in the hub are separate.
## Checks run
- git push and git ls-remote (0), branch confirmed. remotes::install_github with no dependency upgrades (0). packageDescription and parse (0) confirmed the same SHA in the main Mac test library and installer. Syndesmos refresh (0).
- Rscript --vanilla (0). Prior inventory 10,609 rows. The saved list matched 28 unavailable files and 16 country-years. All 28 exact drive names and versions matched, 900,791,205 bytes. No previous master rows for the target and no pending changes to the seven estimate tables in the selected countries.
- Rscript --vanilla (0), 01:06:21Z–02:15:54Z. All 28 downloads saved, 10,581 unselected rows identical on read-back. pipdata:::.pipdata_get_gmd_core with selected_filenames and server_catalog_override from the saved rows without data_available, dlw.fileserver enabled. See pipdata R/pipdata_get_gmd.R:522–533,1169–1176,1234–1258,1406–1444.
- Rscript --vanilla (0), saved PFW filtered on inpovcal and the 16 country-years. All 16 have use_imputed = 0. The worldwide record has 8,759 rows, version 3424722d3de81116. Leave it alone because pipdata R/pd_release_record.R:81–86,150–155 would replace it with only selected countries.
- Rscript --vanilla .pipdata_validate_gmd_core (0, partial) passed 27. One ALL file failed with “Can't convert `x` <haven_labelled> to <character>.” In memory, loading haven made the same file pass (46 checks, 11 warnings, no errors). The pending file alone then passed (0). All 6,848 earlier validations remained unchanged.
- Rscript --vanilla pd_run_pipeline, run 35e0cc230c15a691506df98f200411b0 (partial, 81/82 steps). Cleaning passed for 27/28, metadata and price conversion passed for all 27. India 1987 GROUP failed with “No single positive gdm mean for area 'national' (0 rows found).” R/pd_group_synth.R:70–96. Rscript grouped counts (0) found 24/24 blank areas, one urban and one rural mean, zero national. India estimates NOT RUN.
- The strict processing comparison exited 1. Rscript column comparison (0) found all 4,376 prior master rows unchanged in 40 of 41 fields between 99cc2c1d8409fbee and caf2f34f7a0908ea. Only latest_release_version_id advanced from fb563396d93b8541 to a1ede2f65e4fed5f for the whole list, as designed (R/dependency_manifest.R:568–590).
- Rscript --vanilla pd_survey_estimates and pip_read (0). All seven measures calculated for 12 GPWG and 3 BIN files in 15 surveys. All saved input versions and methods matched. Every earlier estimate row was identical. Rscript st_latest and pip_read (0) confirmed the unchanged worldwide record above, zero of the 16 listed. No record run authorized.
## Gaps
- Obtain source area labels before processing India. The separate validator needs to load haven when reading labelled data (R/pipdata_validate_gmd.R:587–623, compare R/inv_dlw_load.R:21–25). Loading it for this run was a stopgap. No pipdata edits. The drive lacks file locks, so the run used one writer.
- The main coordinator reports a separate test run deleted the saved Mac token. dlw tests/testthat/test-utils.R:12–28 sets and removes it. Isolate tests with R_KEYRING_BACKEND=env. No live API or Windows checks in this run. Offline tests and eight full comparisons are in the 20261224T005540Z-coordinator handoff.
- Installed revisions from packageDescription in the release library. pipdata 593173cf01951d984c787d4863ada558f7a97154, stamp 748bec3fb19c7352479061b2d395cb6c1ca41364, pipster dfd83876025bff0bc140f147e59361e301e4ce0f, pipfun a5b8ca60d180921a373080f6a1da0299ebc2629f, pipload 4ef0d90a974cb6ff0725da69373bde421dd04ad5, pipaux f07dc81a7c422f2fb6ee7119ef86340e225dabee, wbpip a9be74974f41510372dfda2d20f61b5210df0bf5.
- Git rev-parse (0). pipdata checkout baccc33d38f0bdbe3342afb4ee1d9a672683b0b0 and pipster c0e404ffef9290de597081a371bf9868dfaafa2a were not used for the run. The hub started at 035d9ff65d61bb63801e02d5d209d251de264d41 with unrelated edits, including AGENTS.md and Session 1 edits to NEXT.md.
- ClickUp sync UNKNOWN, zero calls. Pending comment 1gar0bknz25 (session-2-dlw-fileserver) — dlw pushed and installed on the test Mac. All 28 files read and validated, 27 processed, 15 surveys gave all estimates. Obtain India 1987 area labels. The worldwide record still excludes all 16.
