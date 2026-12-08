---
schema: pip-handoff-v2
project: pipsystem
task: real-data-release-run-20261207-test
run: 20261208T233000Z-survey-flow-rule-phase1
status: running
updated: 2026-12-08T23:45:00Z
owner: claude-code main session
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: feat/release-run-20261207
head: b88c0efc5486dc11df6218ad37aa5a0ee8a73ad5
plan: .cg-docs/plans/2026-12-08-m2-process-what-we-have.md (approved 2026-12-08)
next: the session continues with Phase 2 of the plan (pipdata); Andres answers the four questions in notes/survey-data-flow.md, section 6.
---

# Release run 20261207_TEST: survey-flow rule recorded, plan approved

ClickUp: subtask `1gar0bkpawp` under M2 (`1gar0bknz1h`).
Continues `20261208T212000Z-validate-col-stamp-save-recovery`.

## Summary

Andres, in chat on 2026-12-08: "Plan approved. D1 yes, D2 yes, D3 yes, D4
yes." In the same message he explained how survey data arrive and how PFW
relates to releases, and asked that it be written in the reference files as
the session understands it, with questions.

His statements, in short (full text in the chat; the session's written
understanding is `notes/survey-data-flow.md`):

1. DLW is a collection of folders, one per country; each survey has a raw
   file and a GMD file; GMD has modules (GPWG, ALL, BIN from the Luxembourg
   Income Study, HIST, GROUP) and each module has versions.
2. A new survey, or a new version of one, is noticed by the first part of
   the system and is then processed and at least saved, whether or not PFW
   lists it. If PFW does not list it, the user is told before processing
   begins.
3. PFW is the source of truth for what one release makes available. A
   survey can be in one release and out of the next and stays saved; a
   survey can have different versions in two releases; an unchanged survey
   is used with the same version in both. The system must know which version
   belongs to which release.
4. All of this is recorded in the inventory and log files.

## Changes

- `SYSTEM_DESIGN.md`:
  - section 2: DLW row extended; rows "Inventory" and "Release inventory"
    added;
  - section 3.1: new Decided "How survey data arrive" and "Arrival starts
    processing"; new Open "What 'processed' covers for a survey PFW does not
    list";
  - section 3.3: **an existing Decided sentence reworded**, PFW role 1. Old:
    "It decides which surveys exist in the system. A new row adds a survey.
    An exclusion removes one." New: it decides which surveys are part of a
    release, and does not decide what is downloaded, processed or stored.
    The old text is kept in a note under the item. Basis: statement 3 above
    and his request to write the explanation into the reference files;
    reported to him in chat for confirmation;
  - section 8: new Decided "Surveys across releases" and "Inventories and
    logs hold the record";
  - section 9: new Decided "Work with what is available" and "Completeness
    is reported, not enforced" (D1 of the plan, plus "before processing
    begins" from statement 2);
  - section 14, Gaps: the two places where pipdata contradicts section 9.
- New `notes/survey-data-flow.md`: the explanation in detail, the inventory
  and log files found today, where the code differs, four questions.
- `.cg-docs/plans/2026-12-08-m2-process-what-we-have.md`: status active,
  Phase 1 done, two updates from the explanation.

## Checks run

- `Rscript --no-init-file tools/pipsys/pipsys.R check-doc SYSTEM_DESIGN.md`:
  no problems reported.
- Read only, run library (pipdata `202e17c5cbdb9aeb1fe1fdb45b5fe6dd45c1d5e8`):
  - inventory and log files as listed in `notes/survey-data-flow.md`,
    section 4 (folders listed; the April release inventory and the download
    log opened with `qs2::qs_read()`);
  - cleaning aborts with class `info_pfw` when PFW has no row with
    `inpovcal == 1` for the survey (`R/get_country_pfw.R:88-105`); the class
    is in the clean stage's recoverable list
    (`R/pipeline_stage_cores.R:130-134`). Read in code, not run.

## Gaps

Evidence for Open items, proposed and not applied:

- Section 3.1, Open "What 'processed' covers…": download and validation do
  not consult PFW; cleaning requires a PFW row. Proposal in Question 1.
- `last_ver_inv()` (`R/utils.R:335-366`) keeps the newest master and
  harmonization version per survey and module in the older route
  (`R/valid_dlw_load.R:123,593`). Whether `pd_run_pipeline()` applies it is
  UNKNOWN.

Questions for Andres: `notes/survey-data-flow.md`, section 6 (four).

UNKNOWN: whether the April release inventory was filtered by PFW; what the
logs under `pip_repository/pip_logs` record; whether any code already
compares PFW with the available surveys.
