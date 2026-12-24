---
schema: pip-handoff-v2
project: pipsystem
task: m3-continue
run: 20261220T020700Z-coordinator
status: partial
updated: 2026-12-21T15:10:00Z
owner: Claude coordinator (Opus 5.5, T3 Code)
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 6fef19e573d715b69d6c8d0963af9e2b4fc7e447
plan: DELIVERY_PLAN.md rev 1; .cg-docs/plans/2026-12-18-m3-continue.md rev 1; new draft .cg-docs/plans/2026-12-19-m3-dlw-changes-and-revisions.md rev 1
next: Andres decides the 07–08 plan and the stamp hash plan; then the next coordinator builds 07–08 or starts the older file checks for 02.
---

# M3 · Folder move, 45 failures explained, master repaired
## Summary
pipsys and the Syndesmos map now use ~/Developer/pip-backend-v2. Live state matched the [last handoff](../20261218T220808Z-coordinator/handoff.md). The full pipdata suite has 0 failed checks; all 45 earlier failures have a reason. 04 is covered on made-up data. After Andres restarted the Mac, the approved [master repair](checks.md#master-repair-december-2021) ran: the 8 pilot entries now have their source, and the other 4,148 entries are unchanged. 07–08 need decisions ([draft plan](../../../../../plans/2026-12-19-m3-dlw-changes-and-revisions.md)). ClickUp synced. [Restart prompt](resume.md) (its step 2 is now done).
## Changes
pipsystem `6fef19e` (paths). Uncommitted: front matter in four Dec 18–19 plans, the new 07–08 plan, nine steps rows, this folder (with [compare-master.R](compare-master.R)); eight glossary terms (GLOSSARY.md is Git-excluded). Map rebuilt; old file at `/Users/acastanedaa/temp/syndesmos-pip-map-backup-20261219/`. Release library: pipdata `97507a8a469457147d1fc98964dab15b3f6fea6e` (was `0491280`). One shared run, approved by Andres in this session: forced clean-only rerun of 8 surveys into the master of 20261207_TEST; restore point `dca85f79b5708bcd`. No push or live DLW.
## Checks run
- [Folder move](checks.md#folder-move) → pipsys status and `workspaces --json` ok, 825 files as before.
- [State](checks.md#state-against-prev) → all SHAs and installs match; logcheck mount gone.
- [Full suite](checks.md#full-pipdata-suite) → 3,672 checks, 0 failed, 11 errors (5 evidence file, 5 E:, 1 lease bug).
- [04 map](checks.md#04-acceptance-map) → test file passes; items a–d covered. [07–08](checks.md#07-08-gap-study) → no revision record.
- [Master repair](checks.md#master-repair-december-2021) → 8 of 8 succeeded; 4,156 rows; others identical except the release list pointer (by design, pipdata R/dependency_manifest.R:525); 0 missing.
- [ClickUp](checks.md#clickup-master-repair-milestone) → comment on 02, read back. Sync 2026-12-21T15:05Z, 19 calls this session, 1 refused, nothing pending.
## Open-item evidence
SYSTEM_DESIGN.md:288 (retention, Open): stamp keeps all versions by default (stamp R/aaa.R:208); configured pruning deletes (R/retention.R:348, :506). New: in the release session `stamp.retain_versions` is unset, and the shared master keeps 350 versions back to 2026-04-08 ([checks](checks.md#master-repair-december-2021)). Proposal: decide keep-all as the rule. Not applied.
## Gaps
- Contradiction with Decided SYSTEM_DESIGN.md:237: pipdata returns a list, not one data.table (R/pipeline_run_result.R:99–138). Not changed.
- Lease bug: `pd_pid_alive` ignores `pskill` FALSE (pipdata R/dependency_manifest.R:136–138). Fails safe; fix is R = 2, not made.
- Master: `survey_id` + `module` is not unique (before and after the run); no primary key recorded; saves on the share run without a file lock. Not studied.
- `run-release.R check` printed "Git credentials are missing or invalid in non-interactive mode". The clean-only run did not need GitHub; later stages may.
- 26 hub files from Dec 18–19 sessions are uncommitted, not mine; not committed. Untracked Syndesmos AGENTS.md/CLAUDE.md in every package: never stage.
- DELIVERY_PLAN.md "Current checkpoint" (Dec 18) is out of date (it still lists the eight missing entries); not edited. Open 14, grouped national treatment, the floor review, the older file checks and 06a approval stay open.
- Copilot: one trial (mai-code-2), tokens unknown. Dispatch log in local `.dispatch/log.tsv`.
