# M3 evidence · December 19, 2026 (evening ET)

Run from the main pipsystem checkout, started about 02:07 UTC December 20.
`PREV` is the [previous folder](../20261218T220808Z-coordinator/checks.md).
R 4.6.2. No survey rows, raw logs, credentials or private share addresses.

## Folder move

The parent folder moved from `~/Developer/pip` to `~/Developer/pip-backend-v2`;
stamp stays in `~/Developer/pub-Rpackages/stamp`.

- `tools/pipsys/packages.csv` `mac_path` and `tools/release-run/install-main.R`
  lines 22 and 103 updated (pipsystem `6fef19e573d715b69d6c8d0963af9e2b4fc7e447`).
  Each of the 11 `mac_path` folders holds a `.git` → all ok.
- Other files naming the old folder are historical records (plans,
  handoffs, experiments) or the frozen `tools/pkgmap`, `notes/pkgmap`. Left as is.
- Syndesmos 0.3.2: `register pip <15 new roots>` → `root_mismatch` ("Use a
  separate database for each workspace"). The old map holds no notes
  (no notes table), so its file was moved to
  `/Users/acastanedaa/temp/syndesmos-pip-map-backup-20261219/map-pip.sqlite`
  and `register` rerun → ok, 825 files, 2,406 definitions, 4,271 calls,
  missing []. The old map had the same 825 files and 2,406 definitions.
  `refresh --json` → ok, 0 changes. `workspaces --json` → one map `pip`,
  current, 15 roots under the new folders plus dlw and stamp.
- `pipsys.R status` needs a package name (`Unknown package 'NA'` without
  one). `status pipsystem` and `status pipdata` → new paths, branches as below.
  Four new plans were UNREADABLE (no front matter); front matter added
  (status active ×3, draft for the stamp plan) → 34 plans, 0 UNREADABLE.

## State against PREV

`git branch --show-current; git rev-parse HEAD; git status --porcelain` at 02:10 UTC.
Installed is `RemoteSha` in `main_library` (tools/release-run/main-library.R).

| Repository | Branch | HEAD | Uncommitted | Installed |
|---|---|---|---|---|
| pipsystem | plan/m3-widen-to-all-surveys | f1f49bbbc730b4b0aea75f00f6a6ab729f3617a8 at start, 6fef19e573d715b69d6c8d0963af9e2b4fc7e447 now | 27 at start (earlier hub work) | — |
| pipdata | feat/m3-save-by-purpose | 97507a8a469457147d1fc98964dab15b3f6fea6e | 2 | 0491280a7f1176d5376de6befca7a530199478aa |
| stamp | ready_cran | a9413131b4ef0302ff3ab7b4803f98ed9249af35 | 2 | df67ba4b5a8ce37990a14acd008fbdbad62e1c97 |
| pipload | feat/m2-stamp-adapter | 83a187acb402477faa97f574aef5907bf6262f67 | 2 | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 |
| pipaux | fix/gdm-no-country-exception | f07dc81a7c422f2fb6ee7119ef86340e225dabee | 2 | same |
| wbpip | fix/synth-mean-rescale-dev | a9be74974f41510372dfda2d20f61b5210df0bf5 | 2 | same |
| pipfun | PROD | a5b8ca60d180921a373080f6a1da0299ebc2629f | 2 | same |
| dlw | — | not read | — | 5315636f9a09d823af03f8a9a81f24d684071598 |

- All match PREV. DELIVERY_PLAN.md is revision 1 (line 3).
- The 2 uncommitted files in every package are untracked `AGENTS.md` and
  `CLAUDE.md` (720 bytes, identical, the generic Syndesmos block, dated
  December 17). They predate PREV. Left alone; never stage them.
- Mismatches: PREV's `repo` and resume prompt name the old folder; the
  read-only `logcheck` connection PREV reported is no longer mounted
  (`mount | grep -c logcheck` → 0).

## Jobs and storage

`ps -p 99525,99572,1746,6589,3815,8211,37161,38878,51917,53008,53933,54921,78676,16113`
at 02:10 UTC → all present in state U (78676 UN; 38878 `?E`) except 99572,
which ended on December 18 as PREV says. Ages 21 h to 33 h. Two SMB mounts
present. No new probe of either share was made; the master repair stays
NOT RUN.

## ClickUp

Tally at this point: 4 calls (final tally under ClickUp batch).

1. `task.get_many` of 13 tasks (root, M3, M4, 01–08 steps, 16, A1) → all
   found. 01–05, 16, A1, M3, M4 in progress; 06, 07, 08 to do.
   Dates, parent and assignees did not come back with the projection used.
2. `cql.query` comments on the step tasks since comment id
   1700670000055900 → four, all from December 18 (A1, 01, 02, 04: ids
   1700670000055928, …55929, …56178, …56136). None on 03, 05, 06, 07, 08.

Missing updates, to send in one batch: 03, 04, 05 (the three approved
drafts in [scoped-mode checks](../../scoped-mode/20261218T165640Z-coordinator/checks.md#clickup-updates-waiting-for-access),
merged with later evidence), 01, 02, 06, 07, 08.

## 04 acceptance map

Helper C: GitHub Copilot `mai-code-2`, default effort (medium), read-only,
first Copilot trial. Coordinator rerun:
`Rscript --vanilla tests/release-run/test-survey-status.R` → 0,
"All survey-status tests passed." Titles checked at the cited lines.

| Item (DELIVERY_PLAN.md row 04) | Test (tests/release-run/test-survey-status.R) | Verdict |
|---|---|---|
| File details apart from one result per survey | :136, :409 | covered |
| Six surveys, ten files | :409 | covered |
| Duplicate, missing, ambiguous | :442, :461, :537, :584 | covered |
| Totals reconcile | :409, :431 | covered |

**Contradiction with a Decided item.** SYSTEM_DESIGN.md:237 says the run
returns an R `data.table` with summary, outcomes, failure details and
blocked work. pipdata returns a classed list `pipdata_pipeline_result`
with `counts` as a list and `stage_results` (R/pipeline_run_result.R:99–138,
counts :25–50). `survey-status.R` returns only the results table and writes
the summary to a file (tools/release-run/survey-status.R:650–660).
Reported, not changed.

## 07–08 gap study

Helper B: Codex `gpt-6.2-sol`, default effort (low), read-only, pipdata
`97507a8a469457147d1fc98964dab15b3f6fea6e`, stamp
`a9413131b4ef0302ff3ab7b4803f98ed9249af35`. Coordinator spot-checked
pipdata R/pipdata_dlw_compare.R:1–8, 141–144, 236–275,
R/pipdata_get_gmd.R:1440–1466 and stamp R/aaa.R:208: each says what was reported.

- Selection: new normalized file name or changed checksum
  (R/pipdata_dlw_compare.R:236–275). Empty checksums allowed (:141–144), so
  a same-name correction without a checksum is not detected. Seven modules
  known, five downloaded (:1–8).
- Earlier versions: a new file name is a new file. A same-name correction
  replaces the live file; stamp keeps a snapshot (stamp R/IO_core.R:410,
  :508; R/version_store.R:88). Default `retain_versions = Inf`
  (R/aaa.R:208); configured pruning can delete (R/retention.R:348, :506).
  Deployed setting UNKNOWN.
- Failed downloads: `data_available = "No"`, other surveys continue,
  retried on the next run by default (R/pipdata_get_gmd.R:1403–1466;
  R/pipdata_dlw_compare.R:267). Failed validation persists `invalid` for
  that checksum (R/pipdata_validate_gmd.R:619). No durable "needs revision"
  record: gap against SYSTEM_DESIGN.md:235.
- Tests found: pipdata tests/testthat/test-pipdata_dlw_compare.R:192, :234, :541;
  test-pipdata_get_gmd.R:763, :1155; test-pipdata_validate_gmd.R:694;
  stamp tests/testthat/test-pruning.R:1. No test reads both versions after a
  same-name save, or blocks and reopens a flagged survey.
- Smallest changes and decisions: [07–08 plan](../../../../../plans/2026-12-19-m3-dlw-changes-and-revisions.md) rev 1, draft.

## Full pipdata suite

Helper A: Codex `gpt-6.1-terra`, default effort (low). pipdata
`97507a8a469457147d1fc98964dab15b3f6fea6e` from source, release library,
`TMPDIR` and `PDM2_RUN` in the discarded session scratch folder,
`PIP_ROOT_DIR` unset, no share access. 226 s.
Coordinator read of the saved results → 772 test blocks, 3,672 checks,
0 failed, 11 errors, 5 skipped blocks. pipdata status unchanged afterwards.

| Reason | Count | Where |
|---|---:|---|
| Needs `evidence/current-parents.rds` (M2 fixture absent on this Mac) | 5 | tests/testthat/test-m2-engine-authority.R:99, 132, 168, 209, 277 |
| Needs a Windows `E:` drive | 5 | tests/testthat/test-m2-one-survey-acquire-format.R:172, 337, 398, 547, 584 |
| Lease recovery says the owner is alive | 1 | tests/testthat/test-dependency-manifest.R:39 |

**Lease cause, found by the coordinator:** on Mac and Linux `pd_pid_alive()`
returns TRUE unless `tools::pskill()` errors or warns, and ignores its
FALSE result (R/dependency_manifest.R:136–138).
`Rscript --vanilla -e 'tools::pskill(.Machine$integer.max, signal = 0L)'`
→ FALSE, yet the test (which sets that pid, :37) is refused. Code bug;
fails safe (recovery refused, never wrongly granted). Not fixed: it guards
against two writers, so a fix is R = 2 with a fresh review.

All 45 earlier failures are now explained: 39 needed `PDM2_RUN` (34 now
pass; 5 need the missing evidence file), 5 need `E:`, 1 is the lease bug.

## ClickUp batch

3. `cql.query` with `parent_id` → refused, `COLUMN_NOT_FOUND` (a bad
   column name, not a limit). Rerun without it: all eight step tasks in the
   bound List 901102966270, statuses as in item 1, no comment newer than
   1700670000056178.
4. `get_operators` for `task.update_many`.
5. Eight comments, one per task, each with its own key
   `[host-op:pipsystem-m3-20261220-<57|5a|5d|5e|5f|5k|58|59>-v1]` → ids
   1700670000057434 (01), …57435 (02), …57436 (03), …57437 (04), …57438
   (05), …57439 (06), …57440 (07), …57441 (08). They merge the three
   approved December 18 drafts for 03–05 (keys `pipsystem-scope-20261218-*`,
   now superseded) with later evidence.
6. `task.update_many` 06, 07, 08 → in progress, matching the roadmap.
7. Read-back `cql.query` → 06, 07, 08 in progress; each task has exactly
   one new comment ending with its key. **Verified.**

ClickUp sync: 2026-12-20T02:20Z, verified. Read 13 tasks; wrote 8 comments
and 3 statuses. Pending: none. Uncertain: none. Tally (estimate, this
session): 17 calls (8 reads and read-backs, including 2 operator lookups,
9 writes), 1 refused (bad column). Task dates, parents and assignees were
not re-read; the December 18 calendar check stands.

## Master repair, December 20–21

Andres restarted the Mac (reported in chat). Approval: Andres answered "Run
it" in this session on December 21 to the question that named the eight
surveys, the shared stores, the master of release 20261207_TEST, the
before-and-after check and the restore version. The December 19 approval
was not used on its own.

- After restart (04:29 UTC, up 5 min): none of the 13 stuck processes
  remain; no network share mounted. Ports 445 on the PIP, PovcalNet and
  kilo_temp servers answer; Kerberos ticket valid.
- Mounted with `osascript -e 'mount volume "smb://<server>/<share>"'`:
  the PIP share (`/Volumes/pip`) and the kilo_temp share
  (`/Volumes/povcalnet`), full addresses in `.pip-storage-map.md`. `ls` of
  the pipeline folder returned in under 20 s.
- **Step 1, PASS.** `Rscript --vanilla ../20261218T220808Z-coordinator/missing-sources.R`
  (04:30 UTC, 15 s, exit 0): master 4,156 rows, hash `6b9a98022c537af6`;
  103 pilot rows; 8 lack `latest_version_id_dlw`/`content_hash_dlw`, all
  without size and date: BGD 1983, 1985, 1988 HHES GROUP; COL 1980, 1988,
  1989 ENH GROUP; COL 2024 GEIH ALL and GPWG. Classes: `size_bytes_data`
  numeric, `created_at_data` character, `latest_version_id_dlw`,
  `content_hash_dlw`, `Checksum_dlw`, `path_dlw` character,
  `pipeline_version_dlw` numeric (closes the "real master column types
  UNKNOWN" gap).
- **Step 2, PASS.** `Rscript --vanilla tools/release-run/install-main.R pipdata`
  (04:31 UTC, 9 s, exit 0). Receipt in the release library: pipdata 1.0.0,
  RemoteSha `97507a8a469457147d1fc98964dab15b3f6fea6e`, type xgit. Previous
  install was `0491280a7f1176d5376de6befca7a530199478aa`.
- `run-release.R check BGD COL`, exit 0: pipfun a5b8ca60d1, pipaux
  f07dc81a7c, pipload 4ef0d90a97, stamp df67ba4b5a, dlw 5315636f9a, pipster
  1a3555647f, pipdata 97507a8a46; release 20261207_TEST registered. It also
  printed "Git credentials are missing or invalid in non-interactive mode".
- Restore point: stamp keeps 350 versions of `pip_master_inventory.qs2`;
  newest before the run `dca85f79b5708bcd` (2026-12-17T19:35:47Z).
  `stamp.retain_versions` is unset in the release session.
- **Step 3, PASS.** `Rscript --no-init-file tools/release-run/run-release.R process BGD COL --clean-only --force --survey=<each of the 8 survey IDs> --times=m3-repair-20261221T0440Z/times.csv`
  (14:50:36–14:56:58 UTC, exit 0). Result: run `5996e142341755ef7bcbcf645d00f578`
  success; selected 8, attempted 8, succeeded 8, failed 0, errors 0,
  warnings 1 (`pipdata_surveys_not_validated`: 59 surveys processed before
  are not validated now; their files and rows unchanged). Every clean file
  was unchanged (`Skip save (reason: no_change_policy)`), so no new survey
  version; each survey wrote a new release list and master version; last
  release list `739be32cc7919d7e`, last master `61e700ee7876337c`.
  kilo_temp `m3-repair-20261221T0440Z/`: times.csv (1 row, finished),
  process-saves.csv (8 rows: 7 in pip_pc, COL 2024 ALL in pip_tm),
  process-conditions.csv (0 rows). R warnings: no primary key recorded for
  the master (2), and saving without a file lock on the share (1).
- **Step 4, first check FAIL (check too strict), then PASS.**
  `Rscript --vanilla compare-master.R dca85f79b5708bcd` ([script](compare-master.R))
  first said the 4,148 other entries were not identical. A read-only column
  diff found one changed column, `latest_release_version_id`, on all 4,156
  entries: `07eaf8baa778b1f6` → `739be32cc7919d7e`. By design each master
  save points every entry to the release list version it just wrote
  (pipdata 97507a8 R/dependency_manifest.R:525; exactly one value required
  at :430–433). The script now leaves that column out and prints it. Rerun,
  exit 0: rows 4,156 before and after; same columns; hash
  `6b9a98022c537af6` → `b16d194d21bb5457`; other entries 4,148 identical;
  other pilot entries identical; the 8 changed only in `size_bytes_data`,
  `created_at_data`, `pipeline_version_dlw`, `latest_version_id_dlw`,
  `content_hash_dlw`, `path_dlw`, `Checksum_dlw`; 0 still missing a source.
  `missing-sources.R` rerun: master 4,156, hash `b16d194d21bb5457`, 103
  pilot rows, 0 missing.
- Found on the way: `survey_id` + `module` is not unique in the master
  (both before and after). Not studied.

## ClickUp, master repair milestone

1. Comment on 02 (`1gar0bknz5a`), key `[host-op:pipsystem-m3-20261221-5a-v1]`
   → id 1700670000058443. No status change (02 stays in progress: floor
   review and older file checks remain).
2. Read-back `cql.query` on task and comments newer than 1700670000057441
   → 02 in progress; exactly one new comment, ending with its key.
   **Verified.**

ClickUp sync: 2026-12-21T15:05Z, verified. Wrote 1 comment on 02.
Pending: none. Uncertain: none. Tally (estimate, whole session): 19 calls
(9 reads and read-backs, including 2 operator lookups; 10 writes), 1
refused (bad column, December 20).
