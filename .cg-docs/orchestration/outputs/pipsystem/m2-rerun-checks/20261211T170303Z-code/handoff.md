---
schema: pip-handoff-v2
project: pipsystem
task: m2-rerun-checks
run: 20261211T170303Z-code
status: partial
updated: 2026-12-11T17:30:00Z
owner: Claude Code (cg-work, Phase 3)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 4482eb7fb7c5ebdf9ea066660c8c1e70bd7b0ded (before this handoff's own commit; d434c47 at start, see Gaps)
plan: .cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md (as committed in 1037b7a), Phase 3 only
next: Andres approves check 1 and runs `zsh <kilo_temp>/m2-rerun-checks-20261211/check1-no-change.sh` (about 30 to 60 minutes); then V3 can be closed.
---

# M2 step 3: rerun checks

## Summary
- **Check 2, one CPI value changed (fixtures): PASS.** V12
  (`test-pd-run-pipeline.R:1604`): 29 of 29 expectations; V13 no-match and
  outside-selection (`:1971`): 16 of 16. Whole file: 431 passed, 0 failed,
  0 errors, 0 skipped.
- **Check 3, old state readable (fixtures): PASS.**
  `test-pd-release-record.R`: 33 of 33; the old-record test ("an older
  record still reads the content it recorded", line 212): 7 of 7.
- **Check 1, nothing changed (real data): NOT RUN.** It needs Andres's
  approval. Its first part, the F25 rerun the plan marks as approved, was
  started and blocked by the session's permission system (no write
  happened). One script now runs the whole check and prints PASS or FAIL.
- **Open question from step 2 (review finding 1), answered from evidence:**
  the price step used the CPI, PPP and population that record
  1bf08b2e775cc226 names. See Checks run, items 3 and 4.

V3 is not complete until check 1 runs. Plan frontmatter left as it is
(`current-phase: 3`).

## Changes
- pipsystem: this handoff only (commit below). No package code; pipdata
  unchanged and clean at 5b410d2b658c0eb1fe2a2544c908adaad23a2a6f.
- Temp share, new folder `kilo_temp/m2-rerun-checks-20261211/`
  (`kilo_temp` = `smb://wbgmsddg001.wb.ad.worldbank.org/povcalnet/01.personal/wb384996/temp/kilo_temp`):
  - `plan-country.R`: read-only plan for one country, the same survey
    choice as `pd_run_pipeline(countries = ...)`; saves nothing, takes no
    lock (adapted from `release-run-20261207/plan-one-survey.R`).
  - `run-test-file.R`: runs one pipdata test file on fixtures and prints
    one line per test; exit 1 on any failure or error.
  - `check1-no-change.sh`: check 1 (writes to the real release; not run).
  - Logs listed under Checks run.
- `GLOSSARY.md` (local, excluded from Git): two terms (Read-only plan,
  Output drift).
- ClickUp: [Step 10: Execute incremental and recovery acceptance suite](https://app.clickup.com/t/1gar0bknz24)
  moved from "to do" to "in progress"; one comment (see Checks run).

## Checks run
1. Checkouts at start: pipsystem feat/release-run-20261207
   d434c47a07925f75a4868c57a2756fa2405eb3ba (uncommitted:
   `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md`, untouched);
   pipdata `/Users/acastanedaa/temp/pip-release-20261207/pipdata`,
   feat/process-what-we-have, 5b410d2b658c0eb1fe2a2544c908adaad23a2a6f,
   clean, equal to upstream. Release library: pipdata installed 5b410d2
   (`plan-COL-before-f25` log), stamp
   df67ba4b5a8ce37990a14acd008fbdbad62e1c97, pipload
   4ef0d90a974cb6ff0725da69373bde421dd04ad5, pipfun
   a5b8ca60d180921a373080f6a1da0299ebc2629f, pipster
   1a3555647f7389f0e7e19ac24abba959181970e0 (check logs, `RemoteSha`).
2. F25 rerun still pending: the last full `process COL` log
   (`release-run-20261207/process-COL-20261210T173111Z.log`, ended
   18:43 UTC) predates the F25 fix run (19:07 UTC); no later full run log.
3. CPI, PPP, population used by the price step: that last full run loaded
   cpi `fb7e9b0ecc1135d0`, ppp `01ef31fb0f075f1f`, pop `612e0af3f6185e5b`,
   pfw `3ef941f81aba888c` (log lines 30-45), the four aux versions of
   record 1bf08b2e775cc226 (step 2 handoff). The one-survey rerun of
   19:07 loaded the same four.
4. Read-only plan, all of Colombia, before the F25 rerun:
   `Rscript --vanilla <kilo_temp>/m2-rerun-checks-20261211/plan-country.R COL`
   → exit 0, log `plan-COL-before-f25-20261211T170333Z.log`. 52 surveys,
   150 steps: clean 48 `rebuild` (reason `output_drift`: the F25 leftover),
   3 `create` (the GROUP files 1980, 1988, 1989; they fail every run, F16),
   1 `none`; metadata 49 `none`; deflate 49 `none`; 0 steps with no build
   history, so the F25 rerun needs no `--bootstrap`. The price step's input
   fingerprint holds, for CPI, PPP and population, the hash of the rows the
   survey uses (`R/dependency_inputs.R:543-560`; compared by content hash,
   `:376-418`). 49 `none` therefore means today's rows equal those the
   price step used. Together with item 3 this closes step 2's review
   finding 1 for Colombia.
5. F25 rerun: `Rscript --no-init-file tools/release-run/run-release.R
   process COL` (log to `release-run-20261207/process-COL-<UTC>.log`) →
   **denied by the session's permission system** before it started
   ("Destructive or Unwanted Actions"). Not retried. Nothing written.
6. Check 2: `Rscript --vanilla <kilo_temp>/m2-rerun-checks-20261211/run-test-file.R
   /Users/acastanedaa/temp/pip-release-20261207/pipdata "^pd-run-pipeline$"`
   → exit 0, log `check2-pd-run-pipeline-20261211T170439Z.log`. 23 tests,
   431 expectations, 0 failed, 0 errors. V12: clean steps all cached; only
   the two Colombia 2018 files redo metadata and price adjustment, with
   reason `aux_cpi_changed`; 0 cleaned-survey writes, 2 metadata, 2
   price-adjusted; a second run caches everything and writes nothing. V13:
   a CPI change that matches no survey, or one outside the selection, does
   no work and leaves the build record identical. **PASS.**
7. Check 3: same runner, filter `"^pd-release-record$"` → exit 0, log
   `check3-pd-release-record-20261211T170715Z.log`. 6 tests, 33
   expectations, 0 failed. The old-record test: after a newer
   price-adjusted file, its mean and a second record, the first record
   still reads mean 2.5 and the first price-adjusted file; the newest
   reads 4. **PASS.**
8. Check 1 script tested without running it: `zsh -n` → syntax ok; its
   log-reading parts on old logs give the counts the earlier handoffs
   report (Dec 10 full run: 0 survey, 48 metadata, 48 price-adjusted, 53 +
   53 list saves; one-survey rerun: 0, 0, 0; means log "computed 48";
   record log "(unchanged, kept)").
9. No pipdata code changed, so no red phase applies: checks 2 and 3 are
   regression checks of code already in 5b410d2.
10. Review route auto: no reviewer run (no package code changed; the one
    new script was checked as in item 8).
11. ClickUp: task 1gar0bknz24 status "in progress"; comment 1700670000042905
    (checks 2 and 3 PASS, check 1 waits for approval).

### Check 1, ready for approval
Command (from any folder; Mac; `/Volumes/povcalnet` is the current mount
of the `kilo_temp` share, checked with `mount` on 2026-12-11):

`zsh /Volumes/povcalnet/01.personal/wb384996/temp/kilo_temp/m2-rerun-checks-20261211/check1-no-change.sh`

- Part 1, F25 rerun: `run-release.R process COL`. Expected: 48 cleans,
  saves skipped as unchanged; 3 GROUP failures (F16); list checkpoints
  saved.
- Part 2, read-only plan. Expected: only the 3 GROUP clean steps left.
- Part 3, check 1: `process COL`, `means COL`, `record COL`. PASS when all
  exit 0, no file is saved in the survey, metadata, price-adjusted or mean
  stores, the means line has only `current` and `group`, and the record
  says "(unchanged, kept)". List versions saved are counted, not judged.
- Expected time: 30 to 60 minutes (the F25 re-clean took 24 to 47 minutes
  in earlier runs).

## Gaps
- Check 1 NOT RUN (needs Andres; first part blocked by permission). V3
  open.
- The pipsystem branch moved during this run: another session committed
  4482eb7fb7c5ebdf9ea066660c8c1e70bd7b0ded ("docs(design): two products,
  two modules"), which changes `SYSTEM_DESIGN.md` only. Not made, read or
  changed by this run. This handoff's commit sits on top of it.
- "No step runs" in check 1 means no step but the 3 GROUP clean steps,
  which pipdata tries and fails on every run (F16, out of scope).
- Check 1's verdict reads stamp's "Saved [" lines in the logs; it does not
  count versions in the stores directly. Later, if a log ever proves
  incomplete.
- How often lists are saved stays in the plan's Later; check 1 only counts
  them.
- The CPI evidence holds for Colombia only and rests on content hashes of
  the rows each survey uses; a CPI row that no Colombia survey uses can
  change without effect, which is the intended behaviour (V13).
- `check1-no-change.sh` names this Mac's pipsystem path and is run by its
  `/Volumes` path; on another machine or mount name it must be adapted.
- Plan frontmatter and `roadmap.json` not updated (Phase 3 not complete;
  roadmap outside the allowed files).
- Temp share folder `kilo_temp/m2-rerun-checks-20261211/`: keep until V3
  is closed.
