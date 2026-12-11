---
schema: pip-handoff-v2
project: pipsystem
task: process-complexity-assessment
run: 20261210T173116Z-opus
status: completed
updated: 2026-12-10T17:45:00Z
owner: independent reviewer (Opus sub-agent, read only)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: 3c9b801a58e384ba4cd14c1a19eae89be5ce8911
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (read, not changed)
next: Andres reads the verdict and the ranked list and picks what to adopt; nothing changes while the 49-file Colombia run is going.
---

# Are we overcomplicating the process? Second review

## Summary/verdict

Partly yes, and now mostly in the paperwork, not the code. The order of work
was fixed: one survey first. That paid off. Three runs in under two hours
went from the first metadata attempt to a PASS against published PIP (fifth
run 14:53 UTC, seventh 16:42 UTC; plan:222,269). But every run, even a
two-minute one, still gets its own handoff, a plan paragraph, a ClickUp
comment and a commit, and they repeat the same facts. Since the last review,
pipsystem gained about 630 lines of Markdown and 41 lines of R. The safety
gates that matter (approval before writing shared stores, stamp versions,
the comparison with published PIP) should stay. **Single most valuable
simplification: write each run once.** Keep one living handoff for the
Colombia task, updated in place, and cut the plan to a short status table.

Repositories read (read only):

| Repo | Path | Branch | Full SHA | Uncommitted |
|---|---|---|---|---|
| pipsystem | `/Users/acastanedaa/Developer/pip/pipsystem` | `feat/release-run-20261207` | `3c9b801a58e384ba4cd14c1a19eae89be5ce8911` | ` M .cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not used) |
| pipdata | `/Users/acastanedaa/temp/pip-release-20261207/pipdata` | `feat/process-what-we-have` | `a01cb960474afce53a9de877b9b3cb560b7f53c0` | none |

## Evidence

Paperwork against code:
- Commits since 2026-12-09 21:00 (`git log --numstat`): 671 lines added.
  R: `run-release.R` +34, `install-main.R` +7. The rest is Markdown: three
  handoffs (186, 199, 109 lines) and the plan (+136). That is about 15 lines
  of text per line of code. The last review counted about 3 to 1.
- The plan is 497 lines (`wc -l`). AGENTS.md:64 asks for about two pages.
  The plan's Phase 5 is a run diary (plan:152-284). Each handoff lists "the
  plan is longer than two pages" as a Gap (fifth:181, sixth:195,
  seventh:105) instead of fixing it.
- The same run is written up to five times. Seventh run result line: plan:271-273,
  seventh handoff:50-52, ClickUp "Progress 19" (seventh:108-109), commit
  `3c9b801`. Run status also sits in `SYSTEM_DESIGN.md:417`, a design file.
  `install-main.R:50-69` is a 20-line change log of every pipdata fix,
  which Git already holds.
- Gaps repeated in each handoff without action: keep the temp folder, PR 47
  body is out of date, stamp not re-read (fourth:164-168, sixth:192-197,
  seventh:104-107).

The per-run ritual against the run itself:
- One-survey runs took 34 s, 91 s and 142 s (fifth:68, sixth:72,
  seventh:48). Around each: a "before" and "after" probe (fifth:87-88,
  sixth:96-97, seventh:67-68), a handoff, a plan edit, a ClickUp comment, a
  commit, and Andres's approval ("approved once", plan:245,270).
- The no-write check (`process-dry-run.R`) took about 15 minutes for
  Colombia (fourth:50-53). It covers the clean step only
  (`process-dry-run.R:16-17`). A one-survey real run covers all three steps
  in about 2 minutes and stamp keeps earlier versions.

Code (pipdata `a01cb96…`):
- New faults since the last review: F26 (a call to the wrong pipload
  function, hidden by a test stand-in; plan:331), F27 (a strict check
  refusing normal CPI data; plan:332), F28 (the checkpoint wanted hashes the
  worker did not return, hidden by a test stand-in; plan:333). Two of three
  are again in checks and bookkeeping. None was a wrong number.
- Checkpoints still save both lists after every survey and step. The
  seventh run saved 6 list versions while no file changed (seventh:59-65).
  The save is skipped only if the list is unchanged
  (`R/dependency_manifest.R:504-509`); why it changed is UNKNOWN. For 49
  files this could mean up to about 290 list versions (estimate: 49 x 3
  steps x 2 lists; not counted, plan:439-441).
- F25: every run re-cleans every file, about 24 minutes for Colombia
  (fourth:160-161). This is not a safeguard: skipping unchanged work is the
  charter's goal (`compound-gpid.md:12`).
- The numbers: mean 18.9798266653 against published 18.9814528689,
  -0.008567%, limit 0.01% (seventh:79-82). The CPI rounding noted in
  plan:458-459 (1.2598124863 against 1.259812) is a relative gap of about
  0.00004%, so it explains well under 1% of the 0.0086% (my arithmetic).

## Previous recommendations follow-up

| # | Recommendation (20261209T215740Z) | Status | Evidence |
|---|---|---|---|
| 1 | One survey end to end before full-country runs | Adopted; it worked | `--survey` option, `8a4fc0c`; runs 5-7, PASS (plan:269-283) |
| 2 | Read-only number check | Adopted with a change; now moot | `pd_deflation()` failed, `deflation()` used (fifth:115-126); step 10 PASS replaces it |
| 3 | Postpone fence, manifest, lease, F25 work | Adopted | No such change in `a2328c8`, `22bccf9`, `a01cb96`; F25 in Later (plan:402) |
| 4 | Fewer handoffs, plan to two pages, ClickUp daily | Ignored | 3 more per-run handoffs; plan 355 to 497 lines; ClickUp Progress 16-19, one per run |
| 5 | Touched tests only, full suite before merge | Adopted | sixth:194 |
| 6 | Keep no-write check, error printing, pinned library, stamp, invalidation, approvals | Kept | `run-release.R:319-346`; `install-main.R` |
| 7 | Owner to reconsider manifest vs stamp, checkpoint frequency, test writes to shared stores | Not yet; now due (first PASS done) | Fourth:145-146 forwards 7a. Note: 7c touches Decided `SYSTEM_DESIGN.md:274` ("Test releases are releases") |

## Ranked recommendations

1. **Write each run once.** What: one living handoff for the Colombia
   task, updated at checkpoints (AGENTS.md:118-119 allows this). Replace
   plan:152-284 with a 10-line status table that links to it. Move the F
   and D tables to a separate file. Drop the change log in
   `install-main.R:50-69` (one line per override). Why: the same facts are
   written 4-5 times; the plan breaks AGENTS.md:64. Effort: about 1 hour.
   Risk: thinner trail; Git, logs and the one handoff keep the facts.
   Approval: the plan cut no (AGENTS.md:64 already asks for it). Whether
   each real run counts as a "new attempt" needing a new folder
   (AGENTS.md:120) is for Andres to confirm. Commits need his word anyway.
2. **One ClickUp comment per milestone or per day, not per run.** Why:
   Progress 16-19 repeat the handoffs. Effort: none. Risk: ClickUp lags by
   hours. Approval: yes, AGENTS.md:15-17 asks for an update on "material
   progress".
3. **One scoped approval for reruns.** What: Andres approves, once, "process
   for 20261207_TEST, Colombia, one survey or all, after a fix of a plain
   fault". Why: each 2-minute run waits for a chat round. AGENTS.md:92-94
   lets an approval cover the same action in the same scope. Effort: none.
   Risk: a bad run writes more list versions; stamp keeps the old ones and
   D7 and D10 repaired lists in minutes. Approval: yes (shared-store gate,
   AGENTS.md:56,74).
4. **Skip the no-write check for one-survey runs.** Keep it only before a
   full-country run after a change to the clean step. Why: 15 minutes, clean
   step only, against a 2-minute real run of all steps. Effort: none. Risk:
   a clean-step fault writes one survey's version; stamp keeps the old one.
   Approval: no.
5. **Drop the "before" probe.** The "before" state is the last run's
   "after". Keep the "after" probe. Effort: none. Risk: none seen. Approval:
   no.
6. **Next engineering item after Colombia: F25, then checkpoint
   frequency.** Not hardening: F25 costs 24 minutes per run and is the
   charter's core. Per-survey list saves may give about 290 versions per
   Colombia run. Effort: UNKNOWN (cause not found). Risk: touches pipdata's
   build record, which sits next to stamp (`SYSTEM_DESIGN.md:202`, Decided:
   stamp decides what reruns). Approval: yes for any behaviour change and
   for the manifest question.
7. **Take run status out of `SYSTEM_DESIGN.md:417`.** Keep design text there
   and link to the plan. Why: a third copy of run status in a design file.
   Effort: 15 minutes. Risk: low. Approval: yes, it is in the design file
   (it is not a Decided item, but Andres owns that file's changes).

## Keep

- Andres's approval before a run writes shared stores (AGENTS.md:56,74).
  Item 3 changes how often he is asked, not the gate.
- Step 10, the comparison with published PIP. It is the only check against
  wrong numbers. Run it on every Colombia survey with a price-adjusted
  file. The 0.0086% gap is near the 0.01% limit, and its cause is UNKNOWN
  (plan:457-459). Other surveys may fail.
- stamp versions and the invalidation of a failed survey's pointers
  (`R/pipeline_stage_cores.R:193-199`): they stop old outputs from being
  used after a failed rebuild.
- The "after" probe of the shared list. It found the 456-column damage (F20).
- Printing every error (`run-release.R:319-346`), the pinned run library
  and install receipts (`install-main.R:107-117`), full SHAs.
- The F and D records themselves, in one place.

## Gaps

- The 49-file Colombia run was in progress; its result is not in this
  review. The 290 list versions figure is an estimate, not a count.
- UNKNOWN: why the seventh run saved 6 list versions while no file changed.
- UNKNOWN: how long Andres waits per approval; no log records it.
- UNKNOWN: whether AGENTS.md:120 ("new run folder for a new attempt") means
  one folder per real run. My reading is that it does not; Andres decides.
- The last review said the fence has 25 call sites. At `a01cb96` I find 11
  lines naming `pd_revalidate_snapshot` or `pd_assert_execution_fence` in 6
  files (`grep`). Counting method may differ; not resolved.
- ClickUp comments were not read; their content is taken from the handoffs.
- Temp-share logs were not read; run times come from the handoffs and plan.
- `compound-gpid.md` Current Focus (reviewed 2026-11-25) is out of date: it
  still says Phase 3 is next (`compound-gpid.md:5,39`).
- New terms were not added to `GLOSSARY.md`: this review allowed one write.

## Changes

NONE, apart from this report.

## Checks run

Read only: `git rev-parse`, `git status --short`, `git log`, `git log
--numstat`, `wc -l`, `grep`, `sed` on the two checkouts above. No R, no
tests, no runs.
