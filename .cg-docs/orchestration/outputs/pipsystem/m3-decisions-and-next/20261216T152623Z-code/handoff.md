---
schema: pip-handoff-v2
project: pipsystem
task: m3-decisions-and-next
run: 20261216T152623Z-code
status: completed
updated: 2026-12-16T17:45:00Z
owner: Claude Code (record of Andres's decisions; one read-only test)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 0a8e834bbcf8d2f4062b6f8607f063a5b0c7b916
next: Andres sets up Syndesmos in pipsystem; then a new session runs the process reset (task process-reset); then the order below
---

# Andres's decisions of 2026-12-16, and the mean gap

## Decisions (Andres, this conversation)

- Diagram page accepted (https://claude.ai/artifact/1WK7BCrDr6GhaoqGANiCKo).
- **Approved:** PFW `use_groupdata` decides whether a GROUP file is used (production rule, `pip_ingestion_pipeline` master `38d066e42b5b913b520c7d533d10ff63006030b6` `R/from_gd_2_synth.R:52`). Not implemented yet.
- **Approved:** delete the CHN/IDN/IND line in pipaux `R/aux_gdm.R:120-121` (at `aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4`). Not done yet; pipaux branch and commit not chosen.
- **Bottom floor:** a fixed value per PPP round is correct and must stay (it keeps the prosperity gap consistent); it applies to all distributions. Not implemented; where it runs (clean or deflation) is open.
- Rule: no exceptions by country, country-year or survey; decisions come from data and conditions. Methodological constants (such as the floor by PPP round) are acceptable.
- Open question from Andres: make the old pipeline repo available in the workspace (recommendation in the reply: yes, read-only, used through a methods harvest).
- The mean gap is critical and must be solved.

## Order agreed (Andres, 2026-12-16)

1. Andres sets up Syndesmos (function-interaction map) in pipsystem.
2. Process reset, new session: how we plan, check, record and approve; how Syndesmos is used; whether it replaces `tools/pkgmap`.
3. The two approved changes above.
4. Mean gap: measure the gap under each Lorenz model for every GROUP area (read-only), explain it, decide a wbpip fix with Andres.
5. Methods harvest from the old pipeline, then the bottom floor by PPP round.
6. Later tidying: one module-to-folder table (now in 3 places), `gdm` mean in daily units, match `gdm` by survey ID.

Old pipeline: Andres cloned it at `/Users/acastanedaa/Developer/pip/pip_ingestion_pipeline` (`git rev-parse HEAD` → `38d066e42b5b913b520c7d533d10ff63006030b6`, branch master, `git status --short` empty). Not in `tools/pipsys/packages.csv`, so read-only by the Git scope rule. It is a {targets} pipeline set for Windows; not to be run. Its outputs on the share can be read for comparison.

## Syndesmos (installed by Andres, 2026-12-16)

- Andres asked for a rule: agents use the map to understand code and refresh it after code changes. Done in `AGENTS.md` "Read first" item 4 (replaces the pkgmap item; pkgmap kept for release versions). Not committed.
- Checks: `syndesmos 0.2.0`; `workspaces` → one map `pip`, 15 folders incl. pipsystem and pip_ingestion_pipeline; `refresh` → 0 changes, under 1 s; `callers pd_dlw_clean` → 2; `callers pip_write` → 11 (cross-package `::` linked); `impact pd_dlw_clean --depth 3` → 5, exit 0.
- Gap 1: `pkg:::name` calls are not linked. `callers sd_create_synth_vector` → 0, though `callees from_gd_2_synth` lists it (pip_ingestion_pipeline `R/from_gd_2_synth.R:275`); same for `wbpip:::md_clean_data` (pipdata `R/pd_wbpip_clean.R:42`).
- Gap 2: the map shows each folder's checked-out branch. pipdata is on `fix/m2-cpi-admission-checkpoint`, so the M3 code (worktree `/Users/acastanedaa/temp/pipdata-m3-save-by-purpose`) is not mapped: `callers pd_fill_gd_type` → unknown.

## Mean gap: read-only test

`Rscript --no-init-file scratchpad/gap.R` → exit 0. wbpip in the release library 0.1.6 `fd2c687ed527ebe33d0a7addf9859f72f71ff39f`; read at `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` `R/sd_create_synth_vector.R`: incomes = mean × slope of the fitted Lorenz curve at 100,000 evenly spaced points.

| File | Model chosen | Gap, chosen (quadratic) | Gap, beta forced |
|---|---|---|---|
| COL 1980 | quadratic | -8.986% | -0.742% |
| COL 1989 | quadratic | -1.588% | -0.388% |

pipdata's call equals production's (identical synthetic means, handoff `m3-production-mean-check`). The gap is in how wbpip draws incomes from the quadratic fit, not in how pipdata calls it. CHN 1990 and 1993 rural not yet tested by model.

## Gaps

- Why the quadratic draw misses the mean (end points of the fit, or the steep top) is not yet shown.
- Whether production's estimates use the synthetic data or the Lorenz parameters directly for these surveys is UNKNOWN.
- No code changed in this run.
