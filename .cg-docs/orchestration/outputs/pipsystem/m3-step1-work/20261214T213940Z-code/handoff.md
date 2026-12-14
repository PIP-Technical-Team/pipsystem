---
schema: pip-handoff-v2
project: pipsystem
task: m3-step1-work
run: 20261214T213940Z-code
status: blocked
updated: 2026-12-14T22:00:00Z
owner: Claude Code (/cg work, M3 step 1)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 86e567c9eb09b8e6bcf19033dc5425e2ce1c8d50
plan: .cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md (in-progress)
work-report: .cg-docs/work-reports/2026-12-14-m3-step-1-survey-means-for-test-countries.md
next: Andres decides (1) how C3 treats the 10 pipdata test errors that exist before S2, (2) whether BRB is Confidential, and (3) run A1. Then /cg work resumes at S2.
---

# M3 step 1 work: S1 to S4

ClickUp: subtask `1gar0bknz5a` (parent `1gar0bknz25`, verified with `clickup_get_task`). Comment `1700670000047325` posted (progress and block). Status left at "to do".

## Summary

- S1 done: fifth test country **BRB**: one micro survey in scope (2016, BSLC, consumption) with CPI and PPP but no PCE value. C1 verified (record `0003`). Counts printed by C1: 2542 surveys in scope, 93 countries with at least one survey lacking a value, 309 such surveys.
- S2 stopped before any change: C3 (whole pipdata suite) fails on the unchanged pipdata `5b410d2` (record `0006`). The plan: "if it fails there, S2 stops and Andres decides."
- S3 done: `tools/release-run/survey-status.R` and `tests/release-run/test-survey-status.R`. C4 verified (record `0009`); three broken copies of the tool fail the test (record `0010`).
- S4 code done, check waiting: `run-release.R` takes `--countries-file=` and `--times=`, writes a time row per stage and, for `process`, `process-conditions.csv`. C5 needs run A1 and S2.
- S5, S6 not started (outside this session's scope, per Andres).

## Changes

| Commit | Files |
|---|---|
| `6098aa228ceb77a4178d314823641ffb556ba0d9` | `tools/release-run/find-missing-price.R`, `tools/release-run/m3-test-countries.txt`, work report, evidence, plan status (`in-progress`, set by `cg.py new work-report`) |
| `9a42d5eaa51fe019c344b6657f0c30ede06c7768` | `tools/release-run/survey-status.R`, `tests/release-run/test-survey-status.R`, work report, evidence |
| `86e567c9eb09b8e6bcf19033dc5425e2ce1c8d50` | `tools/release-run/run-release.R`, work report, evidence |

Not pushed. `GLOSSARY.md` (local, excluded from Git): five terms added. No pipdata file changed; no pipdata branch created.

## Checks run

1. Start: `git rev-parse --abbrev-ref HEAD` → `plan/m3-widen-to-all-surveys`; `git rev-parse HEAD` → `f305ff1ab0e853c7207e0749c1eadfdd9d0026d6`; `git status --porcelain` → only ` M .cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not mine, untouched).
2. pipdata worktree `~/temp/pip-release-20261207/pipdata`: `feat/process-what-we-have`, `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f`, clean. Read only.
3. `cg.py evidence` records under `.cg-docs/evidence/2026-12-14-m3-step-1-survey-means-for-test-countries/`: C1 `0002` exit 2 (before), `0003` exit 0; C3 `0005` exit 1 (dependencies not in R's default library), `0006` exit 1 with `R_LIBS` = release library then dev library (D4); C4 `0008` exit 2 (before), `0009` exit 0; ad hoc `0010` (broken copies caught), `0014` (times and conditions round trip); C5 `0012` exit 1 (before; no times file).
4. C3 failures (record `0006`, log in the session scratchpad): `test-m2-engine-authority.R` 9 errors, `stopifnot(nzchar(run))` at lines 26 and 349: needs `PDM2_RUN`, a Mac run folder with `evidence/current-parents.rds` and `phase2/`. `test-dependency-manifest.R:39`: `pd_lease_recover_offline()` aborts "The same-host lease owner process is still alive." for a process number set to `.Machine$integer.max` (test lines 36-45): looks like a macOS fault in pipdata's liveness check (inferred).
5. `cg.py guard` after S4: `FAIL no-evidence: check C5 is not verified` (expected until A1).
6. `cg.py validate` on the work report: problems 0, warnings 1 (final report section not written yet).

## Decisions (full list in the work report, D1 to D12)

- D1 "value present": CPI at base year 2021, PPP `2021_01_02`, PCE at the survey year; NA counts as missing.
- D4 C2/C3 run with `R_LIBS` pointing to the release library, then dev.
- D7 status reasons come from `process` conditions saved by `run-release.R`.
- D8 reporting level of a file = PFW `reporting_coverage`.
- D11 when S2 resumes, install pipdata from the local worktree at the pinned commit (no push needed).

### Evidence for Open items

None found.

## Gaps

- S2 not done: no pipdata change, no C2 test, nothing installed.
- C5 not verified; no real-data stage run; the status tool's loaders have not read the release.
- `validate` will likely need A2 (`download`): the validation list holds Colombia only (counts read for S3). Not checked by a run.
- R3's note "no weight variable: equal weights" is not written (D9).
- `.cg-docs/verification.md` names `status-summary.csv`; the tool writes `<out>-summary.csv`. Not edited.
- The round-3 review finding that C1 checks itself (contract, plan:46) is left as a proposed amendment (D3).
- PPP table: `ppp_default` is TRUE for 2017, not 2021; not checked whether any stage uses it.
