---
schema: pip-handoff-v2
project: pipdata
task: m2-offline-test-release
run: 20261204T171320Z-lease
status: completed
updated: 2026-12-04T17:22:13Z
owner: Repair offline lease check
repo: /Users/acastanedaa/Developer/pip/pipdata
branch: fix/m2-cpi-admission-checkpoint
head: ca2e210faab2e578bc2bae244ff628a12f4355a9
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md
next: Parent installs the integrated candidate and runs the manifest tests under the approved fresh macOS confinement.
---

# macOS offline lease recovery

## Summary

The [prior hub report](../../../../../work-reports/2026-12-04-m2-build-and-reopen-an-offline-test-release-3.md#L29) recorded 30 passing assertions and one error in the manifest test file. The existing test for a missing same-host owner stopped with `The same-host lease owner process is still alive.` The old non-Windows probe ignored the `FALSE` result from `tools::pskill()` and returned `TRUE`. On macOS a failed signal-zero check can also mean permission was denied. Treating every `FALSE` as a missing process could release a live writer's lock.

## Changes

- `R/dependency_manifest.R:121-146`: macOS uses `/bin/kill -0` under the C locale. Signal zero checks the process without sending a signal. Only exit status 1 with the exact missing-process diagnostic for the requested process ID permits recovery. Success blocks recovery as before. An invalid process ID, denied permission, failed launch, or unexpected response raises the existing owner-unknown condition. The caller's offline confirmation, host checks, and quarantine rename are unchanged (`:92-119`), as are the Windows and other Unix branches (`:148-165`).
- `tests/testthat/test-dependency-manifest.R:44-60`: added a macOS-only test that simulates permission denial, an empty failed result, and a missing-process message for the wrong process. It also checks a missing process ID. The original failing case (`:31-42`) and existing live-owner cases (`:19-29,62-72`) are unchanged.
- Preserved the retained receipt changes in these files and made no other package edits. No staging, commits, network calls, live data, real lock operations, ClickUp or roadmap updates, or design decisions.

## Checks run

- `git rev-parse --show-toplevel --abbrev-ref HEAD` and `git rev-parse HEAD` matched the registered checkout, branch and SHA above. The hub SHA was `db9f04a9d80d1064ebda227ddba64b174bcc75a6`.
- Inspected `git status --short` and `git diff --no-ext-diff -- R/dependency_manifest.R tests/testthat/test-dependency-manifest.R` before and after. Only the macOS probe and one lease test are new. Scoped `git diff --check` exited 0.
- `man 2 kill` documents the difference between a missing process and a permission error. Read-only `otool -tV /bin/kill` inspection found the local executable's `kill(2)` failure calls `warn("%s", pid)` and returns status 1. No signal probe or R command was executed by this worker.
- Final `git hash-object` results: `R/dependency_manifest.R` `0aeff3db8158e4cae5e9f19cdee5b0ca1cc4cbb4`; `tests/testthat/test-dependency-manifest.R` `7377e67248cd612478c18af9b54a961d21f082f3`.

## Gaps

- Candidate tests are NOT RUN by this worker. The parent owns the fresh installed check on approved `kilo_temp` storage, with write confinement and network denied. It must confirm macOS gives R the expected status and diagnostic under that confinement and that the full manifest file passes.
- Non-macOS behavior was not changed or verified in this task. This handoff does not establish production lock safety or completion of any release phase.
