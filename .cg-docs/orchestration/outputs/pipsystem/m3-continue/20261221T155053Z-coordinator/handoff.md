---
schema: pip-handoff-v2
project: pipsystem
task: m3-continue
run: 20261221T155053Z-coordinator
status: partial
updated: 2026-12-21T20:40:00Z
owner: Claude coordinator (Opus 5.5, T3 Code)
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 87730e8eaa73bf4451e025fecde5c6642f95c8c1
plan: DELIVERY_PLAN.md rev 1; .cg-docs/plans/2026-12-19-m3-dlw-changes-and-revisions.md rev 1 (active, approved); .cg-docs/plans/2026-12-19-stamp-hash-r-version.md rev 1 (active, approved; steps 1–3 done and reviewed; step 4 dropped by Andres, option A); .cg-docs/plans/2026-12-21-m3-rebuild-25-files.md rev 1 (draft; plan approved, runs need Andres's approval)
next: a fresh coordinator session runs the rebuild plan once Andres approves its runs (the restart prompt in resume.md carries the approval lines for him to keep or delete), then takes the next unblocked task in DELIVERY_PLAN.md.
---

# M3 · 07–08 built; stamp hash steps 1–3 built and reviewed; step 4 dropped; rebuild planned
## Summary
Andres approved both plans, then (same day) the fresh Opus review, the rebuild of the 25 files and keeping the empty-checksum Revision risk. 07–08 are built, reviewed and committed. Stamp steps 1–3 are built; a new hash (`obj-v2`) is the same on R 4.5 and R 4.6 and old records are still reused. The fresh review found no false reuse or false rejection; two of its points are fixed (stamp version required, dry-run tool). Step 4 could not run as written ([review](checks.md)); Andres dropped it (option A). The rebuild of the 25 files is planned ([plan](../../../../../plans/2026-12-21-m3-rebuild-25-files.md)), with one approval for all its runs. Nothing pushed, merged or installed in the release library; no shared write; no live DLW. ClickUp synced. [Restart prompt](resume.md).
## Changes
- pipdata `feat/m3-dlw-revisions` `b9e4edbd73c05eeb3e7fd495939c309fc62ad26a` (07–08, parent 97507a8).
- stamp `feat/hash-r-version-free` `731c31e23e7959be67bb42f4ce4fdb6b29271211` (steps 1–2, parent df67ba4), then `f6426144b8d92e32ecd1ec075b2b746c91fdbe83` (version 0.1.1.9001).
- pipdata `feat/hash-method-v2` `10e9ecccbe24ca4a0c4a9eb19e00a976124333fc` (step 3, parent 97507a8), then `b4f59db0952070a17e645b8df0b1f314a35ff7e2` (requires stamp 0.1.1.9001). Main pipdata checkout is on this branch.
- pipsystem `87730e8eaa73bf4451e025fecde5c6642f95c8c1`: tools/release-run/process-dry-run.R compares hashes by method. Uncommitted: both plans (active, approvals, decisions, review Gaps); five steps rows; this folder ([checks](checks.md), [two-stamp-reuse.R](two-stamp-reuse.R), [two-stamp-reuse.sh](two-stamp-reuse.sh)). GLOSSARY.md (Git-excluded) gained five terms. Dispatch log local.
## Checks run
- [State](checks.md) → all SHAs, installs and mounts match PREV.
- 07–08 → full suite 779 blocks, 3,713 checks, 0 failed, 11 known errors; fresh Opus review, 3 small fixes.
- stamp steps 1–2 → R 4.5.3 test file: obj-v2 equal across R versions, obj-v1 differs; full stamp suite 4,386 checks, only the baseline "V8 actual A2 build" test fails (same at df67ba4).
- Step 3 → two-stamp check: 11 of 11 units reused, 21 of 21 files re-saved and skipped, 0 new versions, a changed table gives 1 obj-v2 version; control matches. Full pipdata suite with new stamp: 776 blocks, 3,716 checks, 0 failed, 11 known errors.
- [Fresh review](checks.md) → no false reuse or false rejection; nothing loosened. After the fixes: pipdata refuses stamp 0.1.1.9000; dry-run matching passes with both stamps; focused pipdata 677 checks 0 failed and two-stamp 27 PASS with stamp f642614.
- ClickUp → comments on 07, 08, 02 and a blocker note on 02, read back; see the sync line in checks.md.
- [Step 4 decision and rebuild plan](checks.md#step-4-decision-and-rebuild-plan) → `pipsys.R check-doc` on both plans: no problems.
## Decisions for Andres
- Step 4: decided, dropped (option A). [Record](checks.md#step-4-decision-and-rebuild-plan).
- Approve the rebuild plan's runs as one scope (live DLW, shared writes, release library unchanged): the approval line is in [resume.md](resume.md).
- Push and merge of the three branches above (stamp is public on CRAN). At push: update pipdata's Remotes pin to the pushed stamp commit; upgrade every writer of a shared store together.
- Follow-up for other R-version-dependent hashes ([list](checks.md)): pipdata/R/code_fingerprint.R:121-124, pipdata/R/dependency_contract.R:258-259, stamp receipts stamp/R/execution_state.R:412 (pipdata at 97507a8, stamp at 731c31e).
## Open-item evidence
SYSTEM_DESIGN.md:225 and :370 (Open: missing/NA saved-hash policy). New: a record without `hash_method` is read as obj-v1 and never rewritten (stamp 731c31e stamp/R/hashing.R:302-311; pipdata 10e9ecc pipdata/R/save_pip.R:136-147). Proposal: state this rule when the Open item is decided. Not applied. SYSTEM_DESIGN.md:235 (Decided: a bad download is marked for revision and does not proceed): pipdata b9e4edb now does this in the acquisition inventory (`data_available = "Revision"`); no contradiction.
## Gaps
- Mixed writers: an older stamp writing to a store after an obj-v2 write re-creates versions of unchanged files. The Windows server's R and stamp versions are UNKNOWN. There is no safe rollback after the first obj-v2 write on a shared store.
- pipdata's Remotes pin still names stamp `95890411…`; it needs the pushed stamp commit.
- Load checks skip silently when a record names an unknown method (stamp/R/IO_core.R:766-769, stamp/R/version_store.R:723-727); load checks are warn-only by design.
- obj-v2 holds an extra copy of the data while hashing; peak memory on the largest surveys not measured.
- Unchanged by this work, false "changed" at worst: nested data.table vs its copy; `-0` vs `0`; pipdata `pd_hash_object` serializes with format 3.
- Deflation and metadata checks carry no method and accept either (review: wrong accept needs a 64-bit collision).
- The DLW checksum check (07–08 plan) cannot run in pipdata: dlw 5315636 deletes the raw file. Empty-checksum Revision risk kept for later (plan Gaps).
- In the pipdata test harness every forced run writes new content, so forced runs do not test reuse.
- Uncommitted pipsystem files: 26 from Dec 18–19 sessions plus this session's records. Untracked Syndesmos AGENTS.md/CLAUDE.md in every package: never stage.
- DELIVERY_PLAN.md "Current checkpoint" (Dec 18) is out of date; not edited.
- Older-store files beyond the 25 were not tested; most were probably written by an older R and fail the strict check today. The M3 expansion re-cleans them into the new stores (rebuild plan Gaps).
- My previous chat reply wrongly said old records "still check correctly on today's R"; true only for files written by R 4.6 (corrected in checks.md).
- Test libraries and stores only in the session scratch folder (stamp f642614 in `scratchpad/s24/lib`); lost at reboot, rebuildable from the commits.
