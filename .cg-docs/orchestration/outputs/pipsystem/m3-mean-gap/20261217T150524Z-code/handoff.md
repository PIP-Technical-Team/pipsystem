---
schema: pip-handoff-v2
project: pipsystem
task: m3-mean-gap
run: 20261217T150524Z-code
status: completed
updated: 2026-12-17T15:20:00Z
owner: Claude Code (coordinator; merge, install and rerun approved by Andres 2026-12-17)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: d925057a29ae3cf54b31f7dd4855ed2640108300 (start; this handoff is committed after)
plan: NONE
next: install pipdata 0491280 (use_groupdata) and pipaux f07dc81, then merge proposals for those branches; methods harvest
---

# wbpip mean fix on DEV_v2, installed; CHN and COL GROUP saved at the gdm mean

## Summary

The fix is on wbpip DEV_v2 and in the release library. The CHN and COL clean-only rerun saved 75 files, 0 failed. All 53 saved GROUP areas (BGD, CHN, COL) now average their gdm mean (max |gap| 0.0000%). The 4 areas that missed before (CHN 1990 and 1993 rural, COL 1980 and 1989) were never saved before this run: their only version is today's.

## Changes

- wbpip (`/Users/acastanedaa/Developer/pip/wbpip`): pushed branch `fix/synth-mean-rescale-dev` and fast-forwarded origin `DEV_v2` from `fd2c687ed527ebe33d0a7addf9859f72f71ff39f` to `a9be74974f41510372dfda2d20f61b5210df0bf5` (one commit, diff read before the push: `R/sd_create_synth_vector.R` +10, tests +69). Andres: "Yes DEV_v2 is the one." (project chat, 2026-12-17). `git ls-remote origin DEV_v2` → `a9be749…`.
- Release library (`~/Library/Application Support/pipsystem/R/.../main`): `Rscript --vanilla tools/release-run/install-main.R wbpip` → wbpip 0.1.6 RemoteSha `a9be74974f41510372dfda2d20f61b5210df0bf5`. pipdata there stays `a03c9609e4331df70f889f8add179aae1faf91e9`.
- Shared store `pip_pc` and `pip_tm` (release 20261207_TEST): new versions of 75 CHN and COL files (list in kilo_temp `m3-mean-gap/process-saves.csv`). Approved by Andres in this thread ("Yes, run CHN COL process with --bootstrap.").
- pipsystem: this handoff and `saved-means.R`; one row in `experiments/m3/steps.md`; `roadmap.json` statuses; one `GLOSSARY.md` term (local, not in Git).

## Checks run

1. `run-release.R process CHN COL --clean-only --times=m3-mean-gap/stage-times.csv` → stopped before any work: "Unknown legacy provenance requires bootstrap = TRUE." (pipdata `R/dependency_plan.R:252-254` at `0491280`). Nothing written.
2. Same with `--bootstrap` → exit 0, 14:56-15:05 UTC; `selected=75, attempted=75, succeeded=75, failed=0`; conditions file 0 rows.
3. `Rscript --no-init-file <this folder>/saved-means.R` → exit 0; 53 areas, max |gap| 0, 0 NA. Read-only, aggregates only. Before/after for the 4 areas is in handoff `20261216T231008Z-code` (before: -0.140%, -5.674%, -8.986%, -1.588%).
4. stamp catalog of `pip_pc` (`pc_data/surveys/.stamp/catalog.qs2`): the 4 areas have 1 version each, created 2026-12-17; other GROUP files have 2 (the earlier one kept).

## Gaps

- COL GROUP areas are labelled `urban` in the saved files; the earlier analysis called them national. The gdm match used the single gdm row of each survey. Whether `urban` is the right label is UNKNOWN; not analysed.
- Some older catalog rows record paths under `/Volumes/pip-1` (another mount name of the same share). Reads by path may miss them; not analysed.
- pipdata `0491280` (PFW `use_groupdata`) and pipaux `f07dc81` (no country line) are still not installed or merged; this rerun used pipdata `a03c960`.
- Local wbpip `PROD` holds an unpushed merge `8f6a73009a98dedefbae685451482e0624a8df4f` from the stopped PROD plan; PROD on GitHub is unchanged. Not cleaned up (needs Andres).
- Whether production's published poverty numbers for the 4 areas use synthetic data or Lorenz parameters is still UNKNOWN.
- No Syndesmos refresh: no code changed in a mapped checkout this session. ClickUp not updated (milestone not closed).
- Open-item evidence for `SYSTEM_DESIGN.md`: none.
