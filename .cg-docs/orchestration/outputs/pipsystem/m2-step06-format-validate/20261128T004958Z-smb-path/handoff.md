---
schema: pip-handoff-v2
project: pipsystem
task: m2-step06-format-validate
run: 20261128T004958Z-smb-path
status: completed
updated: 2026-11-28T00:53:27Z
owner: M2 share path setup
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: bb7c18023ddc0fca080d6bbe89c236fb27615f7f
plan: .cg-docs/plans/2026-11-25-m2-step06-format-validate.md
next: Verify the auxiliary versions for full Step 06 validation; the share address does not change version data.
---

# Use one SMB address for M2 storage

## Summary
The Mac configuration uses the full SMB address. The active shared setup and M2 Steps 05 and 06 use the same helper. macOS still supplies a filesystem path for the R packages. No code assumes a fixed macOS mount name.

## Changes
Updated the Git-ignored `.pip-local-root`, `experiments/one-survey/local-root.R`, the M2 index, Steps 05 and 06, and the pipeline overview. The helper uses the configured server and share, asks macOS to connect only if needed, and stops if it cannot identify one accessible connection to that share. The original survey remains in the share's `pipsystem` folder; the `20260401_TEST` catalog stays under the pipeline folder. No package code, shared store, or Git history changed.

## Checks run
- Git checkout and upstream both verified at the full SHA above.
- Fresh `Rscript --vanilla` sourced the helper and resolved the survey, pipeline, and TEST auxiliary folders through the existing SMB connection. No survey, auxiliary table, or catalog opened.
- An offline `Rscript --vanilla` test simulated an unrelated share, a successful connection to the exact configured share on a different path, and a failed connection. The helper selected only the requested share and stopped on failure.
- All R cells parsed in the three edited executable documents. Steps 05 and 06 still had `eval: false`, and the overview's shared setup cell retained its own `eval: false`.
- `git diff --check` passed. `git check-ignore .pip-local-root` confirmed the machine setting stays out of Git. The active `experiments/` search found no fixed old mount path or `PIP_SURVEY_ROOT` override.

## Gaps
An actual connection from a disconnected Mac was not tested; the existing connection was left alone. macOS may need sign-in. The recorded auxiliary version mismatch remains unresolved. No real-data cells, pipeline, shared initialization, save, or readback ran. The ClickUp task was read; a remote progress comment remains pending an approved comment budget.
