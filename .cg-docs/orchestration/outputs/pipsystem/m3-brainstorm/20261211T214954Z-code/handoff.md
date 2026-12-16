---
schema: pip-handoff-v2
project: pipsystem
task: m3-brainstorm
run: 20261211T214954Z-code
status: completed
updated: 2026-12-14T14:40:00Z
owner: Claude Code (cg brainstorm)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 98235a6c27b22d05d31c6d95a7d484bd2d3666e5
plan: NONE (no M3 Plan exists; this run writes the intent a Plan will be built on)
next: Andres starts the M3 Plan for the first piece in a new session (`/cg plan`); applying the proposed Current Focus text to `compound-gpid.md` needs his word.
---

# M3 brainstorm: what comes first

ClickUp: task `1gar0bknz25` (M3 Widen to all surveys) under coordinator
`1gar0bknz10`. Comment `1700670000045433` posted 2026-12-14 (intent
decided).

## Summary

- Branch `plan/m3-widen-to-all-surveys` created from `origin/main` at
  `98235a6c27b22d05d31c6d95a7d484bd2d3666e5` (equal to the SHA in the
  assignment).
- **Intent decided.** Andres, in chat on 2026-12-14, to the intent as
  shown: "yes".
  `.cg-docs/brainstorms/2026-12-11-m3-widen-to-all-surveys-what-comes-first.md`,
  status `decided`; record
  `.cg-docs/approvals/2026-12-11-m3-widen-to-all-surveys-what-comes-first.c60be0a2b87cf8e3.1.json`
  (text hash `sha256:c60be0a2b87cf8e3bed0a268ff97ae7f5930fbffb5c6cfabe24d544b93c814f2`).
- Ten decisions, all answered by Andres in the session's question dialogs
  on 2026-12-11 (answers are in the intent's Decisions table, in his
  words):
  - D1 width before depth: the mean, to test countries, then all.
  - D2 published PIP mean, 0.01%; finished when every survey has PASS,
    FAIL or NOT RUN with its reason; FAILs are explained afterwards.
  - D3 GROUP files come into the first piece; the rest stays out.
  - D4 test countries first, then all countries on the Windows server.
  - D5 after the first piece: numbers, then reruns (with the row-level
    change detection decision, which closes M1), then estimates.
  - D6 the server run does not wait for datalibweb; downloads stay on the
    Mac.
  - D7 GROUP means: cleaning to one type, and the synthetic data from the
    parametrized Lorenz curve (wbpip method). Andres changed the
    recommended answer here.
  - D8 the proposed Current Focus text is accepted as a proposal.
  - D9 a GROUP survey then goes through the same chain as micro data.
  - D10 the wide runs do not wait for the GROUP work.
- Proposed, not applied: the Current Focus text (in the intent, section
  "Proposed Current Focus text"). No roadmap or `SYSTEM_DESIGN.md` change
  is proposed.

## Changes

- New files: the intent and its approval record. One local commit holds
  them and this handoff (SHA in the session's final message and in
  `git log`; it cannot be written into the file it commits). Not pushed.
- New file: this handoff.
- `GLOSSARY.md` (local, excluded from Git): terms added in this run.
- No package file, no `SYSTEM_DESIGN.md`, `roadmap.json` or
  `compound-gpid.md` change. No commit, no push.

## Checks run

1. `git rev-parse --show-toplevel` → `/Users/acastanedaa/Developer/pip/pipsystem`.
2. `git fetch origin`; `git rev-parse origin/main` →
   `98235a6c27b22d05d31c6d95a7d484bd2d3666e5`. Not moved.
3. `git status --porcelain` → only
   ` M .cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not mine,
   untouched). `git diff --stat HEAD origin/main` for that file: empty, so
   the switch did not touch it.
4. `git switch -c plan/m3-widen-to-all-surveys origin/main` → HEAD
   `98235a6c27b22d05d31c6d95a7d484bd2d3666e5`.
5. `cg.py status --guide --playbook brainstorm` → `phase: setup`, `reason:
   no .cg-docs/config.json`, `stops: none`. See Gaps.
6. `cg.py new intent "M3 Widen to all surveys: what comes first"` →
   created the intent file. `cg.py validate <intent>` on the finished
   text → `problems: 0`, `warnings: 0`.
7. Package checkouts read (read only):
   - pipster `/Users/acastanedaa/Developer/pip/pipster`, branch `PROD`,
     `1a3555647f7389f0e7e19ac24abba959181970e0`, clean: `NAMESPACE`.
   - pipdata `/Users/acastanedaa/temp/pip-release-20261207/pipdata`,
     branch `feat/process-what-we-have`,
     `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f`: `NAMESPACE`,
     `R/pd_run_pipeline.R:472-483` (read with `git show`).
   - pipaux `/Users/acastanedaa/Developer/pip/pipaux`, branch
     `fix/m2-aux-validator-checkpoint`,
     `456cdd4bbb038f5df342754db1118b0d6c6ff3ee`, clean: file names under
     `R/` only.
   - pipdata `/Users/acastanedaa/Developer/pip/pipdata` is on
     `fix/m2-cpi-admission-checkpoint`,
     `be161e51230ad4e5baee453da46c2a17273a3cba`; not read.
8. `gh pr view 47 --repo PIP-Technical-Team/pipdata` → OPEN, head
   `feat/process-what-we-have`, base `fix/validation-report-real-data`.
9. ClickUp task `1gar0bknz25` read: status "to do", start 2026-12-21, due
   2027-01-22, 17 subtasks, all "to do".
10. wbpip `/Users/acastanedaa/Developer/pip/wbpip`, branch `PROD`,
    `ae0d3937bc61b27fa4566e72a75c56e562ac7f88`, clean (read only):
    `R/sd_create_synth_vector.R:1-33`, `R/gd_clean_data.R`, `NAMESPACE`.
    The release library holds wbpip
    `fd2c687ed527ebe33d0a7addf9859f72f71ff39f`, another commit.
11. pipdata at `5b410d2` (same checkout as item 7): `git grep` for
    `dlw::` (2 calls: `R/pipdata_dlw_compare.R:219`,
    `R/pipdata_get_gmd.R:522`), for `synth|lorenz` (no match), for `gdm`
    (no match); `R/pd_wbpip_clean.R:60-135`, `R/inv_dlw_load.R:176-179`.

12. Before recording the yes (2026-12-14): the intent file's last change
    was 2026-12-11T23:24:14Z (`stat`), before it was shown to Andres;
    `cg.py validate` → `problems: 0`, `warnings: 0`; branch and HEAD as
    in item 4.
13. `cg.py approve <intent> --reply 'yes'` → "approved", record and hash
    as in the Summary. It worked without the `cg` setup.
14. ClickUp: comment `1700670000045433` on task `1gar0bknz25`. Status
    left "to do" (the assignment asked for one comment only).

### Evidence for Open items (proposals, not applied)

- Row-level change detection (`SYSTEM_DESIGN.md:212-217`, Open): Andres
  decided when it is decided (D5: with real-data rerun evidence, after the
  numbers), not what the answer is. No design text is proposed here.
- Where the synthetic distribution is built is not stated in the design
  (`SYSTEM_DESIGN.md:65` names it, the stage table `:163-173` does not).
  Andres counts it as part of cleaning and formatting grouped data
  (intent, D7). Proposal for a later design update: say so in section 5,
  stage 3. Not applied.

## Gaps

- Decided is the intent, not a Plan. No M3 Plan exists yet; no code, no
  data, no run in this task.
- The proposed Current Focus text is accepted as a proposal (D8) and NOT
  applied to `compound-gpid.md`, which still describes M2 at 5 of 9.
- The approval record holds Andres's name and work e-mail (taken from the
  Git settings), and the repository is public. Committed locally only.
  Before a push: decide whether the record goes with it (the same e-mail
  is already in the commit history as author).
- The `cg` tool's one-time setup (no `.cg-docs/config.json`) was not run:
  it would change `AGENTS.md` and needs data rules only Andres can give.
  The tool created, validated and approved the intent without it. A later
  `/cg plan` will ask for it again.
- The time estimate for a full run (about 100 hours on the Mac) is
  inferred from file counts, not measured. The test-country step measures
  it.
- Inferred, not traced in full: that `validate`, `process`, `means` and
  `record` never contact datalibweb. D6 rests on it. The Plan should check
  it before the server run.
- Not read: `compare-published-COL.R` (on the temp share), so where the
  published means come from is taken from the handoff, not the script.
- Not checked: whether the PCE/CPI match stop (354 rows) is still open at
  pipdata `5b410d2`; the source is the design's Gaps text of 2026-12-09.
- UNKNOWN: why three Colombia GROUP files have no `gd_type`; where the
  current pipeline takes the mean for synthetic data (assumed: `gdm`);
  how many PFW surveys are GROUP only; whether the Windows server can
  run the release script (its supervisor calls a Mac-only command).
- Ten assumptions are part of the decided intent; each says what changes
  if it is wrong. Assumptions 4 and 5 (where synthetic data are built,
  where their mean comes from) were not checked against the current
  pipeline.
- ClickUp subtask dates (2027-01-05 to 2027-01-22) follow the old feature
  order. Not changed. The 2027-01-22 due date is not assessed against the
  bigger first piece; to be set when the Plan is written.
- Package checkouts were read on 2026-12-11 and not read again on
  2026-12-14.
- `GLOSSARY.md` is local and excluded from Git; four terms were added.
