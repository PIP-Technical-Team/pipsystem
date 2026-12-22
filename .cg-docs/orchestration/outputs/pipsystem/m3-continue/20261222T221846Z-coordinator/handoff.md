---
schema: pip-handoff-v2
project: pipsystem
task: m3-continue
run: 20261222T221846Z-coordinator
status: completed
updated: 2026-12-22T22:33:58Z
owner: Claude coordinator (Opus 5.6, T3 Code)
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: b76e1fa6cc5157bf6facd81365756c7bbeceecee (this run is committed on top of it, not pushed)
plan: .cg-docs/plans/2026-12-22-stamp-records-any-address.md rev 1 (draft, waits for Andres)
next: Andres approves the plan with one "go" (or changes it). Then a new session starts at its step 1.
---

# Plan: stamp accepts its own records from any address
## Summary
The plan is written; no code changed. Root cause: a record names its store by the address (where it is), not by an identity (which store it is). Two more causes, new today, each refuse records even at the same address: capital letters, and the R version inside two check codes (Windows R 4.5.1, this Mac 4.6.2). PIP's stores hold no such records yet, so nothing has to be converted.
## Changes
- New: the plan, this folder, one row in experiments/m3/steps.md (left uncommitted, because that file holds edits of other sessions). No change to stamp or pipdata.
## Checks run
- Start state: pipsystem b76e1fa; stamp origin/fix/plan-reads-once b975f9a52c7a1bea179fd7384183f3dc4f16bce6; release library pipdata 0be39cf216b97c78e4883725d343744f8e749298, stamp df67ba4b5a8ce37990a14acd008fbdbad62e1c97 -> match.
- `address-causes.R` on a copy of stamp b975f9a, made-up files in temporary folders -> `address-causes.txt`. Moved store: refused; moved back: accepted. Lower case record at the same address: refused. Check code made by real R 4.5.3: different, equal without the 14-byte header. Records with R 4.5.1's header (imitated): refused, in either check code.
- Same script: a failure record copied from another store at the same address is accepted today; a success record is refused.
- `count-records.py`, `count-records-big.py` (read only, folder names only) -> 0 records in 14,638 saved files. Complete: `pip_data/surveys` (4,150), auxiliary (179), means, deflated, inventories, `pc_data`, `dlw_metadata`. Not complete: `dlw_data` (9,718 of 10,579, random order), `surveys_metadata` (369 seen), `tm_data` (27 seen).
- Who writes records: only `st_rebuild()` with requests and `st_record_outcome()`; in PIP, only pipdata's test-only recipes route (`pipdata/R/dependency_execution.R:145-149`, 0be39cf).
- Why the address is there: stamp plan of October 14 (`stamp/.cg-docs/plans/2026-10-14-m2-stamp-generic-gaps.md:164,176`) ties a record to one file by its "normalized logical path". The December 8 correction (eca062f, stamp pull request 20) left records out and said so, also in handoff `20261208T162355Z-stamp-identity-pipdata-catalog:218-222`. **This corrects the last two handoffs**, which said no earlier record existed.
- Paths not chosen: (1) place inside the store without an ID: smaller, but accepts a failure record copied from another store; (2) a list of equal addresses per computer: symptom only, leaves capitals and the R version; (3) Windows only with one address: stopgap, breaks when R is upgraded or the server renamed.
- **ClickUp sync: 2026-12-22T22:34Z, verified.** Comment 1700670000062821 on 1gar0bknz55, key `[host-op:pipsystem-m3-20261222-55-address-plan]`. 3 calls; status not changed; nothing pending.
## Gaps
- Nothing was run on Windows. A link stood in for the drive letter; R's help for `normalizePath` says R tries to keep a drive letter. Plan step 6 tests it.
- For the writer of the change: in-memory paths must stay usable for opening files; compare names without capitals only for identity. On the Mac, a lower-case path would also hide the protection from deletion (`R/retention.R:224-226`).
- Later: retention and `st_is_stale()` still use the full address. A real deletion with the list written through another address removed nothing. `st_is_stale()` says "not stale" when the parent's address is unknown; survey means are safe because of their own version check (`pipdata/R/pd_survey_means.R:153-164`).
- pipdata's `pd_engine_digest()` also includes the R version (`pipdata/R/code_fingerprint.R:121-124`): extra reruns, not refusals. To settle before a stage is switched.
- stamp 0.1.1 on CRAN already writes these records. Other users' old records stay readable under the plan; how many exist is UNKNOWN.
- Files with uncommitted edits of December 18-22 sessions (AGENTS.md, roadmap.json, experiments/m3/steps.md and others) are not swept into a commit.
