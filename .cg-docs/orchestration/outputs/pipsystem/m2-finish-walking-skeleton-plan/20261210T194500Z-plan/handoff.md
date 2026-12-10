---
schema: pip-handoff-v2
project: pipsystem
task: m2-finish-walking-skeleton-plan
run: 20261210T194500Z-plan
status: completed
updated: 2026-12-10T22:03:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 1037b7ac4f46fdd5fab4f29b82d7a438f82c8881 (the Plan's commit; one later commit adds the last section of this handoff)
plan: .cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md (first saved version, reviewed, findings fixed)
next: Andres answers D1, D2 and D3; then a coding session starts step 1 of the Plan (the mean) in pipdata.
---

# Plan for the last three M2 features

## Summary

One Plan is saved for the three open M2 features (`roadmap.json:54-56`), in
the old plan's order: mean, release record, rerun checks. It was reviewed by
an independent read-only critic and all six findings are fixed. No package
code was written and nothing was run on real data.

What the Plan says, per feature:

| Feature | Owner | Smallest change | Check on Colombia | Needs Andres |
|---|---|---|---|---|
| compute-the-mean | pipster (calculation, exists); pipdata (supply, save) | One pipdata function, `pd_survey_means()`, saves one small table per price-adjusted file through stamp, in a new store. pipster pinned by SHA. New script stage `means`. | The comparison with published PIP reads the saved means: same 20 PASS and 6 FAIL as the eighth run. | Approval of the first `means COL` run; D2; D3 |
| register-test-release | pipdata | Two functions: `pd_release_record()` writes one table that pins every file the release uses; `pd_release_read()` reads a file through it. New script stage `record`. | The comparison reads every mean through the record: same result; a Brazil survey is refused. | D1; approval of the first `record COL` run |
| test-incremental-reruns | pipsystem (evidence); pipdata (tests) | No package code. Three checks: nothing changed (real data), one CPI value changed (existing fixture tests), old state readable (fixture). | After the pending F25 rerun, a second run does no work and saves no survey or mean file. | Approval of the no-change real run |

Decisions for Andres (the Plan's table, with pros and cons):

| ID | Option | Pros | Cons |
|---|---|---|---|
| D1 | **A (recommended).** The release record is a new small table; the release inventory stays as it is. | No change to checkpoint code; easy to undo. | Two tables about one release until Question 5 is settled. |
| D1 | B. Cut the release inventory to this release's files. | One table. | Touches every checkpoint and its tests. |
| D1 | C. Wait for Question 5. | No provisional choice. | M2 stays open. |
| D2 | **A (recommended).** A changed mean function is not detected in M2; old check T4 moves to Later. | Works with stamp as installed; no re-save. | A code-only change does not recompute saved means. |
| D2 | B. Use stamp's request mode. | Code changes are detected. | Re-save 49 price-adjusted files with checksums; means in the same store; more code. |
| D3 | **A (recommended).** The run script calls the new functions for now. | No change to `pd_run_pipeline()` and its tests. | Goes against "one public entry point" (`SYSTEM_DESIGN.md:341`, Decided) until moved. |
| D3 | B. Call them from `pd_run_pipeline()` now. | Follows the design. | Its tests count every read; more work first. |

## Review (`/cg-plan-review`)

The critic was an Opus sub-agent, read only, with the instructions of
`.kilo/agents/cg-plan-critic.md`. Its handoff was waived; its result is
recorded here. I checked its main claims in the code before using them.

| Finding | What | Verified at | Fix in the Plan |
|---|---|---|---|
| P1.1 | `st_is_stale(request = )` cannot decide here: a skip needs a receipt that only `st_rebuild` writes; the parent must be in the same store; the parent needs a saved checksum. | stamp `R/execution_state.R:45,198-216,305-311,844-856`; `R/aaa.R:212` | Step 1 uses stamp's plain mode (`st_save(parents = )`, `st_latest()`, `st_is_stale()`); the cost (code changes not seen) is decision D2. |
| P2.1 | The fallback "means in the price-adjusted store" would confuse the price step's records. | pipdata `R/dependency_execution.R:601-611` | Fallback deleted; means stay in `pip_means`. |
| P3.1 | `pd_change_report()` cannot take a CPI table changed in memory. | pipdata `R/pd_change_report.R:22-25` | The real-data part of the CPI check is dropped; the fixture tests are run and recorded. |
| P3.2 | pipster would be installed after pipdata. | `tools/release-run/install-main.R:38-40,96-106` | Step 1 says: pinned by SHA, installed before pipdata. |
| P3.3 | In plain mode a parent that cannot be found counts as current (Windows paths). | stamp `R/version_store.R:1624-1632` | One line under Later. |
| P3.4 | New code against a Decided item was not routed to Andres. | `SYSTEM_DESIGN.md:341` | Decision D3. |
| Citation | Question 5 is at lines 145-153, not 141-150. | `notes/survey-data-flow.md:145` | Corrected. |
| Other | The mean table had `statistic` and `value` columns, close to the rejected long table (`SYSTEM_DESIGN.md:182`). | critic's note | Table is now `pip_id`, `ppp_column`, `mean`. |

Found by my own check after the review: pipster `1a35556…` is on GitHub only
on branch `feat/m2-offline-test-release`; `origin/PROD`
(`9d0f8187e1b70b802ce8ab02d2263857917a89ad`) has no `R/pipmd_mean.R`
(`git cat-file -e origin/PROD:R/pipmd_mean.R` fails). The Plan says so and
pins the SHA.

## Repositories read (read only)

| Repo | Path | Branch | Full SHA | Uncommitted |
|---|---|---|---|---|
| pipsystem | `/Users/acastanedaa/Developer/pip/pipsystem` | `feat/release-run-20261207` | `d5ca953995adfe5acca8f6701ac9f8d3dc0441d0` | `.cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not mine, not touched) |
| pipdata (run checkout) | `~/temp/pip-release-20261207/pipdata` | `feat/process-what-we-have` | `2949f67b4f2d01c3a7b16e000718d5ceb8c11ea7` | none |
| pipdata (registered) | `~/Developer/pip/pipdata` | `fix/m2-cpi-admission-checkpoint` | `be161e51230ad4e5baee453da46c2a17273a3cba` | none; not used |
| pipster | `~/Developer/pip/pipster` | `PROD` (local) | `1a3555647f7389f0e7e19ac24abba959181970e0` | none |
| stamp (run checkout) | `~/temp/pip-release-20261207/stamp` | `run/release-20261207-test` | `df67ba4b5a8ce37990a14acd008fbdbad62e1c97` | none |
| pipload | `~/Developer/pip/pipload` | `feat/m2-stamp-adapter` | `83a187acb402477faa97f574aef5907bf6262f67` | none |

## Changes

- New: `.cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md`.
- `.cg-docs/plans/2026-12-08-m2-process-what-we-have.md`: line 4 only,
  `status: closed` with a pointer to the new Plan.
- New: this handoff.
- `GLOSSARY.md` (local, not in Git): five terms added.
- Not changed: `roadmap.json`, `SYSTEM_DESIGN.md`, `compound-gpid.md`, the
  old umbrella plan, any package repository.

## Checks run

- `git rev-parse --abbrev-ref HEAD`, `git rev-parse HEAD`, `git status
  --porcelain` at the start: branch and head as requested; one uncommitted
  file that is not mine.
- `cg-render-artifact --automatic` on the new Plan: "validated" (HTML is
  off for this project).
- `gh pr view 47 --repo PIP-Technical-Team/pipdata`: state OPEN, head
  `2949f67b4f2d01c3a7b16e000718d5ceb8c11ea7`.
- Length: 1,165 words after the frontmatter (`wc -w`, table bars removed).
  Printed with Quarto and Typst at 10 pt with 1.5 cm margins: 3 pages
  (counted with macOS PDFKit).
- No R, no tests, no real-data run.

## Evidence for Open items (proposals, not applied)

- Fingerprint coverage and code-only scheduling are Open
  (`SYSTEM_DESIGN.md:219,221`). Evidence: with stamp `df67ba4…`, a direct
  `st_save(request = )` never produces the success receipt that a later
  skip needs (`R/execution_state.R:305-311,854-856`), and request parents
  must sit in the same store with a saved checksum (`:45,206`). Proposal:
  record in the design that request mode works only through `st_rebuild`,
  and decide whether price-adjusted files get checksums.
- Result contracts are Open (`SYSTEM_DESIGN.md:182`). Proposal, provisional:
  one table per survey file with `pip_id`, `ppp_column`, `mean`.
- What the release inventory holds is Open (`SYSTEM_DESIGN.md:264`;
  `notes/survey-data-flow.md:145-153`). Proposal: decision D1.

## Gaps

- The Plan is not two printed pages. It is about two pages by word count
  (1,165 words) and three when printed, because the project's Plan format
  requires fifteen headed sections and six tables; the validator refuses a
  Plan without them. Seven shortening passes were made. A shorter Plan needs
  either a looser format or less per-feature detail: Andres's choice.
- The critic did not read the final text again after the fixes.
- NOT RUN: stamp's plain mode with a parent in another store. It is read
  from source (`R/version_store.R:1624-1632`), not tried.
- `pd_run_pipeline.R:323-325` says the recipes route needs an E: drive; in
  code that check is for Windows only (`R/dependency_plan.R:379-382,405-407`).
  The Plan no longer uses that reason.
- `roadmap.json` still links the three features to the old plan
  (`roadmap.json:54-56`). Proposal: link them to the new Plan (a roadmap
  write; not done).
- `compound-gpid.md` Current Focus is out of date (it says 5 of 9 features
  are done and Phase 3 is next; `roadmap.json` shows 6 done). Not changed.
- ClickUp: no new task was created. The three features already have tasks:
  Step 08 `1gar0bknz21`, Step 09 `1gar0bknz23`, Step 10 `1gar0bknz24`. Step
  08's due date (2026-12-09) has passed; flagged at risk in the comment, not
  moved.
- The temp folder used to count pages is in the session scratchpad and can
  be deleted.

## Commit and ClickUp

- First commit (Plan, status line of the closed plan, this handoff):
  `1037b7ac4f46fdd5fab4f29b82d7a438f82c8881`, on `feat/release-run-20261207`,
  local, not pushed. Its first try failed on a passing `.git/index.lock`;
  the lock was gone seconds later and the second try worked. Nothing was
  removed by hand.
- This section is added by a second local commit.
- ClickUp: one comment on Step 08 (`1gar0bknz21`), id `1700670000041061`,
  marker `[host-op:pipsystem-m2-finish-plan-20261210-v1]`. Status left
  "in progress". No task created.
