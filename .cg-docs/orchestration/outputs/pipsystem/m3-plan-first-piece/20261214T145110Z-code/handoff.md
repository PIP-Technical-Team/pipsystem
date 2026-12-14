---
schema: pip-handoff-v2
project: pipsystem
task: m3-plan-first-piece
run: 20261214T145110Z-code
status: done
updated: 2026-12-14T21:35:00Z
owner: Claude Code (M3 plan, first piece)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: fe7aa8fd94ff92d0e59c27917f1c26c68200d8b0
plan: .cg-docs/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.md (approved)
next: Andres starts /cg work on the approved Plan in a fresh session (slice S1); decide before any push whether approval records with his name and work email may go to the public repository.
---

# M3 first piece: Plan (survey mean for every country against published PIP)

ClickUp: task `1gar0bknz25` under coordinator `1gar0bknz10`. No update
yet: the assignment asks for one comment when the Plan is approved or
blocked, and the subtask dates are set when the Plan is written.

## Summary

- Checkout verified (Checks run, item 1).
- The cg tool cannot be started from inside the agent's turn
  (`disable-model-invocation`). Andres typed `/cg plan` on 2026-12-14.
  `cg.py status --guide --playbook plan` → `phase: setup`, `reason: no
  .cg-docs/config.json`, `stops: none`, `waiting-on-human: none`,
  `ready-to-plan:` the M3 intent; plan opens once setup is done.
- **Waiting on Andres:** the setup proposal (packs, R style, verification
  profile draft, data rules, files to write) was put to him. `cg.py setup
  --dry-run` → would create `.cg-docs/config.json` and
  `.cg-docs/verification.md`, would change `AGENTS.md`. Nothing written.
- The four read-only checks the assignment asks for are done. Results:
  1. **datalibweb.** At the commits the release library holds, only the
     `download` stage reaches datalibweb. `validate`, `process`, `means`
     and `record` do not (static read, not a run). They do need GitHub:
     the run script asks `gh` for a token and `record` compares the saved
     PFW with GitHub.
  2. **PCE/CPI match stop: still open, narrowed.** Since pipdata
     `5e01ba366e1fafe360419a7ee5cf21cc2461c6d8` (2026-12-08), a survey
     outside the chosen countries no longer stops the run. A survey inside
     the run with no PCE (or CPI) row still stops the whole `process`
     stage once it has a cleaned file.
  3. **Published means.** `compare-published-COL.R` reads them from a saved
     file given on the command line, `published-pip-COL-20261209.csv`
     (26 Colombia rows from the public PIP service, newest version
     `20260922_2021_01_02_PROD`, read 2026-12-09). The exact call that
     made the file is not recorded. The script is Colombia-only.
  4. **Assumptions 4 and 5.** Assumption 5 (mean from `gdm`) matches the
     current production pipeline. Assumption 4 (synthetic step in
     pipdata's cleaning, calling wbpip) is possible but needs more inputs
     than pipdata's cleaning has today (population, CPI, PPP). Details in
     Checks run, item 6.

## Progress 2026-12-14 (after setup)

- Andres approved cg setup: "yes; .cg-docs/orchestration/outputs=Public; tables=Public; tools/pipsys=Public; Claude Code may read Official Use Only; levels: Public;Official Use Only;Confidential;Strictly Confidential".
- `cg.py setup` created `.cg-docs/config.json` and `.cg-docs/verification.md` (filled with the approved draft, status draft) and added the pointer block to `AGENTS.md` (10 lines, inside markers). Status: phase ready, stops none.
- Fact: the 46 data files in those three folders are tracked in Git and the GitHub repository is PUBLIC (`gh repo view --json visibility`); PFW's repository `PIP-Technical-Team/aux_pfw` is PUBLIC too.
- Plan draft written: step 1 only (test countries, Mac). `cg.py validate`: problems 0, warnings 10, all from open Q1-Q3 and unrecorded dataset levels. Verifiers not run yet.

- Round 1 answers (Andres, 2026-12-14) written into the Plan: test countries COL, JPN (BIN), BGD (HIST 1995, chosen from ALB 1996 / ARG / BGD 1995), CHN (GROUP, urban/rural prices), plus a fifth found by code in S3; Q3 "I don't have one ... investigate", so S3 finds the cases and R5 takes the recommended rule; predictions "no expectation" in his words. Recorded with `cg.py setup --data`: `github.com/PIP-Technical-Team/aux_pfw=Public`, `smb://w1wbgencifs01.wb.ad.worldbank.org/pip/PIP_ingestion_pipeline_v2/aux_repository=Public`. `validate`: problems 0, warnings 4, all from the open part of Q2.

- Round 2 (Andres): "Q2: pip_repository=Official Use Only; published PIP means=Public; kilo_temp/m3-step1=Official Use Only; none of COL, JPN, BGD, CHN is Confidential". Recorded with `cg.py setup --data`. Data agreement: survey data anonymized, estimates public; read/open/change by code without other limits (saved to agent memory and Plan Boundaries). Priority: "the processing of the data is more urgent and important" than the estimates; Plan reordered: S1 fifth country, S2 pipdata missing-price fix, S3 status tool, S4 validate+process test countries (C5), then S5-S7 mean comparison. `validate`: problems 0, warnings 0. Plan is about 2,900 words, above the two-page target, mostly cg template text.

- Verifier round 1 (all independent, all FLAG; 30 findings, recorded word for word in `.cg-docs/conformance/plans/2026-12-14-m3-first-piece-survey-means-for-test-countries.jsonl`). Fixes applied: Colombia reproduction slice dropped (COL stays as control in C7); join key, one line per survey and module, PPP version and no-PPP rule stated; stage times by code; C1 must find a fifth country; C3 baseline must pass first; published file saved once; Minimal-first rules in Boundaries; no household rows in handoffs, Git logs, commits or fixtures; fifth country named in A1 for a Confidential check; Facts section cut to one fact. `.cg-docs/verification.md` lists the new tools and outputs. Left as is: absolute pipdata worktree path in C2/C3 (Mac first; moved to step 2 under Later). `validate`: 0 problems, 0 warnings.

- Verifier round 2 (independent, all FLAG; 21 findings; recorded; no fixes after round 2 by the playbook). Main ones: published-row match by reporting year has no source for a file's reporting year; PFW scope key (inpovcal, welfare type) undefined; PPP version not held to 2021_01_02; FAIL without reason not an error case; module rule (GPWG preference) missing; files with no weight variable get equal weights silently; plan length 2,986 words (split or trim). `tier`: elevated (number, personal, interface, size 10 files); every dataset cleared. `conformance`: missing none.

- Andres (correction): "Fix the round-2 findings and trim, do not split." F1: survey-year estimates use the decimal reporting year from PFW; lineup years interpolate. F2 yes (same weights for JPN BIN, BGD HIST). F3 yes (public PIP serves PPP 2021_01_02). All round-2 findings fixed except the absolute pipdata worktree path in C2/C3 (Mac first; under Later for step 2). Dropped-rows gap: approving the Plan accepts it for step 1 (stated in the Plan). Plan 2,690 words. `validate` 0/0. Round 3 started.

- Verifier round 3 (after the correction; independent; all FLAG; 20 findings; recorded; no fixes by the playbook). Main: no rule for a line with no published row (dropped in the trim); PPP column `welfare_ppp_2021_01_02` not named; "no PPP value" names no vintage; Out-of-scope cleaning description does not match pinned code (wbpip drops negative welfare and zero weights; pipdata stops on missing weight); scope `inpovcal == 1` not confirmed by Andres; dropped-rows gap; split suggested again; reuse compare-published-COL.R; times kept out of compared outputs; run order in verification.md. `conformance`: missing none.

- Approved: Andres replied "Yes" (2026-12-14). `cg.py approve` -> record `.cg-docs/approvals/2026-12-14-m3-first-piece-survey-means-for-test-countries.d7ec51cbe25c0d23.1.json`, hash sha256:d7ec51cbe25c0d23745f59996b29e99a49d8481b4da53fdf566f0ae3370b02e5. Round-3 findings (20) left to the work under the Plan's choice rules; listed in the conformance record.
- ClickUp: 17 subtasks of `1gar0bknz25` re-dated in dependency order with `task.update_many` (11 calls, all returned their task ids); comment `1700670000047236` on `1gar0bknz25` reports approval and flags 2027-01-22 as at risk (M3 forecast about 2027-02-17; milestone date not moved).

## Changes

- New file: this handoff.
- `GLOSSARY.md` (local, excluded from Git): four terms added (gdm, Lorenz
  curve, synthetic data for grouped data, bottom censoring).
- No package file, no Plan, no commit, no push, no data written.

## Checks run

1. `git rev-parse --abbrev-ref HEAD` → `plan/m3-widen-to-all-surveys`;
   `git rev-parse HEAD` → `fe7aa8fd94ff92d0e59c27917f1c26c68200d8b0`;
   `git status --porcelain` → only
   ` M .cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (not mine,
   left alone). Matches the assignment.
2. Skill call `cg` → refused: "cannot be used with Skill tool due to
   disable-model-invocation. Ask the user to run /cg themselves".
3. **Commits read.** Release library
   (`~/Library/Application Support/pipsystem/R/<arch>/<R version>/main`,
   `tools/release-run/main-library.R:5-13`), `RemoteSha` in each
   `DESCRIPTION`: pipdata `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f`,
   pipfun `a5b8ca60d180921a373080f6a1da0299ebc2629f`, pipload
   `4ef0d90a974cb6ff0725da69373bde421dd04ad5`, pipaux
   `aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4`, stamp
   `df67ba4b5a8ce37990a14acd008fbdbad62e1c97`, dlw
   `5315636f9a09d823af03f8a9a81f24d684071598`, pipster
   `1a3555647f7389f0e7e19ac24abba959181970e0`, wbpip
   `fd2c687ed527ebe33d0a7addf9859f72f71ff39f`. Each was read with
   `git show`/`git grep` at that commit in the registered checkout, without
   switching branches. Registered pipdata checkout: branch
   `fix/m2-cpi-admission-checkpoint`, HEAD
   `be161e51230ad4e5baee453da46c2a17273a3cba`, clean; `5b410d2` is also
   the remote head of `feat/process-what-we-have` (`git ls-remote`).
4. **Check 1, datalibweb (static read).**
   - pipdata `5b410d2` has two calls to the `dlw` package and no other
     reference: `R/pipdata_dlw_compare.R:219` (`dlw_server_catalog()`,
     inside `.load_dlw_acquisition_server_catalog()`) and
     `R/pipdata_get_gmd.R:522` (`dlw_get_gmd()`, inside
     `.acquire_one_gmd()`, called only from `.pipdata_get_gmd_core()` at
     `:1406`). `NAMESPACE` imports nothing from `dlw`.
   - Callers of the catalog loader: `dlw_gmd_new()` (`compare.R:1025`),
     `dlw_gmd_list()` (`:1155`), `.require_verified_dlw_acquisition_write()`
     (`:976`, called from those two), `.pipdata_get_gmd_core()`
     (`get_gmd.R:1170`), `.acquire_and_validate_m2_one_survey()`
     (`:1526`, no caller in `R/`).
   - `dlw_gmd_list()` and `pipdata_get_gmd()` are called only from
     `pipdata_dlw_process()` (`R/pipdata_dlw_process.R:783,814`), and only
     when `get_dlw_data` is TRUE (`:713-714`, `:808-810`). No caller of
     `dlw_gmd_new()` in `R/`.
   - `tools/release-run/run-release.R:253`: `validate` passes
     `get_dlw_data = FALSE`. `process`, `means`, `record` call
     `pd_run_pipeline()`, `pd_survey_means()`, `pd_release_record()`
     (`:288,314,331`), none of which reaches the functions above.
   - pipload, pipfun, pipaux, pipster, stamp, wbpip at the commits in
     item 3: `git grep -i "dlw::|datalibweb|library(dlw)"` in `R/`,
     `DESCRIPTION`, `NAMESPACE` → no match.
   - GitHub needs (server must reach GitHub): `run-release.R:123-127` (token at `:125`)
     (`gh auth token`), `:132` (`pipfun::get_pip_releases()`, `check` and
     `release` only); pipdata `R/pd_release_record.R:488-505`
     (`pd_github_file_sha()`, `record` stops if the saved PFW differs from
     GitHub).
5. **Check 2, PCE/CPI stop (static read, pipdata `5b410d2`).**
   - `R/pd_run_pipeline.R:1`: the processing inputs include `pce`.
   - `R/pd_run_pipeline.R:620,705,755`: the scope is
     `inv$survey_id`, the validated surveys of the chosen countries
     (`:524-526`); with no countries, every validated survey.
   - `R/dependency_execution.R:757-761` (commit `5e01ba3`): surveys
     outside the scope are skipped, so they cannot stop the run.
   - Inside the scope: for a survey with a cleaned file,
     `pd_entity_input_state()` (`:797`, no error handler around it)
     → `pd_aux_component_projection()` (`R/dependency_inputs.R:353-358`)
     aborts "Missing exact pce projection." with class
     `pipdata_dependency_input_missing`. The facts are refreshed after
     cleaning (`pd_run_pipeline.R:695-706`), so the stop comes in the same
     run. Not seen on real data: no country with a missing PCE row has been
     processed.
   - The 354 rows / 60 countries figure is from
     `notes/survey-data-flow.md:161-163` (2026-12-09), not recounted.
6. **Check 4, assumptions 4 and 5.**
   - Local checkouts: `sd_create_synth_vector` is used only by wbpip itself
     and by pipfaker (`R/fk_cache_group_gen.R:48`, test data). pipdata and
     pipster: no synthetic-data code (also in the brainstorm handoff).
   - wbpip `fd2c687` (installed): `R/sd_create_synth_vector.R:26-33`,
     internal (`@keywords internal`), arguments `welfare, population, mean,
     pop = NULL, p0 = 0.5, nobs = 1e5, selected_model = NULL, verbose`.
   - Current production pipeline, GitHub
     `PIP-Technical-Team/pip_ingestion_pipeline`, branch `master`,
     `38d066e42b5b913b520c7d533d10ff63006030b6` (not registered; read only
     through `gh api`), `R/from_gd_2_synth.R`:
     - inputs `gdm`, `pop`, `cpi`, `ppp`, `pfw` (`:12-16`); PFW rows with
       `use_groupdata == 1` joined to `gdm` by country and year (`:52-56`);
     - the mean is `gdm`'s `survey_mean_lcu`, monthly turned to daily
       (`* 12/365`, `:80`), and passed as `mean`; `pop` comes from the
       population table (`:275-278`);
     - the grouped-data type comes from `gdm` (`:235`), not from the
       downloaded file; cleaning is `wbpip:::gd_clean_data()` per area
       (`:240-244`);
     - after the synthetic vector: bottom censoring at 0.28 a day for
       2021 PPP (`:264-265,291-295`) and conversion to PPP with
       `wbpip:::deflate_welfare_mean()` (`:300-302`);
     - any error or warning gives an empty row of NA, without a message
       (`:307-313`);
     - called from `_targets.R:158-167` as its own step.
   - pipaux `aa712fb`, `R/aux_gdm.R:100-102,133,219`: `gdm` keeps
     `survey_mean_lcu`, `pop_data_level` and `gd_type` (taken from the
     source file name).
   - pipdata `5b410d2`, `R/inv_dlw_load.R:176-179`: pipdata takes
     `gd_type` from a column of the downloaded file. Production takes it
     from `gdm`. Likely related to F16 (three Colombia GROUP files with no
     `gd_type`); not proven.
7. **Check 3, published means.** Temporary share attached by address
   with `connect_pip_share("wbgmsddg001.wb.ad.worldbank.org/povcalnet")`
   (`experiments/one-survey/local-root.R`) → mounted; folder
   `kilo_temp/release-run-20261207/`.
   - `compare-published-COL.R` (177 lines, changed 2026-12-11 10:37):
     published means from `fread(commandArgs()[[1]])` (`:57`), filtered to
     COL, national, income (`:58-62`); compared on `mean`, joined by
     `reporting_year` and `survey_acronym` (`:135-144`); file choice GPWG
     else HIST (`:55,88-94`); our mean read through the release record
     (`:107-114`); tolerance `1e-4` (`:53`). The list of rows comes from
     the published file, not from PFW, so a PFW survey that public PIP
     does not show would have no line.
   - `published-pip-COL-20261209.csv`: 27 lines (header and 26 rows);
     columns are those of the public PIP service's survey-year output
     (`country_code … mean … estimate_type`). Saved 2026-12-09 "from the
     public PIP service", newest version `20260922_2021_01_02_PROD`
     (handoff `real-data-release-run-20261207-test/20261209T172821Z-d6-second-run`:176-180).
     The call that made it is not recorded: UNKNOWN.

### Evidence for Open items (proposals, not applied)

- Where the synthetic distribution is built (`SYSTEM_DESIGN.md:65`, stage
  table `:163-173` silent): production builds it in its own step, after
  loading the grouped file, with population, CPI and PPP as inputs
  (`pip_ingestion_pipeline` `38d066e`, `R/from_gd_2_synth.R:12-16,275-302`;
  `_targets.R:158-167`). If pipdata builds it in cleaning, the cleaning
  step of GROUP surveys gains these inputs; micro-data cleaning should not,
  or the GROUP rerun touches micro surveys (intent, "A wrong result").
  Proposal for the Plan, not applied.

## Gaps

- Plan is a draft: Q1-Q3, predictions E1-E3 and six dataset levels wait on Andres; verifiers not run; not approved.
- The fifth test country (missing CPI or PCE) is UNKNOWN until S3 runs. That CHN has only GROUP surveys and BGD 1995 is consumption-based is inferred, not checked.
- cg feedback from Andres: predictions were "completely unnecessary" for this plan; the plan playbook still requires the part (filled with "no expectation").
- Dataset shapes in the Plan are inferred from code, not checked against files.
- ClickUp comment and date reset not done yet (waits on approval or a block).
- Check 1 and check 2 are static reads of code, not runs. A dynamic call
  (for example through `do.call` with a name built at run time) would not
  be found; none was seen.
- Check 2: the stop inside the scope is read from code, not seen on real
  data. The 354-row count is from a note dated 2026-12-09.
- How `published-pip-COL-20261209.csv` was made (which call, which
  arguments) is UNKNOWN. A dated copy for all countries needs a recorded
  call.
- The production pipeline was read on GitHub at `38d066e`, not in a local
  checkout; whether that commit made the published release
  `20260922_2021_01_02_PROD` is UNKNOWN.
- Test countries not chosen yet (the Plan does it, with Andres).
- ClickUp not updated; subtask dates not changed; 2027-01-22 not assessed.
- The temporary share was attached on this Mac during the task
  (`/Volumes/povcalnet-2`); it stays attached.
