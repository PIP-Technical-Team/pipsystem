---
schema: pip-handoff-v2
project: pipsystem
task: orchestrator-self-maintenance
run: 20261215T164910Z-code
status: completed
updated: 2026-12-15T17:15:46Z
owner: Claude Code (internal subagent, lighter process rules)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: db29e55386770594aa6a854ed2c7305a348a6b38
plan: NONE (Option A, approved by Andres 2026-12-15, per the parent's prompt)
next: Done. Committed and pushed on Andres's instruction; M3 continues with a one-page plan in a new session.
---

# Lighter process rules (Option A)

## Summary
The four approved rules now read the lighter way in every rule file that holds them. No commits. The rules are complete; the status is partial only because one test still expects the old words (Gaps).

## Changes (old meaning -> new meaning)
- AGENTS.md:12-19 ClickUp: load skills for every coding task; update at start, progress, block, review, handoff -> load them only when writing to ClickUp; one comment per milestone or per day.
- AGENTS.md:65-67 Minimal first 5: Plan about two pages -> about one page, no predictions table, reviewed once for correctness and simplicity.
- AGENTS.md:124-126 Coordinated Agent Outputs: no length or record rule -> handoff is the only record, about 60 lines, with check results inside; no cg work report, no evidence file per check.
- AGENTS.md:140-143 and ORCHESTRATOR.md:87: setup card for every command or prompt, same session too -> only for prompts for a new session or another tool, saved prompts included.
- ORCHESTRATOR.md:75-76: write a Plan; review, then fix all -> one-page Plan, no predictions; review once from two viewpoints, fix all, no second review.
- CONTRACT.md:28-29, 60, 68-69: evidence files go in the run folder; "Checks run" lists results -> results inside the handoff, one line per check (command, exit code, result); about 60 lines; no cg work report.
- tools/pipsys/kilo/commands/pip-next.md:219: short form "two pages" -> one page, no predictions, reviewed once. Copied to .kilo/ with `pipsys.R install-kilo` (exit 0; `cmp` identical).
- docs/handoffs.md:7,20,26,42 (cited guide to CONTRACT): same handoff and evidence changes, with current CONTRACT line numbers.

## cg findings (read only; core 1.99.0.9000, ~/.agents/skills/cg/pack.json:3)
- No per-project setting exists. cg.py reads only packs, requires-core, settings, classification-levels, approved-tools and data from config.json (scripts/cg.py:646-700; playbooks/setup.md:73). The core lead skill (SKILL.md) names no setting (setup.md:27). config.json not changed.
- Plan review: verifiers are computed from principle frontmatter (cg.py:2686-2709). Five run at the plan stage: P1, P3, P6, P10, P12 (principles/P01,P03,P06,P10,P12, line 4). Two rounds (plan.md:101), one more after a correction (plan.md:113).
- Predictions part is required; "none: this work reports no number" passes (plan.md:57; cg.py:1110-1121).
- Work report always written (work.md:14-25; quick.md:20-22); one evidence record per check under .cg-docs/evidence/ (work.md:55-57; quick.md:85; cg.py:1833-1842).
- Installed Kilo copies: /cg-work writes a work report (.kilo/commands/cg-work.md:115), /cg-light-work too (cg-light-work.md:218-222). /cg-plan-review sends one critic for assumptions and over-engineering (cg-plan-review.md:45-50). review-depth (compound-gpid.local.md:5) sets the code-review agents (light 2, standard 8; cg-setup.md:262-265), not plan review.

## Proposals for Andres (not applied)
- P1: When Andres types /cg, cg keeps its defaults (5 reviewers, up to 3 rounds, predictions part, work report, evidence records). In that case: write "none: this work reports no number" under Predictions, and make the handoff a short pointer to the cg work report, not a copy.
- P2: ORCHESTRATOR.md:77-78 still sends work through /cg-light-work and /cg-work, which always write a work report. Recommended: use them only when Andres asks; otherwise work directly and record in the handoff.

## Checks run
- `grep -rnE '<old wording>' . --exclude-dir={.git,outputs,archive,notes,experiments}`: ClickUp `when work starts|makes material|or is handed off|For every coding task` 0 hits; setup card `Every command or prompt|same-session (commands|recommendations)` 0; records `Sanitized evidence|Commands or checks and their results|Keep evidence, reviewer reports` 0; plans `two pages|cg-plan-review\`, then fix` 22 hits, all in dated records (16 plans, 3 brainstorms, 1 conformance log) plus tests/pipsys/test-pip-next.R:128.
- `Rscript --no-init-file tools/pipsys/pipsys.R status`: exit 1, "Unknown package 'NA'": the command needs a package (pipsys.R:6); pipsys.R unchanged (`git diff --quiet HEAD`). `... status pipsystem`: exit 0.
- `Rscript --no-init-file tools/pipsys/pipsys.R handoffs`: exit 0.
- `Rscript --no-init-file -e "testthat::test_file('tests/pipsys/test-pip-next.R')"`: before 187 pass, 0 fail; after 186 pass, 1 FAIL (test-pip-next.R:125-129 expects "two pages").
- `Rscript --no-init-file tools/pipsys/pipsys.R check-doc docs/handoffs.md`: exit 0, no problems.
- `git diff --stat`: AGENTS.md, ORCHESTRATOR.md, CONTRACT.md, docs/handoffs.md, pip-next.md. The colombia plan's diff predates this task (mtime 2026-12-03T12:53-0500); not touched.

## Not changed, and why
- AGENTS.md:203-211 Compound GPID block: cg setup writes it between markers (templates/pointer-block.md:1).
- .cg-docs/verification.md:63: cg's own template text (templates/verification.md:34); true for /cg runs.
- kilo.json:7, CONTRACT.md:83-87, pip-next.md:162,196-201: only point to the card rule or already limit it to another session.
- Charter and SYSTEM_DESIGN.md hold none of these rules (grep: no hits). Dated plans, brainstorms and outputs are records.
- Unchanged as instructed: gates (AGENTS.md:78-90), Minimal first 1-4, no fabrication (:38), full SHAs (:42), frontmatter (CONTRACT.md:34-48; pipsys reads it at pipsys.R:373-386). The Confidential check rests on config.json levels and user memory, not these files.

## Gaps
- tests/pipsys/test-pip-next.R:128 fails until "two pages" becomes "one page"; that is code, outside this brief.
- /cg and Kilo /cg-work still write a work report and evidence records; no setting turns them off (P1, P2).
- /pip-next keeps raw output in its saved assessment (pip-next.md:182-192), so its handoffs exceed 60 lines; AGENTS.md:135-138 already makes it the exception.
- docs/handoffs.md has older stale lines (E: path at :14, old citations); only rule lines changed.
- tests/pip-orchestration.test.mjs not run: it tests the paused workflow (ORCHESTRATOR.md:198). ClickUp not updated.
- Agents read the new rules only after a reload or a fresh session.

## Parent update (2026-12-15)
- Andres (2026-12-15): keep the ClickUp change (AGENTS.md:12); use cg only
  when he types `/cg`; then write "none" under Predictions and keep the
  handoff a short pointer to cg's work report. Applied in ORCHESTRATOR.md
  ("Planning and implementing"), AGENTS.md (records paragraph),
  CONTRACT.md:68-71 and docs/handoffs.md:26.
- tests/pipsys/test-pip-next.R:128 now expects "one page".
  `testthat::test_file("tests/pipsys/test-pip-next.R")`: 0 failed, 187.
- `test-pipsys.R`: 1 failed of 338, "plan copies get new frontmatter, a
  source line and file links". It fails the same way at db29e55 in a clean
  `git archive` copy, so these edits did not cause it. Cause UNKNOWN.
- `pipsys.R handoffs` exit 0; `status pipsystem` exit 0;
  `check-doc docs/handoffs.md` exit 0.
