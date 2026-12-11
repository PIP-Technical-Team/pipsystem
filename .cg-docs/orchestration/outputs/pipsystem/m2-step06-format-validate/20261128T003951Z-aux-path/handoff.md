---
schema: pip-handoff-v2
project: pipsystem
task: m2-step06-format-validate
run: 20261128T003951Z-aux-path
status: completed
updated: 2026-11-28T00:42:13Z
owner: Step 06 path setup
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: bb7c18023ddc0fca080d6bbe89c236fb27615f7f
plan: .cg-docs/plans/2026-11-25-m2-step06-format-validate.md
next: Use the configured path for the next approved Step 06 input check; the recorded version issue is unresolved.
---

# Configure the Mac auxiliary path

## Summary
Set the confirmed full pipeline folder in the checkout-local `.pip-local-root`.

## Changes
Added the local path setting and the path reader already referenced by the pipeline overview. Step 06 reads the same setting and displays the derived TEST auxiliary folder. M2 and the pipeline overview describe this configuration.

## Checks run
Git identified local main and its upstream at the same commit. The user-specified release directory was readable and contained the six table folders. In fresh R, `PIP_ROOT_DIR` was unset, so existing `pipfun` selected `/PIP_ingestion_pipeline_v2`, not the mapped path.

`pipfun` at `7d534516a8c17c33d537681610eccd4c29211762`, clean source: `R/zzz.R:13-14` defines the default; `R/working_release.R:128-148,216-225` builds release folders and can write to disk. `pipload` at `4ef0d90a974cb6ff0725da69373bde421dd04ad5`: `R/load_aux_data.R:29-38,64-82` reads the active release's folder rather than setting its own base path.

- Fresh `Rscript --vanilla`: sourced `experiments/one-survey/local-root.R`, resolved the exact mounted pipeline folder, verified the derived `aux_repository/aux_data/20260401_TEST` is readable, and checked that `pipfun` keeps the explicitly set `pipfun.main_dir` on load. No table or catalog payload was opened.
- Separate scratch-directory `Rscript --vanilla` verified that `read_pip_main()` rejects a missing settings file, a relative path, and a missing folder, and accepts a readable absolute folder. A parse-only check passed all four Step 06 cells and confirmed `eval: false` remains. `git check-ignore .pip-local-root` and `git diff --check` passed.

## Gaps
Path configuration does not repair the version catalog or accept an auxiliary file. No survey read, clean validation, setup of the shared working release, or catalog change. ClickUp progress update pending an approved host comment budget.
