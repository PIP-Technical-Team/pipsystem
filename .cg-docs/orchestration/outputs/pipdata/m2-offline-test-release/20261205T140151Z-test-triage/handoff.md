---
schema: pip-handoff-v2
project: pipdata
task: m2-offline-test-release
run: 20261205T140151Z-test-triage
status: completed
updated: 2026-12-05T14:39:04Z
owner: test-triage
repo: /Users/acastanedaa/Developer/pip/pipdata
branch: fix/m2-cpi-admission-checkpoint
head: ca2e210faab2e578bc2bae244ff628a12f4355a9
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md
next: Root relocates the recipe helper and runs the installed acceptance checks.
---

# Phase 1 acceptance test triage

## Summary

Strengthened Phase 1 exact version and no-output checks in the two assigned acceptance files. Preserved prior working-tree edits and left the recipe helper in the test file for root integration (`helper-one-survey-upstream-acceptance.R:483-522`).

## Changes

- `tests/testthat/helper-one-survey-upstream-acceptance.R:436-480`: V2 compares all regular files in the isolated block by path, byte checksum and modification time, except the specific invalid raw artifact, acquisition inventory, validated inventory, and validation report. The exclusions name their current payloads and metadata files and their cataloged version filenames. For the three associated catalog files, compare the remaining catalog entries instead of dropping the alias directories. `piplog` is not excluded. Storage layout evidence: Stamp `R/utils.R:30-82`, `R/format_registry.R:376-395`, `R/version_store.R:100-112,774-808,1512-1565`; artifact names: `pipdata/R/pipdata_get_gmd.R:759-807`, `R/pipdata_validate_gmd.R:881-935,1399-1411,1473-1491`, and the synthetic writer at `helper-one-survey-upstream-acceptance.R:405-429`.
- `tests/testthat/test-one-survey-upstream-acceptance.R:337-406`: after the invalid-survey checks, save a different, newer synthetic metadata version with CPI 8. Require the latest pointer to reference it. The adjustment and fresh reader still use the original CPI 4. Compare clean, metadata and auxiliary store files before and after adjustment, and compare the manifest generation, filename, identifier and checksum with the child process (`helper-one-survey-upstream-acceptance.R:557-603`; production identity fields in `pipdata/R/dependency_manifest.R:17-42`).
- `tests/testthat/test-one-survey-upstream-acceptance.R:420-439,453-496`: require the complete two household/person pairs, the exact `welfare_2017` name and hand-calculated values 2 and 8 with weights 1 and 2. Expect a lowercase output filename on Windows (`stamp/R/aaa.R:154-183`). Keep exact input pins and reopened whole-file object hashes, and compare stored raw and clean hashes and five auxiliary consumed-value fingerprints against the producer receipts or literal fixture values (`pipdata/R/dependency_inputs.R:331-373,518-559`).
- No commits or source files changed by this worker. File content IDs at handoff: helper `24bdc87d7e060a74985ef09d383e1b84a45e2095`; test `6b0405257ddd4b46714c81367e1986bf770d1c80`.

## Checks run

Read-only `git rev-parse --show-toplevel --abbrev-ref HEAD`, `git rev-parse HEAD`, and `git status --short` confirmed checkout, branch, SHA, and dirty state. Hub HEAD is `db9f04a9d80d1064ebda227ddba64b174bcc75a6`.

`Rscript --vanilla -e 'invisible(lapply(commandArgs(TRUE), parse))'` against the two files and `git diff --check` restricted to the two files passed. No installed tests ran in this worker; the prior 65 assertions are not evidence for these edits.

Other code revisions read: Stamp `db1b29cd248a3a6cb737c71db176ae6bd76d2a1d` with existing uncommitted changes in `R/IO_core.R`, `R/execution_state.R`, `R/rebuild.R` and `tests/testthat/test-m2-rebuild.R`; pipload `4ef0d90a974cb6ff0725da69373bde421dd04ad5` clean; pipfun `7d534516a8c17c33d537681610eccd4c29211762` clean.

## Gaps

- Root runs the installed tests after integration. The Windows filename check is source-based and not executed here. No real or historical data, network, production or external tracker work was done. Any tracker update remains with root.
- The clean PFW record has an exact original producer pin and an independently compared whole-object hash after reopen. Its stored `content_hash` describes an enriched selected row, not the whole file (`pipdata/R/dependency_inputs.R:183-236,518-526`); this task does not assert that projection hash independently. Root has this gap via the coordination board.
- The before/after comparison detects durable changes to producer files and their catalogs within the selected stores. It is not a trace of transient file operations or a general confinement test.
