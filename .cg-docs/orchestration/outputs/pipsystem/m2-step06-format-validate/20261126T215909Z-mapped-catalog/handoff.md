---
schema: pip-handoff-v2
project: pipsystem
task: m2-step06-format-validate
run: 20261126T215909Z-mapped-catalog
status: completed
updated: 2026-11-26T21:59:09Z
owner: Step 06 catalog path check
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: 5c0e5a4271a53d3d02f17744d15b4305a52cf866
plan: .cg-docs/plans/2026-11-25-m2-step06-format-validate.md
next: Use the verified catalog when preparing the read-only full validation check.
---

## Summary
Corrected the earlier negative result: it was for the share root, not the mapped pipeline directory. The catalog under `PIP_ingestion_pipeline_v2/aux_repository/aux_data/20260401_TEST/.stamp/catalog.qs2` contains all six required entries.

## Changes
Recorded the mapped-path rule in `experiments/m2/index.qmd`. No changes to the survey, alias, catalog, or Step 06 executable cells.

## Checks run
`/sbin/mount -t smbfs` confirmed the user's SMB mapping. Directory checks found the catalog and all six artifact directories at the user-supplied pipeline root. A fresh `Rscript` used `qs2::qs_read` on the catalog only, matched each artifact's latest version to exactly one version record and checked that its recorded content hash was nonempty. Catalog versions: PFW `5a1af0d6edf7d639`; CPI `02e66e507fb7946a`; PPP `13aa439a44297b23`; POP `44be5f221cdbd223`; GDP `9927e67693c42f7c`; PCE `6fde46585a733db2`.

## Gaps
The standalone path-map document was not located in the hub. Catalog entries are not proof that the six objects can be loaded or that their contents match their hashes. No payload or survey reads. Full Step 06 validation, saving and readback remain unverified. `git status --short --branch` showed local `main` tracking `origin/main`, not the older migration upstream; no branch or upstream change was made and no Step 06 execution resumed.
