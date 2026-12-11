---
schema: pip-handoff-v2
project: pipsystem
task: m2-step06-format-validate
run: 20261126T143020Z-package-cells
status: partial
updated: 2026-11-26T14:30:20Z
owner: Step 06 package integration
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: 7de39d3d2e83f4bb5597a394aba64ac0cc2e9486
plan: .cg-docs/plans/2026-11-25-m2-step06-format-validate.md
next: Run the two revised cells once with approval; no real writes.
---

## Summary
Step 06 now uses the exported pipload Stata reader and pipdata GPWG rules, followed by the existing package's in-memory weight and welfare helpers.

## Changes
Updated only the active COL 2010 experiment and added this record. No package code changed.

## Checks run
Registered pipload checkout `feat/m2-stamp-adapter` clean at `4ef0d90a974cb6ff0725da69373bde421dd04ad5`; `R/OLD_pip_load_aux.R:330-350` implements `read_by_format()` for an exact `.dta` path. `Rscript -e` parsed both QMD cells, resolved their package functions, and verified `execute.eval` is false. No survey was reopened. For the previous independent check of pipdata's formatting helpers at `c70ae403acde648aff1a49d8d3178ca0202c6064`, see `../20261126T120528Z-col-format/handoff.md`.

## Gaps
The revised cells together: NOT RUN. Full clean-survey validation needs reporting and auxiliary metadata. No versioned write or readback was attempted.
