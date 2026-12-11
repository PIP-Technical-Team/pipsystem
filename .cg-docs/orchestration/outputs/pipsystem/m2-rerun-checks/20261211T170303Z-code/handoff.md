---
schema: pip-handoff-v2
project: pipsystem
task: m2-rerun-checks
run: 20261211T170303Z-code
status: completed
updated: 2026-12-11T20:30:00Z
owner: Claude Code (cg-work, Phase 3)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 2805a22e9adfccb10dff2ec0843814f38519d9e2 (before the check 1 update commit; d434c47 at start, see Gaps)
plan: .cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md (as committed in 1037b7a), Phase 3 only
next: M3 planning in a new session (prompt given in chat); M3 Current Focus change in compound-gpid.md needs Andres.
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
- **Check 1, nothing changed (real data): PASS.** Andres ran
  `check1-no-change.sh` himself (the session's permission system had
  blocked me from starting it). After the F25 rerun, a second `process
  COL` tried only the 3 GROUP files (F16) and reused the other 147 steps;
  `process`, `means` and `record` saved no file and no list version; the
  means are `current 48`; record 1bf08b2e775cc226 is kept.
- **F25 closed for all of Colombia:** after the rerun the read-only plan
  has no `output_drift` left.
- **Open question from step 2 (review finding 1), answered from evidence:**
  the price step used the CPI, PPP and population that record
  1bf08b2e775cc226 names. See Checks run, items 3 and 4.

**V3: PASS** (three checks, each with a result and a log). Plan
frontmatter: `completed-phases: [1, 2, 3]`; `status` left `active` for
Andres to close.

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
  - `check1-no-change.sh`: check 1 (writes to the real release); run by
    Andres 17:59 to 18:51 UTC.
  - Logs listed under Checks run.
- `GLOSSARY.md` (local, excluded from Git): two terms (Read-only plan,
  Output drift).
- ClickUp: [Step 10: Execute incremental and recovery acceptance suite](https://app.clickup.com/t/1gar0bknz24)
  moved from "to do" to "in progress", then "in review"; two comments
  (see Checks run, items 11 and 13).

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
2. F25 rerun still pending at start: the last full `process COL` log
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
5. F25 rerun by me: `Rscript --no-init-file tools/release-run/run-release.R
   process COL` → **denied by the session's permission system** before it
   started ("Destructive or Unwanted Actions"). Not retried. Nothing
   written. Andres then ran the check 1 script himself (item 12).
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

12. Check 1, run by Andres in his terminal (user message "The command is
    running please monitor."), pipsystem head
    2805a22e9adfccb10dff2ec0843814f38519d9e2, pipdata installed 5b410d2.
    Logs in `kilo_temp/m2-rerun-checks-20261211/`; counts read by me from
    the logs (stamp "Saved [" and "Skip save" lines):
    - Part 1, F25 rerun, `check1-part1-process-COL-20261211T175920Z.log`,
      17:59:20 to 18:49:21 UTC, exit 0: "partial selected=150,
      attempted=147, succeeded=144, failed=3, cached=3"; errors only the 3
      GROUP files (`gd_type_miss`, F16). Saved: 0 survey, 0 metadata, 0
      price-adjusted; skipped as unchanged: 48, 48, 48. Lists: 52 + 52
      versions saved (master inventory, release inventory).
    - Part 2, read-only plan, `check1-part2-plan-COL-20261211T184922Z.log`,
      exit 0: clean 49 `none`, 3 `create` (GROUP); metadata 49 `none`;
      deflate 49 `none`; no `output_drift`; 0 unknown provenance.
    - Part 3, `process COL`, `check1-part3-process-COL-20261211T184934Z.log`,
      57 seconds, exit 0: "failed selected=150, attempted=3, succeeded=0,
      failed=3, cached=147"; the 3 are the GROUP files. Saved: 0 files of
      any kind, 0 list versions (3 + 3 list saves skipped as unchanged).
    - Part 3, `means COL`, `check1-part3-means-COL-20261211T185031Z.log`,
      exit 0: "Survey means: group 1, current 48."; 0 saved.
    - Part 3, `record COL`, `check1-part3-record-COL-20261211T185057Z.log`,
      exit 0: "Nothing changed; the saved record is kept.", "Record version:
      1bf08b2e775cc226 (unchanged, kept)".
    - **Check 1: PASS** against the plan's test: no step runs (but the 3
      GROUP steps, F16), no survey or mean file saved, record kept. List
      versions saved in part 3: 0.
13. ClickUp: second comment 1700670000043480 (check 1 PASS, V3 PASS);
    task 1gar0bknz24 moved to "in review" (old checks T4 to T10, T12 stay
    in the plan's Later, so not Done).

### Check 1, as offered for approval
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

## Follow-up: closing the plan (2026-12-11)
Andres, in chat: "close the plan: set status closed, update roadmap.json
for the three M2 features, push feat/release-run-20261207".
- Plan `status: closed` (2026-12-11; V1, V2, V3 PASS).
- `roadmap.json`: `compute-the-mean`, `register-test-release`,
  `test-incremental-reruns` set to `done`, plan
  `.cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md`. Check:
  `Rscript --no-init-file tools/pipsys/pipsys.R overview` prints "M2
  Walking skeleton | in-progress | 9/9". The milestone status itself was
  not changed (not asked).
- Local commit 833e8608e620e5c7d07b95484ad38ff051d9557f.
- **Push not done, waits for Andres.** The branch is not on GitHub yet;
  the push would publish 59 commits (119 files) not on `origin/main`.
  Scan: no tokens, keys, emails, private files (`.pip-storage-map.md`,
  `.pip-local-root`, `GLOSSARY.md`) or data files. But
  `gh repo view PIP-Technical-Team/pipsystem` → `PUBLIC`, and the commits
  hold real-data results that `origin/main` does not (0 files on main
  match): the Colombia 2023 TEST mean 18.9798266653 against published
  18.9814528689 (-0.008567%) and the 6 FAIL years' gap range (-0.03% to
  -0.20%). AGENTS.md, Minimal first rule 2 ("wrong numbers released or
  published outside the team") makes this a user gate; the approval was
  given without knowing the repository is public, so it was asked again.
- Andres, in chat: "Let's go with option A. Push as is." →
  `git push -u origin feat/release-run-20261207` → new branch on GitHub;
  `git ls-remote` gives b1813eb590ae688a19695460405b2f65ea612f55, equal to
  local HEAD. This note was pushed after it under the same approval.

## Follow-up: M2 done, pull request and merge (2026-12-11)
Andres, in chat: "We can open a PR and merge it into main, and we can also
set M2 as done and give me the propmt to initiate another sessions to
start M3."
- `roadmap.json`: milestone `m2-walking-skeleton` set to `done` (9 of 9
  features done). Local commit 883eafe.
- `origin/main` (4182c6f) had 6 commits the branch lacked.
  `git merge-tree` showed 2 conflicts: `experiments/m2/index.qmd` and
  `experiments/m2/phase-03/step-07-deflate-one-survey.qmd`. Resolved with
  the branch version (`git checkout --ours`): it is newer (379eec2,
  2026-12-02, against main's 4ce4152, 2026-12-01) and already holds main's
  Phase 3 link and its Mac verification results. Main's check
  `python3 -B tools/check_step07_docs.py` → "8 local links verified" and
  "10 local links verified", exit 0. Merge commit
  054a01ac310ef23f8193f1183d3ef82aa719fc91. The uncommitted
  `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md` was copied to
  the session scratchpad first; `cmp` after the merge: unchanged.
- Pushed; pull request
  https://github.com/PIP-Technical-Team/pipsystem/pull/8 opened against
  `main`. Merge method asked for: merge commit, not squash, so the SHAs
  this and other handoffs cite stay on `main`. The merge result (SHA) is
  recorded in the ClickUp comment on task 1gar0bknz24, not here, because
  this note goes into the pull request before the merge.
- GitHub check `check-docs` on #8 FAILED (run 48881375019): "missing local
  file for ../../../.cg-docs/orchestration/outputs/pipsystem/
  m2-deflation-evidence/20261130T223217Z-mac-one-survey/handoff.md". The
  branch's Step 07 page linked 9 handoffs that `.git/info/exclude` keeps
  out of Git; the local check passed only because the files exist on this
  Mac. Fix: the 9 links became plain text, "(local record, not in Git:
  `<path>`)"; no result text removed. The handoffs were not committed
  (excluded on purpose; public repository). Check on a `git archive` copy
  of the commit plus the fixed page: "8 local links verified", "1 local
  links verified", exit 0.

## Gaps
- `experiments/m2/index.qmd` still names `20260401_TEST` as the only M2
  working release; M2 ended on `20261207_TEST`. Left as is (history of
  Step 06 and 07), not checked further.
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
- In the F25 rerun the metadata and price steps of the 48 re-cleaned
  files ran again (attempted 147), although the plan before the run listed
  them as `none` and their saves were all skipped as unchanged. A step
  below a rebuilt clean step runs even when the cleaned file did not
  change. Cost only, no wrong output. Later.
- The F25 rerun saved 52 versions of each shared list while no survey file
  changed (the plan's Later item on how often lists are saved).
- pipdata labels the second run `failed` because the only steps it tried
  were the 3 GROUP files (F16); the stage still exits 0.
- Temp share folder `kilo_temp/m2-rerun-checks-20261211/`: keep until the
  plan is closed.
