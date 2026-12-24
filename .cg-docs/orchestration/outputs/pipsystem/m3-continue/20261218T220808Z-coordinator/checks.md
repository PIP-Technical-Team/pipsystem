# M3 evidence · December 18, 2026 (evening)

Run from the main pipsystem checkout, started 22:08:08 UTC. `PREV` is the
[previous folder](../20261218T204026Z-coordinator/checks.md). R 4.6.2.
No survey rows, raw logs, credentials or private share addresses here.

## Checkouts

`git branch --show-current`, `git rev-parse HEAD`, `git status -s` → 0.
Installed is `packageDescription(p, fields = "RemoteSha")` after
`use_main_library()`.

| Repository | Branch | Checkout at start | At end | Installed |
|---|---|---|---|---|
| pipsystem | plan/m3-widen-to-all-surveys | 4004da6ac37714fe3db80f2b2c98a6a1878a6420 | same, uncommitted docs | local |
| pipdata | feat/m3-save-by-purpose | 0491280a7f1176d5376de6befca7a530199478aa | 97507a8a469457147d1fc98964dab15b3f6fea6e (f196cb6 floor, 97507a8 source fields) | 0491280a7f1176d5376de6befca7a530199478aa |
| stamp | ready_cran | a9413131b4ef0302ff3ab7b4803f98ed9249af35 | same | df67ba4b5a8ce37990a14acd008fbdbad62e1c97 |
| pipload | feat/m2-stamp-adapter | 83a187acb402477faa97f574aef5907bf6262f67 | same | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 |
| pipaux | fix/gdm-no-country-exception | f07dc81a7c422f2fb6ee7119ef86340e225dabee | same | same |
| wbpip | fix/synth-mean-rescale-dev | a9be74974f41510372dfda2d20f61b5210df0bf5 | same | same |
| pipfun | — | not read | — | a5b8ca60d180921a373080f6a1da0299ebc2629f |

DELIVERY_PLAN.md is revision 1 (line 3). Branches match the previous
handoff. Pre-existing local hub edits preserved. No install, push, merge,
pull request, shared run, live DLW, ClickUp call or old pipeline run.

## Jobs and storage

- `ps -p 99525,99572,1746,6589,3815,8211 -o pid,ppid,etime,state,time,command`
  → 0 at 22:08 UTC: all five jobs and child 3815 in state U (uninterruptible
  wait), over five hours. At 22:19 UTC 99572 had ended; no output was
  collected and no result is inferred from it. Others still present.
- Probes 37161, 38878, 51917, 53008, 53933, 54921 still present. The
  read-only `~/.pip-read-20261218T204026Z/logcheck` connection is still
  mounted. Left alone.
- `smbutil statshares -m` on both mounts → 0, SMB 3.1.1, zero reconnects.
  `nc -z -G 5 <server> 445` → reachable for both documented servers.
- `stat -f` of the kilo_temp folder → 0 at once. `ls` of the same folder
  → still waiting after 20 s; it became stuck process 78676 (state UN).
  **Folder listings on the temporary share still stall.** No further
  probes, no retries, no other share location used.

## Stalled tests rerun locally

The four stalled selections only use invented fixtures under R's
temporary folder (`withr::local_tempdir()`, pipdata
tests/testthat/helper-dependency-fixtures.R:133–136; the M2 fixture on a
Mac accepts any existing folder, test-m2-engine-authority.R:345–359). The
share was only their temporary folder. They were rerun with `TMPDIR` and
`PDM2_RUN` in the session scratch folder, which is discarded. No PIP data.

`TMPDIR=<scratch> Rscript --vanilla disk-tests.R` ([script](disk-tests.R))
on pipdata 0491280 plus the local price edits (before commit f196cb6):

| Test file and title | Checks | Failed |
|---|---:|---:|
| test-pd-run-pipeline.R · a country choice processes that country and leaves the others as they are | 15 | 0 |
| test-pd-run-pipeline.R · a survey outside the scope that cannot match its inputs does not stop the run | 8 | 0 |
| test-dependency-execution.R · a survey not validated now is listed and does not block planning | 11 | 0 |
| test-m2-engine-authority.R · M2 deterministic failure feedback preserves governing ID across blocks | 12 | 0 |

The first attempt without the project library failed (“The packages
"joyn", "pipaux", … are required”). The M2 test first failed with
“nzchar(run) is not TRUE”; it passed with `PDM2_RUN=<scratch>`, run in a
separate call with the same arguments.

## Floor and price review

Fresh Claude Opus (high effort), read-only, against
notes/m3-welfare-floor.md “Decision for survey estimates”. Verdict: no
problem on the release route. Verified points: floor constants by round and
local floor = minimum × PPP × CPI at pipdata R/pd_deflation.R:1136–1171;
`welfare_lcu` never overwritten; grouped observations pass the same
`deflate_wlf`; CPI and PPP checked for missing, nonfinite or ≤ 0; error
classes recoverable (R/pd_deflate_pipeline.R:612–616); fingerprint adds
`get_welfare_ppp` (R/code_fingerprint.R:31). Reviewer tests:
`test_local(filter = "pd-welfare-floor|pd-deflation|code-fingerprint")`
69 tests, 0 failed; `filter = "pd-run-pipeline|pipdata_dlw_compare"` 531
expectations, 0 failed.

**Latent finding, verified by the coordinator:** `pd_deflate_microdata`
(R/pd_deflation.R:175–195), used only by the opt-in M2 `recipes` route of
`pd_run_pipeline`, converts without the floor. Example: welfare 0.20, CPI 2,
PPP 1 → 0.10 instead of 0.28. `grep -rn 'recipes *=' tools` in pipsystem
found no caller. Not fixed.

Coordinator read the staged diff, scanned it for addresses and secrets,
and committed pipdata `f196cb6` on the task branch. Not pushed, not installed.

## Master source fields

Codex Sol (high effort) changed pipdata R/pd_process_data.R:241–249 and
291–305, R/reconcile_pip_inventory.R:33–63, R/save_pip.R:132–178 and added
tests at tests/testthat/test-pd_process_data.R:726–818 for a new row and an
existing row. Helper report: 14 failures before the fix; after it, seven
files 798 checks passed; one error in test-dependency-manifest.R:39 (“The
same-host lease owner process is still alive.”), the lease check already
recorded in [PREV](../20261218T204026Z-coordinator/checks.md#prices-restrictions-and-restart).
Helper says no code fingerprint changes.

Coordinator rerun: `test_local(filter = "reconcile-pip-inventory|pd_process_data|save_pip|build_pip_inventory")`
→ 94 + 63 + 74 + 9 = 240 checks, 0 failed, 0 errors. Diff limited to the
four allowed files.

Fresh Claude Opus review (high effort, read-only). Verdict: no error in
the brief's scope; reuse and rerun decisions read only the input hash and
`version_id_data`/`content_hash_data` (pipdata R/dependency_inputs.R:521–529,
R/dependency_execution.R:657–681). The only reader comparing
`content_hash_dlw` with a new inventory, `valid_dlw_load()`
(R/valid_dlw_load.R:711–735), has no callers. Reviewer full suite: 3,662
checks, 0 failures, 11 errors that also occur on a clean copy of HEAD
(lease check; five M2 tests needing `evidence/current-parents.rds`; five
needing an `E:/` folder). Findings and handling:

1. An older master with `fs_bytes` sizes would stop the merge; one with
   date-time `created_at_data` would silently blank every row's date.
   **Fixed by the coordinator:** `pd_match_column_type()` at the end of
   R/reconcile_pip_inventory.R gives each value its column's type and
   fails the step (`column_type_mismatch`) instead of losing a value.
   It refuses factor, Date or IDate dates, integer sizes above 2^31 and
   text in integer columns: loud, never silent. Real master column types
   are UNKNOWN (share listings stall).
2. `path_data` is not updated on a rerun. A first fix stored each
   machine's own address, so the coordinator reverted it. Left as a gap;
   no reader of `path_data` found.
3. Metadata and deflated size, date and path stay blank after a re-clean
   (existing gap, unchanged).
4. `pd_save_receipt` stopped with an unnamed error when `success` was NA.
   Fixed with `isTRUE(success)` at R/save_pip.R:169 and :177.

Re-review of the follow-up edits confirmed 1 and 4 and the safe early
return. Final coordinator run: `test_local(filter = "reconcile-pip-inventory|pd_process_data|save_pip|build_pip_inventory|pd-run-pipeline|dependency-execution|dependency-manifest")`
→ 810 checks, 0 failed, 1 error, the known lease test
“offline recovery requires demonstrated same-host owner death”.
`git diff --check` → 0. Committed pipdata
`97507a8a469457147d1fc98964dab15b3f6fea6e` on the task branch, not pushed,
not installed. `syndesmos refresh --json` → ok. **The eight master entries
on the share are still missing**: filling them needs a clean rerun of
those surveys into the shared master, which is a gated shared run.

## Stamp hash depends on the R version

stamp `st_hash_obj` (installed df67ba4, R/hashing.R:269–278, unchanged at
a941313) hashes `serialize(x, version = 3)`. The serialization header holds
the R version doing the hashing: `serialize(data.frame(a = 1:3), NULL,
version = 3)[7:10]` in R 4.6.2 → `00 04 06 02`. The stamp help says the
hash is stable only for “the same R version”. This explains the writer
version part of the 21 historical and four raw-download failures in PREV.
The names storage flag is a second cause. No change made; options for
Andres in the handoff.

## Dispatch

Logged in the local `.dispatch/log.tsv` (excluded from Git): Opus floor
review 111,653 tokens, 421 s, 29 tool calls, pass; Codex Sol (high) fix,
tokens unknown, pass on its brief; Opus review of the fix 132,459 tokens,
487 s, then a re-review 141,887 tokens cumulative, verdict fix (coordinator).

## Master repair, December 19

Approval (Andres, December 19): install pipdata 97507a8 and rerun the
eight pilot surveys clean-only into the shared master once storage works.

- Reuse check: a clean unit counts as current when its receipt matches the
  master pointer (pipdata R/dependency_execution.R:657–681), and only an
  executed checkpoint reconciles the master (R/dependency_manifest.R:419–443).
  A plain rerun would skip the eight. Hub `f1f49bb` adds `--force` to
  tools/release-run/run-release.R, passing the `--survey=` files to
  `force_surveys`; unknown selectors abort (pipdata R/pd_run_pipeline.R:80–97).
  install-main.R now installs `local:<pipdata>@97507a8a469457147d1fc98964dab15b3f6fea6e`
  (the existing local-commit route). Both parse; not yet executed.
- Storage at 04:58 UTC: `ls` of kilo_temp returned; `Rscript --vanilla
  missing-sources.R` ([script](missing-sources.R)) then stuck in state U
  reading the master on the pipeline share (pid 16113). Probe 37161 on the
  same share is still stuck. The five December 18 processes other than 99572
  are still in state U. **Run not started.**
- Runbook once the share answers: (1) `Rscript --vanilla <this folder>/missing-sources.R`
  → expect 8 pilot rows and record their survey IDs and column classes;
  (2) `Rscript --vanilla tools/release-run/install-main.R pipdata` → receipt
  shows 97507a8; (3) `Rscript --no-init-file tools/release-run/run-release.R process <countries> --clean-only --force --survey=<id> ... --times=m3-repair-<UTC>/times.csv`;
  (4) rerun missing-sources.R → 0 rows; compare master row count and the
  other pilot rows before and after. Stop on any failure.

## Stamp hash research, December 19

Codex Sol (read-only) found: hash stored without a method tag in sidecars,
`catalog.qs2` and receipts (stamp R/IO_core.R:478–546, R/version_store.R:1119–1127,
R/execution_state.R:406–412); the old-file "names flag 2" is R's growable
bit, written by R 4.5 and cleared by R 4.6 (R serialize.c 4.5:678, 4.6:681);
compact versus ordinary values also change the bytes. Stripping the header
alone is not enough. Plan: `.cg-docs/plans/2026-12-19-stamp-hash-r-version.md`.
