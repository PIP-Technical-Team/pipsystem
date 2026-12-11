---
schema: pip-handoff-v2
project: pipload
task: m2-offline-test-release
run: 20261203T235626Z-reader
status: no-change
updated: 2026-12-04T00:05:50Z
owner: goal-root (recorded for read-only explore worker)
repo: /Users/acastanedaa/Developer/pip/pipload
branch: feat/m2-stamp-adapter
head: 4ef0d90a974cb6ff0725da69373bde421dd04ad5
plan: .cg-docs/plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md
next: Run the existing exact-read tests after the approved offline R library is ready.
---

# Exact release reader source check

## Summary

The worker chose to separate exact artifact readback from named-release readback. The root confirmed `R/pip_read-write.R:63-135` forwards exact artifact versions to Stamp and `R/load_pip_data.R:283-313` reads an inventory in the configured working release. The worker found no name-only reader in the inspected public path.

## Changes

None. The root wrote this record because the read-only worker could not write files.

## Checks run

The root confirmed the branch, full revision and clean Git state before and after work. Exact adapter tests (`tests/testthat/test-m2-adapter-contracts.R:250-418`) and named release acceptance: NOT RUN. Missing offline imports prevented running the adapter tests.

## Gaps

The source check does not prove release reopening, rejection of a missing pinned member, or zero calculation calls.
