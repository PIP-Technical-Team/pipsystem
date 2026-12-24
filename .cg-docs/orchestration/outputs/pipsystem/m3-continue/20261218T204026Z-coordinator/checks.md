# M3 evidence · December 18, 2026

Run from the main pipsystem checkout. Paths below are relative to this
folder for evidence scripts and to the named repository for source files.
`OUT` is this folder and `PREV` is the [previous folder](../../scoped-mode/20261218T165640Z-coordinator/checks.md).
All R commands use `Rscript --vanilla` unless noted. Checks use R 4.6.2.
No saved survey rows, raw logs, credentials or private share addresses.

## Checkouts

`git status -sb`, `git branch --show-current` and `git rev-parse HEAD`
returned 0. Installed versions are `packageDescription(p, fields="RemoteSha")`
after `use_main_library()`. Read installed code with `git show SHA:R/file.R`.
Differences from local tracking branches can change after a fetch.

| Repository | Existing branch | Checkout | Installed when used |
|---|---|---|---|
| pipsystem | plan/m3-widen-to-all-surveys | 4004da6ac37714fe3db80f2b2c98a6a1878a6420 | local |
| pipdata | feat/m3-save-by-purpose | 0491280a7f1176d5376de6befca7a530199478aa | same |
| stamp | ready_cran, ahead 1 | a9413131b4ef0302ff3ab7b4803f98ed9249af35 | df67ba4b5a8ce37990a14acd008fbdbad62e1c97 |
| pipload | feat/m2-stamp-adapter | 83a187acb402477faa97f574aef5907bf6262f67 | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 |
| pipfun | PROD, behind 4 | a5b8ca60d180921a373080f6a1da0299ebc2629f | same |
| pipaux | fix/gdm-no-country-exception | f07dc81a7c422f2fb6ee7119ef86340e225dabee | same |
| wbpip | fix/synth-mean-rescale-dev | a9be74974f41510372dfda2d20f61b5210df0bf5 | same |
| pipapi | DEV, behind 4 | 123f260b4802ff212c3df65097a42146417041d0 | hosted code UNKNOWN |
| dlw, read only | master | b10f184ec68366fbb20f1a7c4454847dd33abe63 | 5315636f9a09d823af03f8a9a81f24d684071598 |
| pipster, status only | PROD, ahead 1 behind 5 | 1a3555647f7389f0e7e19ac24abba959181970e0 | — |
| pipfaker, status only | main, behind 4 | 5070978187e569bf8815e6514657d9ac57145942 | — |
| metapip, status only | master, behind 6 | c4be592ac9008749dcb13627510ac24ccbeea2ed | — |

The hub already had local work on the report and tests, plans, strategy,
charter, notes, steps, roadmap and handoffs. Preserved it. In pipdata,
R/code_fingerprint.R, R/pd_deflation.R and tests/testthat/test-pd-welfare-floor.R
were already local. Only the two tests named below changed here. Package
guidance files were untracked. No change of checkout, install, commit,
publication, GitHub action, shared pipeline run or live DLW request.
The old pipeline was never run. Only saved aggregates and read-only counts
from previous outputs were used.

## Survey availability

`ROOT_READ` means the active pipeline folder in .pip-local-root resolved
against its verified server and share. `KILO_READ` means the documented
kilo_temp folder on its own verified server and share. Set both only
after checking the current connections in `mount -t smbfs`. No alternate
input or scratch location was used. Do not list blocked folders.

- [inventory.R](inventory.R), sourced by the checks, verified the current
  and recorded content of the test record `1bf08b2e775cc226`, its PFW
  `3ef941f81aba888c`, master `dca85f79b5708bcd` and saved listing
  `e948c58a9a8d6dd1`. The test release is 20261207_TEST. It yielded 2,542
  eligible in 172 countries, 389 with multiple calculator candidates and
  237 without any. No new release record was constructed.
- `Rscript --vanilla "$OUT/availability.R"` → 0 before moving the shared
  input reads to inventory.R. All 32 filenames marked unavailable exactly
  matched the 32 subscription refusals (code 674) in
  `release-run-20261207/download-2.log` lines 1899–1930. The 16 missing
  surveys in 15 countries account for 12 GPWG, three BIN and one GROUP,
  plus 12 ALL companions. Four filenames were outside those surveys.
  Current entitlements are UNKNOWN. The data access owner should verify them.
- [downloads.R](downloads.R) counted 221 possible matches covering 259 saved
  filenames, 187 single and 34 multiple. None matched the validation list
  `931c3dbc720dd0d9` (288 valid entries in just four countries). Matching
  country, year, acronym and module proves neither welfare type nor access.
  Two unavailable names still in the catalog were ALL and outside the 16.
  The later master check in this command failed as described below.

## Pilot sources

- `Rscript --vanilla "$OUT/downloads.R"` → 1, **FAIL**
  “!nrow(pilot_pins[!pins, on = pin_keys]) is not TRUE”. Of 103 formatted
  files, all have the expected store, version and content in the catalog.
  Eight lack the source version and content hash in the master (6 GROUP,
  1 ALL, 1 GPWG). Eight lack size and date. Another 84 sizes differ
  from the formatted catalog (63 calculator, 21 Table Maker).
- `Rscript --vanilla "$OUT/local-proof.R"` → 0. Independently verified
  the retained local generation 182 against its full checksum in
  [local-proof.R](local-proof.R#L13) and validated its structure.
  All 103 original version and content pairs match validated downloads
  and catalog entries. All 103 committed clean receipts match the master
  for store, version and content. The 95 nonmissing source pairs agree.
  This is local evidence only. No master entries were filled.
- `Rscript --vanilla "$OUT/reconcile.R"` → 0, reproduced the problem on
  invented inputs. Both new and existing outputs received the updated
  clean version. New rows had empty source fields. Existing rows kept
  earlier source fields and size. See pipdata R/pd_process_data.R:282–297,
  R/pipeline_stage_cores.R:208–225, R/dependency_manifest.R:490–501 and
  R/reconcile_pip_inventory.R:21–56. The worker discards the raw hash
  before attaching the clean receipt and does not use the source column
  names in R/build_pip_inventory.R:256–269,303–312. R/save_pip.R:132–169
  does not supply clean size and date. Next, carry the exact validated
  input and saved metadata through that route and test both cases.
  No repair of stored data or fallback from another source was attempted.

## Historical files

`Rscript --vanilla "$OUT/versions.R"` → 1, **FAIL**
“all(evidence$raw_match) is not TRUE”. The [writer comparison](writer-check.R)
was originally inline. The 20 earlier versions and one current example
from the older store failed both standard reads. Two current controls
from the new stores passed. The 21 all passed the internal QS2 checksum
and file length checks. Direct and package reads had identical columns.
No independent file hash was substituted.

Six files were written May 20 and 14 May 28 with R 4.3.1. The remaining
file was written August 7 with R 4.5.1. The older stored bytes gave both
the writer version and a storage flag of 2 for the table and column names.
Recreating those details in a copy in memory reproduced the original
byte stream. After stamp normalizes the table, the writer version and
the flag for names still affect its comparison. Neither alone reproduced
the 21 expected hashes. Both together reproduced all 21. Expected hashes
were used only for comparison. See installed stamp R/hashing.R:46–96,
193–226,269–278, older revision b6e5e2c5519a7c00dbb8f815a59aeac2daf9592e
and restoration 95890411e8bf9db842593c2b0ab68ec4f2a66b25.

Keep pipdata R/pd_deflation.R:543–562 unchanged. Test a small invented
cross-version file in stamp before proposing any compatibility change.
This result covers only the examples tested, not all 4,053 entries.
The first search for a marker was ambiguous (“sum(matches) == 1L is not
TRUE”). Matching the entire encoded list of column names resolved that
diagnostic issue. It did not change the standard failure.

## Prices, restrictions and restart

- `sed -n '118,156p' "$PREV/checks.md" | Rscript --vanilla -` → 0 after
  reading the code. 37 floor, 18 worker and 15 planning checks. The
  existing local floor and missing-price edits were exercised in memory.
  `Rscript --vanilla "$PREV/one-survey-plan.R"` → 0. Selecting one of
  three surveys kept three of nine actions. Selecting none kept zero.
- `Rscript --vanilla "$OUT/in-memory.R"` → 0, 19 selected examples,
  121 checks on the installed package using the checkout tests.
  The initial test title was too short (“length(selected) == 1L is not
  TRUE”). Used the full distinguishing prefix. The extended test in
  pipdata tests/testthat/test-pd-run-pipeline.R:469–486 uses a second
  valid country and checks refreshes and unchanged original input.
  The new test in test-pipdata_dlw_compare.R:234–265 separates a changed
  harmonization version from an unchanged file with the same checksum
  and checks selection after failure. Related validation and acquisition
  tests are named in [in-memory.R](in-memory.R). These are examples
  for 07–08. They do not prove retention of all older downloads or
  durable recording of every failed revision.
- `Rscript --vanilla "$OUT/restart.R"` → 0, seven outcomes from the
  installed stamp decision function using invented prior records and
  substituted reads. A repeatable failure requires a change and review.
  An external failure may run on the next explicit call. An unknown
  failure stays blocked. See stamp R/execution_state.R:173–192,223–232,
  275–303 and pipdata R/dependency_execution.R:44–53,145–176.
- The release test in pipdata tests/testthat/test-pd-run-pipeline.R:1520–1578
  covers a fresh call after a recoverable error. It does not classify
  a missing price. For Open 14 (SYSTEM_DESIGN.md:212,245,380), propose
  treating missing required prices as repeatable until corrected and
  reviewed, preserving warnings for optional inputs and waiting for the
  next explicit call after an outage. No decision applied.
- `tools::pskill(pid, signal=0L)` compared with `pipdata:::pd_pid_alive(pid)`
  in R → 0. For the current process both returned TRUE. For
  `.Machine$integer.max` the operating system check returned FALSE
  and pipdata TRUE. R/dependency_manifest.R:121–139 ignores the returned
  value on this Mac. Never infer a lock is safe to remove from this
  alone. No lock touched. See tests/testthat/test-dependency-manifest.R:31–42.
  Prior failure counts remain unverified. Some tests require PDM2_RUN or
  a Windows path (test-m2-engine-authority.R:24–28,345–365 and
  test-m2-one-survey-acquire-format.R:11–12).

## Worldwide report

- `Rscript --vanilla tests/release-run/test-survey-status.R` → 0 originally
  39 cases and 118 checks. The new wrong-year example first failed
  (exit 1, “Test failed with 2 failures and 1 success.”). After fixing
  tools/release-run/survey-status.R:170–225, 42 cases and 135 checks
  passed. With the dated reference the total is **43 cases, 139 checks**.
  Tests from line 555 cover explicit survey year, ambiguous matches,
  reversed duplicates and reference details. The existing stop on
  duplicate references remains. All prior assertions are intact.
- `Rscript --vanilla tools/release-run/get-published.R` → 0. The
  [public PIP CSV](https://api.worldbank.org/pip/v1/pip?country=all&year=all&version=20260922_2021_01_02_PROD&fill_gaps=false&format=csv)
  returned HTTP 200 on December 18, 2026. Verified
  `20260922_2021_01_02_PROD` against [PIP versions](https://api.worldbank.org/pip/v1/versions?format=csv).
  1,305,619 bytes, SHA-256
  `d1147750f873731ebc157595337758de6941c102d27a3c541b9209256c0e4339`.
  Earlier JSON requests returned 502. Public aggregate reads only.
- `Rscript --vanilla "$OUT/worldwide.R"` → 0. Of 2,588 public rows in 172
  countries, 46 were outside PFW eligibility. All 2,542 matched once on
  country, acronym, welfare type, reporting year and area. The archive
  also matched on survey year ID. Zero differences above 0.01% between
  the two references, including 46 household and 30 grouped pilot means.
  Both references produced 2,931 lines and 2,542 unique results. The
  rehearsal supplied no new estimates. **0 PASS, 0 FAIL, 2,542 NOT RUN
  (100%)**. Reasons were inventory only for 2,305 (1,748 GPWG, 110 HIST,
  395 BIN, 52 GROUP), possible download for 221, unavailable for 16.
  The public option records version and read date with the release
  record and PFW versions. End-to-end file writing and 06a remain NOT RUN.
  No grouped national mean inferred. See [area questions](../../../../../../notes/m3-survey-coverage.md#four-country-check).

## Additional source checks

- `sed 's/root <- read_pip_main(".")/root <- Sys.getenv("ROOT_READ")/' "$PREV/stored-versions.R" | Rscript --vanilla - --pilot` → 0. All 76 calculator
  and 27 Table Maker versions matched their catalog, direct and package
  content checks and column comparison. No independent file hash present.
- `Rscript --vanilla "$OUT/source-versions.R"` → 0 on the label check alone.
  In both 2017 and 2021 reference rounds, both the old and current version
  pairs were present in the download and validation lists. Of 46 household
  cases, 44 pairs agreed, one GPWG differed in both parts and one GPWG
  only in its harmonization version. The first extended check stopped at
  “identical(stamp::st_hash_obj(input), row$content_hash) is not TRUE”.
  Removed the archival survey ID before joining the master to disambiguate
  the two ID columns. The final extended check → 1, **FAIL** “failed == 0L
  is not TRUE”. Each changed pair selected one original file and one
  current file. All four matched the catalog, byte length and QS2 check,
  but none passed the normal content check. All four recorded checks could
  be reproduced only with both R 4.5.2 and the names flag of 2. These four
  are raw downloads, separate from the 21 formatted examples. Comparing
  their underlying survey values was **NOT RUN**.
- `Rscript --vanilla "$OUT/writer-example.R"` → 0. The installed R 4.5.3
  and 4.6.2 serialized the same made-up normalized table. The first text
  reconstruction allowed differing integer representations. Using the same
  serialized input instead kept the lengths equal. Only bytes 9 and 10
  differed, in the writer version. R read identical tables but the content
  hashes differed. This isolates one cause with no dependency on survey
  files. The 4.5 installation has no stamp library. No packages installed.

## Grouped areas

`Rscript --vanilla "$OUT/areas.R"` → 0. The 46 public rows outside the
eligible list form 23 pairs of rural and urban observations. Every pair
belongs to one of the 23 pilot surveys where PFW requests a national
result. Both archived rounds use area-specific CPI and PPP and share
the national result's saved input identifier. The historical weighted
mean within each area agreed with the corresponding historical result
within 0.01% for all 46 areas in each round. All 46 public means agree
with the 2021 archived means within that tolerance. There is no evidence
here of how to form a national result. Review [methods R042–044,
R052–056 and R062–066](../../../../../../notes/old-pipeline-methods.md)
before proposing a method. No rule applied.

## Jobs and permissions

`ps -p 99525,99572,1746,6589,3815,8211 -o pid,ppid,etime,state,time,comm`
→ 0. All five [pre-existing jobs](../../scoped-mode/20261218T165640Z-coordinator/checks.md#shared-temporary-folder)
still present at 16:11 ET, over four hours after starting. 99525 country
scope, 1746 unchanged failures, 6589 validation and 8211 folder check
in system waits. 99572 waiting for cleanup child 3815, also in a system
wait. No duplicate run, intervention or verdict. Verify results when
the original storage recovers. The jobs predate the last price edits.

`mount -t smbfs` verified both documented shares. The original connections
stalled. Separate read-only connections using `mount_smbfs -N -s -o
ro,nobrowse,soft,nopassprompt` to the same documented shares allowed
direct reads. Directory listings stalled even when individual files
could be read. The Mac retained probes after their shells were stopped
(exit 143). Check `ps -p 37161,38878,51917,53008,53933,54921 -o pid,ppid,state,etime,comm`.
37161 and 38878 were initial reads. 51917, 53008 and 54921 were evidence
reads. 53933 is a pending forced unmount of the first isolated read-only
evidence connection after a busy result. That connection is absent from
the mount list. The isolated pipeline input connection closed normally.
The remaining isolated read-only `~/.pip-read-20261218T204026Z/logcheck`
connection returned “Resource busy” on normal unmount. Leave the original
mounts and jobs alone. Once the OS releases the reads, unmount only that
temporary connection normally and remove empty generated mount folders.
No other scratch location used. No running agent or independent review.

Two Codex helpers traced earlier failure prerequisites and version
selection. The coordinator verified the relevant paths and examples
above. The required fresh Claude Opus review of local floor and price
handling stopped at its weekly limit before review. Reported reset
17:00 ET December 18. Verify availability first. No substitute approval.
Keep the source-record change and any change to content checks pending
because they could silently change which surveys are reused.

## ClickUp pending

The bound root [PIP coordinator](https://app.clickup.com/t/1gar0bknz10)
read returned the daily 1,000 call limit with 68,156 seconds remaining.
Recheck after about 10:37 ET December 19. No live task state confirmed,
no comments posted, no status or date changes. Check the matching tasks,
existing markers and current permission before publishing any update.
The [earlier drafts for 03–05](../../scoped-mode/20261218T165640Z-coordinator/checks.md#clickup-updates-waiting-for-access)
are evidence only. Consolidate once per milestone under the existing
tasks. Do not treat these candidates as authorization.

- 01 and 02 — 16 historical access refusals, 221 possible matches,
  103 verified formatted files, eight missing master source records.
  All 21 older examples and four separate raw downloads failed strict
  checks. Confirm access and investigate cross-version handling.
- 03–05 — 70 price and planning checks, seven restart decisions,
  43 reporting examples and two-country selection in memory.
  Collect the four outstanding disk tests before deciding.
- 06 — 2,542 unique reference matches, 46 additional area rows explained.
  New comparison pending. 07–08 — saved changes and failed downloads
  exercised in memory. Confirm history retention and revision tracking.

## Gaps

No permission for live DLW, a shared run, publication or GitHub changes.
Current subscriptions, missing source equivalence, release-route restart
outcomes, handling of national grouped estimates, three unlabelled areas,
and the numerical review remain open. No claim of a full package pass.
The fixed February 28 target remains at risk.

## Final checks

- `syndesmos workspaces --json`, focused context, callers, callees and
  impact to depth 3 before changes. Resolved the ambiguous main by its
  file-specific symbol. Checked source and tests directly. Hidden evidence
  scripts are outside the map. Final `syndesmos refresh --json` and
  `context status_means_lines --depth 2 --limit 10 --json` returned ok
  at `0387a05c2d0049e2ded6997f7c0a055180b91922261ebb8fbcc75ed136c07d19`,
  with no further changes. Top-level and indirect calls need source checks.
- `git diff --check` on the hub report, tests, steps and roadmap and
  `git -C ../pipdata diff --check` → 0. R parsed all 18 edited scripts
  and test files. `python3 -m json.tool roadmap.json` → 0. Only the
  activity status and local plan links for 06–08 were updated here.
  No milestone was closed. The delivery plan stays at revision 1.
