# M3 evidence · December 21, 2026 (build of the 07–08 and stamp hash plans)

Run from the main pipsystem checkout, started 15:50 UTC December 21.
`PREV` is the [previous folder](../20261220T020700Z-coordinator/checks.md).
R 4.6.2 unless stated. No survey rows, raw logs, credentials or private
share addresses.

## Approvals in this session

Andres, December 21 (chat): accept all five recommendations of
`.cg-docs/plans/2026-12-19-m3-dlw-changes-and-revisions.md` rev 1; approve
`.cg-docs/plans/2026-12-19-stamp-hash-r-version.md` rev 1. Step 4 of the
stamp plan (shared write) keeps its own gate. The master repair is done and
was not rerun. Both plan files now say `status: active` with the approval.

Andres, December 21, later (chat): approve the fresh Opus review of stamp
steps 1–3 (helper plan shown first, as his Model preferences ask); the 25
files today's method cannot verify will be rebuilt (each real-data run
gated); keep the empty-checksum Revision risk for now. Recorded in both
plans.

## State against PREV

`git branch --show-current; git rev-parse HEAD; git status --porcelain | wc -l`
at 15:50 UTC. Installed = `RemoteSha` in the release library
(`~/Library/Application Support/pipsystem/R/arm64/4.6/main`).

| Repository | Branch | HEAD | Uncommitted | Installed |
|---|---|---|---|---|
| pipsystem | plan/m3-widen-to-all-surveys | 6fef19e573d715b69d6c8d0963af9e2b4fc7e447 | 26 | — |
| pipdata | feat/m3-save-by-purpose | 97507a8a469457147d1fc98964dab15b3f6fea6e | 2 | 97507a8a469457147d1fc98964dab15b3f6fea6e |
| stamp | ready_cran | a9413131b4ef0302ff3ab7b4803f98ed9249af35 | 2 | df67ba4b5a8ce37990a14acd008fbdbad62e1c97 |
| pipload | feat/m2-stamp-adapter | 83a187acb402477faa97f574aef5907bf6262f67 | 2 | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 |
| pipaux | fix/gdm-no-country-exception | f07dc81a7c422f2fb6ee7119ef86340e225dabee | 2 | same |
| wbpip | fix/synth-mean-rescale-dev | a9be74974f41510372dfda2d20f61b5210df0bf5 | 2 | same |
| pipfun | PROD | a5b8ca60d180921a373080f6a1da0299ebc2629f | 2 | same |
| pipster | PROD | 1a3555647f7389f0e7e19ac24abba959181970e0 | 2 | same |
| dlw (read-only) | — | b10f184ec68366fbb20f1a7c4454847dd33abe63 | 2 | 5315636f9a09d823af03f8a9a81f24d684071598 |

- All match PREV. DELIVERY_PLAN.md revision 1. `mount | grep -ci smbfs` → 4.
  The 2 uncommitted files per package are the untracked Syndesmos
  `AGENTS.md`/`CLAUDE.md`; left alone.
- cg status: phase ready; both plans waiting on the human (before the
  approval was recorded); 26 changed files in pipsystem.
- Syndesmos: `refresh --json` → 0 changes, 825 files, 2,406 definitions.

## Task branches

- stamp: `git switch -c feat/hash-r-version-free df67ba4` (the line PIP
  installs; `ready_cran` a941313 is one commit ahead and not installed).
- pipdata: `git switch -c feat/m3-dlw-revisions` at 97507a8.
- Syndesmos `refresh` after the switch → 9 modified, 3 added, 1 removed;
  827 files, 2,403 definitions.

## Facts found while scoping

- dlw `5315636` R/dlw_get_data.R `dlw_download`: writes the downloaded file
  to a temporary folder, reads it into a table and deletes the folder on
  exit. pipdata never sees the raw bytes, so the 07–08 plan's third content
  check (DLW checksum) cannot run in pipdata. Recorded in the plan's Gaps.
- Required columns per module already exist as `variable_availability`
  prefixes in pipdata `inst/extdata/validation_spec.yml`; the 08 check
  reuses them.
- Validation and the one-survey path take only `data_available == "Yes"`
  (pipdata R/pipdata_validate_gmd.R:571, R/pipdata_get_gmd.R:1545).
- The R 4.5 install's `Rscript` starts R 4.6.2 (its `R_HOME_DIR` points to
  `Current`). Real R 4.5.3 runs only through
  `env R_HOME=$B R_SHARE_DIR=$B/share R_INCLUDE_DIR=$B/include R_DOC_DIR=$B/doc $B/bin/exec/R`
  with `B=/Library/Frameworks/R.framework/Versions/4.5-arm64/Resources`; it
  has base packages only.
- pipdata recomputes `stamp::st_hash_obj()` and compares it with a stored
  hash at R/save_pip.R:134–168, R/dependency_execution.R:301,
  R/pd_deflation.R:526–559, R/pd_metadata_refresh.R:71 and :107. pipload
  `4ef0d90` only checks that `content_hash` is present
  (R/pip_inv_enrich.R:295–318).

## ClickUp, session start

1. `get_operators` for `cql.query`.
2. `cql.query` table list for comments.
3. `cql.query` with a numeric comment id → refused, `TYPE_MISMATCH` (ids are
   text). Not a limit.
4. `cql.query` statuses of 02, 07, 08 and comments newer than
   1700670000058443 → all three in progress; no new comments.

## 07–08 build (pipdata `feat/m3-dlw-revisions`, uncommitted until review)

Helpers: Codex `gpt-6.2-sol`, reasoning effort medium, four briefs (steps
1–2; 3–6 stopped on a test permission missing from my brief; 3–6 retry
did step 3; 4–6 did step 4). Coordinator did one test edit, steps 5–6.
Test command: `TMPDIR=<scratch>/tmp PDM2_RUN=<scratch>/pdm2 Rscript --no-init-file`
with `use_main_library()` and `devtools::test()` on the pipdata source.

| Step | Change | Check | Result |
|---|---|---|---|
| 1 | `change_type` new/corrected/unchanged in `.select_dlw_acquisition_candidates()` (R/pipdata_dlw_compare.R) | test-dlw-changes-revisions.R "selection labels new, corrected and unchanged files" | PASS |
| 2 | test only | "same-name downloads preserve both stored versions": two tables under one id, both read back from stamp | PASS |
| 3 | `.acquire_one_gmd()` (R/pipdata_get_gmd.R): not a table → Revision "not_tabular"; missing `variable_availability` prefix → Revision "missing_required_columns: …"; no save; merge, normalization, canonicalization accept `Revision` and `revision_reason` | filter `dlw_compare|get_gmd|validate_gmd|dlw-changes` → 94 blocks, 460 checks, 0 failed | PASS |
| 4 | selection never retries a Revision key; only "No" retries | three-run test through `pipdata_get_gmd()` (bad + valid sibling; rerun blocked, validation sees only the sibling; new checksum reopens as "corrected" and saves); same filter → 96 blocks, 482 checks, 0 failed | PASS |
| 5 | roxygen of `pipdata_get_gmd` and `dlw_gmd_new`; `devtools::document()` | only man/pipdata_get_gmd.Rd and man/dlw_gmd_new.Rd changed (4 unrelated Rd files it also wrote for internal functions were removed) | PASS |
| 6 | full suite | 251 s; 778 blocks, 3,709 checks, 0 failed, 11 errors (the known 5 evidence file, 5 E:, 1 lease), 5 skipped. PREV: 772 blocks, 3,672 checks, same 11 | PASS |

Existing tests changed (tests/testthat/test-pipdata_get_gmd.R): :285
expected inventory column list gains `revision_reason` (exact match kept);
:502, :539, :547 mocked download gains the ALL prefixes
`weight`, `welfare`, `age` (same assertions); :595 non-table download now
expects `Revision` and phase `content_check`, keeps failure, error type and
zero saves, adds the reason.

Decisions taken as coordinator (routine, reversible):
- Not built: DLW checksum check (dlw never returns the raw file).
- Accepted gap: a file that leaves the DLW catalog loses its Revision
  row; if it returns with the same key it is downloaded once more and the
  content check marks it again. Bad data are still never saved.
- The first save after the change writes a new version of the acquisition
  inventory (new column).

## Other R-version-dependent hashes found (not in the stamp plan)

- pipdata `97507a8` R/code_fingerprint.R:121–124 `pd_engine_digest()`:
  `digest(serialize(x, NULL, version = 3L), algo = "sha256", serialize = FALSE)`
  hashes the full stream, header with the R version included. It feeds
  code fingerprints, so an R upgrade may change them all.
- pipdata R/dependency_contract.R:258–259 `pd_hash_object()`:
  `digest(x, serialize = TRUE, serializeVersion = 3L)`; digest skips the
  header by default, but growable marks and compact values still change the
  bytes. It feeds input hashes (11 calls in R/dependency_inputs.R).
- stamp receipts: `metadata_checksum` = `siphash13(serialize(sidecar_hashes, NULL, version = 2L))`
  (R/execution_state.R:412), full stream with the header.
- Proposal: a follow-up step that moves these to the same rule as obj-v2,
  with the same "compare like with like" record. Not applied.

## Stamp hash plan, steps 1–2 (stamp `feat/hash-r-version-free`)

Helpers: Codex `gpt-6.2-sol`, reasoning effort medium, three briefs (step
1; step 2 code, stopped at the exact export list; step 2 docs, tests and
suite, stopped at two NULL tests). Coordinator: export-list line, the two
NULL test fixes, the full suite, the commit.

- Step 1: `st_hash_obj(x, method = c("obj-v2", "obj-v1"))`. obj-v2 rebuilds
  every vector at final size (drops R 4.5's growable bit), applies
  `enc2utf8` to text, serializes with format 2 (writes compact values in
  ordinary form) and hashes the bytes after the 14-byte header. obj-v1 is
  unchanged: the earlier value `6a82073294e0cecf` of the fixed test object
  is reproduced. Fixture `tests/testthat/fixtures/hash-v2-r453.rds` was
  written by real R 4.5.3 with `make-hash-v2-r453.R` beside it: growable
  word count 1 before the rebuild, 0 after; 3 invented tables; obj-v2 equal
  in R 4.5.3 and 4.6.2, obj-v1 different for all 3.
- Step 2: `hash_method` in sidecars, catalog (old rows read as "obj-v1",
  never rewritten) and receipts (a copied hash copies its method). All
  object-to-stored-hash comparisons go through `.st_recorded_hash_matches()`
  (save skip via `st_changed`, R/IO_core.R load check, R/version_store.R
  load check, receipt pins). New export `st_hash_matches(x, hash, method = NULL)`
  (no method: obj-v2 then obj-v1).
- Existing tests changed: test-audit-hashing.R (byte stream rule, 2
  checks); test-catalog-query.R and test-m2-metadata.R (exact field lists
  gain `hash_method`); test-m2-state.R:42–44 (exact export list gains
  `st_hash_matches`); test-null-objects.R:52–57 (new NULL save pinned to
  the obj-v2 value, computed independently, plus `hash_method`), :141–144
  (test stand-in passes `...`). No check removed or loosened.
- Checks: `devtools::test(filter = "null-objects|hash-r-version")` → 15
  blocks, 221 checks, 0 failed. Full suite (release library first, 68 s) →
  421 blocks, 4,386 checks, 2 failed and 1 error, all in "V8 actual A2
  build retains B1 with new receipt and never invokes C"
  (test-m2-rebuild.R), which fails the same way at df67ba4 (helper's
  baseline run in a temporary worktree, since removed: 4,308 passes, 2
  failures, 4 errors; the other 3 baseline errors did not occur in this run).
- Commit `731c31e23e7959be67bb42f4ce4fdb6b29271211` on
  `feat/hash-r-version-free` (20 files). Syndesmos `refresh` → 15
  modified, 3 added. Installed for pipdata tests only into the session
  scratch library (not the release library).

## 07–08 fresh review and commit

Reviewer: Claude Opus, effort high, fresh, read-only; 137,523 tokens,
261 s, 44 tool calls. Verdict: nothing that saves a bad file or changes
which surveys go ahead. Merge, selection, consumers of `data_available`
(validate_gmd.R:571, compare.R:785, :1022, get_gmd.R:1599,
pd_process_data.R:232, dependency_execution.R:235, pd_run_pipeline.R:530,
pd_completeness_report.R:139) and the content check order are sound;
scoped and one-survey runs keep out-of-scope Revision marks
(get_gmd.R:1283–1306).

| Finding | Action |
|---|---|
| A Revision file with an empty DLW checksum stays blocked forever if DLW fixes it under the same name (decisions 3 and 5 together) | For Andres (handoff) |
| A column named NA crashed the check (caught, recorded "No", retried) | Fixed: `na.rm = TRUE`; new test "a column without a name is checked, not retried as a download" |
| test-dlw-unified-logging.R:205 mock lacked required columns, so "survey saved, then inventory save fails" lost coverage | Fixed: mock returns the ALL columns; new check that the survey was saved once |
| `revision_reason` missing from `utils::globalVariables` | Fixed in R/aaa.R |
| One-survey path: a blocked Revision row returns "no_work" without a failure row | Cosmetic; left (reason is in the inventory) |
| Skipped upstream-acceptance test mock (helper-one-survey-upstream-acceptance.R:241–247) would now give Revision; it already failed before | Left; noted |

Checks after the fixes: filter `dlw_compare|get_gmd|validate_gmd|dlw-changes|dlw-unified-logging`
→ 108 blocks, 558 checks, 0 failed. Full suite (220 s) → 779 blocks,
3,713 checks, 0 failed, the same 11 errors, 5 skipped.

Commit `b9e4edbd73c05eeb3e7fd495939c309fc62ad26a` on
`feat/m3-dlw-revisions` (8 files). Then pipdata switched to
`feat/hash-method-v2` at 97507a8 for stamp step 3; Syndesmos `refresh`.

## Stamp hash plan, step 3 (pipdata `feat/hash-method-v2`)

Helper: Codex `gpt-6.2-sol`, reasoning effort medium; first brief stopped
with no edits at the exact stamp argument contract test (coordinator
updated test-dependency-api-contract.R:10–12 to name the new arguments);
the retry made the code and test changes. Coordinator: the test harness
clock, the one-hash-per-method change, the two-stamp check, the full suite,
the commit.

- Code: `pd_save_receipt` (R/save_pip.R) drops the up-front obj-v1 hash.
  A skipped save is matched against each candidate stored version under
  the method that version recorded; `pd_hash_matches_rows()` hashes the
  table once per method in use (the first draft hashed once per stored
  version; the master has about 350). A new save is verified with its own
  method. Pinned aux (R/dependency_execution.R:301) passes the row's
  method. Deflation (R/pd_deflation.R:526–559) and metadata
  (R/pd_metadata_refresh.R:71, :107) carry no method, so they call
  `st_hash_matches(x, hash)`, which accepts a match under obj-v2 or obj-v1
  (two 64-bit hashes instead of one; chance of a false match negligible).
- Not changed: R/valid_dlw_load.R:708–735 joins two stored hash strings of
  the same saved version (DLW inventory against master); it stays correct
  as long as stamp skips unchanged saves (step 2), which the checks below
  show. pipload 4ef0d90 only checks that a hash is present.
- Test harness finding. With the new stamp, "V10 crash restart matrix
  preserves authority and converges" (test-pd-run-pipeline.R:1385–1515)
  failed 6 checks; base pipdata 97507a8 failed the same way with the new
  stamp and passed with today's. Cause: the fake write clock in
  tests/testthat/helper-dependency-fixtures.R derived the time from the
  content hash, so with new hashes a later version of
  COL_2018_GEIH_CON_ALL got an earlier time than an older one; stamp orders
  versions by time, so the restart could not reuse the live file. Fix: the
  hour is now the number of versions the file already has (minutes and
  seconds still from the content), so each new version is later, as with a
  real clock. A first try (seed the clock with obj-v1) did not help and was
  reverted. V10 file: 25 blocks, 455 checks, 0 failed with the new stamp
  and changed pipdata, and with today's stamp and base pipdata plus the new
  helper.
- New tests: tests/testthat/test-hash-method-compat.R, 4 blocks: a save
  skipped against an obj-v1 record returns the old version and hash; for
  obj-v1 and for obj-v2 records, the deflation, metadata and pinned aux
  checks accept the right object and refuse a wrong one; one hash per
  method over 300 stored versions.
- Two-stamp check: [two-stamp-reuse.R](two-stamp-reuse.R) and
  [two-stamp-reuse.sh](two-stamp-reuse.sh), invented fixtures only. Phase A
  (release library: stamp df67ba4, pipdata 97507a8 plus the new helper)
  builds the stores and runs the pipeline once with force: 11 units, 21
  files, 41 stored versions. Phase B (new stamp, changed pipdata) on the
  same stores, and a control run of phase B with today's stamp on a copy:
  - reopen: versions, ids and hashes unchanged; new stamp reads all 41 as
    obj-v1: PASS;
  - normal run: all 11 units reused, no worker, no new version: PASS;
  - every one of the 21 stored files saved again unchanged through
    `pd_save_receipt`: all skipped, verified, same version, no new
    version: PASS;
  - forced run: same workers as phase A; it adds 22 versions, and the
    control with today's stamp adds the same 22 (same stores and files):
    this harness writes new content on every forced run, so the forced run
    is not a reuse test: PASS (same as control);
  - a changed table: one new version, recorded obj-v2; saved again:
    skipped, same version: PASS.
  Driver exit 0, finished 16:58 UTC; stores in the session scratch
  folder.
- Full pipdata suite, new stamp first on the library path (216 s): 776
  blocks, 3,716 checks, 0 failed, 11 errors (the same known ones: 5
  test-m2-engine-authority missing evidence, 5
  test-m2-one-survey-acquire-format E:, 1 test-dependency-manifest lease),
  5 skipped, 361 warnings (same as the earlier full runs; 354 from
  test-dlw_validation_engine.R). Baseline 97507a8: 772 blocks, 3,672
  checks.
- Commit `10e9ecccbe24ca4a0c4a9eb19e00a976124333fc` on
  `feat/hash-method-v2` (10 files, parent 97507a8). Syndesmos `refresh`
  after the commit. Not pushed.
- Branches: `feat/hash-method-v2` and `feat/m3-dlw-revisions` both start
  at 97507a8 and change no file in common (`git diff --name-only` of each
  against 97507a8, `comm -12` → empty). Merging both should not conflict;
  not tried.

## ClickUp milestone and sync

5–7. `create_comment` on 07 `1gar0bknz58` (comment 1700670000058869,
   `[host-op:1gar0bknz58:m3-build-20261221:v1]`), 08 `1gar0bknz59`
   (1700670000058870, `[host-op:1gar0bknz59:m3-build-20261221:v1]`) and 02
   `1gar0bknz5a` (1700670000058871,
   `[host-op:1gar0bknz5a:stamp-hash-1-3-20261221:v1]`). Statuses not changed:
   nothing is merged or installed, so none is Done.
8. `get_operators` for `cql.query`.
9. `cql.query` read-back: all three tasks "in progress"; comments newer than
   1700670000058443 are exactly the three above.

ClickUp sync: 2026-12-21T17:05Z; read 02, 07, 08; wrote 3 comments; 9 calls
this session (1 refused earlier for a type mismatch); nothing pending or
uncertain.

## Fresh review of stamp steps 1–3, and fixes

Approved by Andres (chat). Reviewer: Claude Opus, effort high, fresh,
read-only; 186,607 tokens, 512 s, 50 tool calls. Read stamp
df67ba4..731c31e, pipdata 97507a8..10e9ecc, pipload 83a187a, pipsystem
6fef19e. Scratch only (`scratchpad/rev1`).

Verdict: no path where a hash method change alone makes stamp or pipdata
reuse a file whose content differs, or reject, re-create or rerun a file
whose content is the same, once both packages are upgraded. No test
assertion loosened in either repository. Its own runs: obj-v2 equal in real
R 4.5.3 and R 4.6.2 for 10 of 10 objects built in growth-prone ways (obj-v1
differed for 10 of 10); 21 pairs of truly different content stayed
different; stamp 8 files, 124 tests, 0 failures; pipdata 4 files, 29
tests, 0 failures.

| Finding | Checked by coordinator | Action |
|---|---|---|
| F1. Step 4 cannot run as written: every comparison reads one `content_hash` and one `hash_method` (stamp R/hashing.R:308–313), so a hash "beside the old one" changes nothing; editing sidecars breaks receipt proofs (`metadata_checksum` over sidecar file hashes, R/execution_state.R:406–413, compared exactly at :519 and in `.st_execution_current` :428–433); overwriting `content_hash` breaks pipdata's version-plus-hash pins | Yes, by reading the cited lines | Blocks step 4; redesign is Andres's decision (handoff) |
| F2. A store written by both old and new stamp re-creates versions (old stamp compares obj-v1 with a stored obj-v2 string); pipdata accepted any stamp ≥ 0.0.11 and pins stamp 9589041 | DESCRIPTION read; behaviour follows from `st_changed` | stamp `f6426144b8d92e32ecd1ec075b2b746c91fdbe83` (version 0.1.1.9001); pipdata `b4f59db0952070a17e645b8df0b1f314a35ff7e2` (`stamp (>= 0.1.1.9001)`). Remotes pin at push time. Rule for release: upgrade every writer together before the first obj-v2 write on a shared store |
| F3. Missed site: pipsystem tools/release-run/process-dry-run.R:75–81 compared `st_hash_obj(x)` with stored strings, so with the new stamp every unchanged old file would be predicted new | Yes, read | pipsystem `87730e8eaa73bf4451e025fecde5c6642f95c8c1`: `dry_matching_versions()` hashes once per recorded method; works with both stamps |
| F4. Load checks (stamp R/IO_core.R:766–769, R/version_store.R:723–727) skip silently when a record names an unknown method | Yes; the load check is warn-only in verbose mode by design | Gap |
| F4. obj-v2 holds an extra copy of the data while hashing (R/hashing.R:274–277): higher peak memory on large surveys | Not measured | Gap |
| F5. Before this change and unchanged: a data.table nested in a list hashes differently from its `copy()`; `-0` vs `0`; pipdata `pd_hash_object` (R/dependency_contract.R:258–260) still serializes with format 3 | Matches the list in "Other R-version-dependent hashes" | Gap (false "changed" at worst) |

Checks of the fixes:
- pipdata loads with stamp 0.1.1.9001 and refuses 0.1.1.9000 ("The package
  "stamp" (>= 0.1.1.9001) is required").
- Dry-run matching on invented data: today's stamp → matches the one equal
  row; new stamp → matches obj-v1, obj-v2 and no-method rows, not the other
  (`scratchpad/s25/check-dry-match.R`): PASS both.
- With stamp f642614 (scratch library `scratchpad/s24/lib`): pipdata filter
  `pd-run-pipeline|hash-method-compat|save_pip|dependency-api-contract|pd-metadata-refresh|pd_process_data`
  → 71 blocks, 677 checks, 0 failed (2 known warnings); two-stamp driver →
  27 PASS, 0 FAIL, exit 0.
- Syndesmos `refresh` after the commits; a second refresh shows 0 changes.

## ClickUp, blocker on 02

10. `create_comment` on 02 `1gar0bknz5a` (comment 1700670000059014,
    `[host-op:1gar0bknz5a:stamp-hash-review-20261221:v1]`): review result,
    fixes, step 4 blocker, 25-file decision.
11. `cql.query` read-back: 02 "in progress"; the only new comment on 02,
    07, 08 after 1700670000058871 is 1700670000059014.

ClickUp sync: 2026-12-21T17:50Z; read 02, 07, 08; wrote 4 comments in this
session; 11 calls (1 refused earlier for a type mismatch); nothing pending
or uncertain.

## Step 4 decision and rebuild plan

Andres, in this session (third message): "Step 4: A. Regarding the 25
rebuild runs, let's do as you suggest." My earlier suggestion was to plan
the 25-file rebuild runs, so this approves the plan, not the runs. He also
asked for a restart prompt and fewer approval rounds.

- Stamp hash plan: step 4 dropped (option A); old records keep `obj-v1`,
  files move to `obj-v2` when next saved. Steps 1–3 are the whole change.
- New plan `.cg-docs/plans/2026-12-21-m3-rebuild-25-files.md` (draft):
  list the 25 read-only, re-download raw files (live DLW), forced
  clean-only re-clean of the surveys behind the 21 formatted files, with
  the release library as it is, one approval for all runs.
- `pipsys.R check-doc` on both plans → no problems.
- Correction to my previous chat reply: it said old records "still check
  correctly on today's R". That holds only for files written by R 4.6.
  Files written by an older R already fail the strict check today (the
  21 and the four were written by R 4.3.1, 4.5.1 and 4.5.2, see the
  [December 18 checks](../20261218T204026Z-coordinator/checks.md#historical-files));
  re-saving one gives one extra version, as with today's stamp. The
  recommendation does not change; recorded in the rebuild plan's Gaps.

## ClickUp, step 4 decision

12. `create_comment` on 02 `1gar0bknz5a` (comment 1700670000059868,
    `[host-op:1gar0bknz5a:step4-decision-20261221:v1]`): step 4 dropped,
    rebuild plan, next action.
13. `get_task_comments` on 02: 1700670000059868 is the newest; 17 comments.

ClickUp sync: 2026-12-21T20:45Z; read and wrote 02; 5 comments in this
session; 13 calls; nothing pending or uncertain.
