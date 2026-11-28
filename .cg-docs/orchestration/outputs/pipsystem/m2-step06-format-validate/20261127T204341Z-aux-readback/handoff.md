---
schema: pip-handoff-v2
project: pipsystem
task: m2-step06-format-validate
run: 20261127T204341Z-aux-readback
status: blocked
updated: 2026-11-27T20:48:48Z
owner: Step 06 auxiliary readback
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: bb7c18023ddc0fca080d6bbe89c236fb27615f7f
plan: .cg-docs/plans/2026-11-25-m2-step06-format-validate.md
next: Obtain approval for isolated preparation of verifiable TEST inputs from approved sources; no shared catalog update.
---

## Summary
The mapped `20260401_TEST` store is reachable, but none of the six current catalog versions can be read. Previously identified retained versions open, but their content fingerprints do not match in the Mac runtime. No survey run or shared writes.

## Changes
This run record, a static result note in the Step 06 QMD, and a locally excluded glossary. No executable cell, package, Git history, or shared-store change.

## Checks run
Git verified local main and origin/main at the same SHA and the umbrella Plan blob `585a92a14760ca41062031c4af84108b6ddb1204`. Source checkouts clean: `pipdata` c70ae403acde648aff1a49d8d3178ca0202c6064, `pipload` 4ef0d90a974cb6ff0725da69373bde421dd04ad5, `stamp` db1b29cd248a3a6cb737c71db176ae6bd76d2a1d. `pipfun` source HEAD 7d534516a8c17c33d537681610eccd4c29211762. The mapped TEST catalog is reachable.

- Fresh `Rscript --vanilla` with the private library: registered `step06_aux` in process memory only via `stamp:::.st_alias_register()` (`stamp/R/aaa.R:61-67`). For each exact current version from the mapped-catalog handoff, `pipload::pip_read()` returned `No version files found`. `file.exists()` confirmed that all six `versions/<id>/artifact` files are absent. The read failure alone does not establish why package lookup fails; `stamp/R/version_store.R:22-24,229-241` derives catalog lookup IDs from paths.
- `stamp::st_load_version()` opened each exact retained version from the Nov 17 ranking. `stamp::st_hash_obj()` differed from the saved content hash for all six. Catalog and version-sidecar content hashes agreed; none of the sidecars recorded a file-byte hash. The Mac used R 4.6.2; prior Windows verification used R 4.5.2. As a diagnostic only, replacing the R version field in the in-memory serialization did not reproduce any saved hash. The mismatch is not proof of file corruption.

| Input | Absent current version | Retained version read, not accepted on Mac |
|---|---|---|
| PFW | 5a1af0d6edf7d639 | dbd2ccf63260991d |
| CPI | 02e66e507fb7946a | ae38185bd7ff383c |
| PPP | 13aa439a44297b23 | c16e62d94f46e1bc |
| POP | 44be5f221cdbd223 | c059b971f5fc70cc |
| GDP | 9927e67693c42f7c | 062e2d30b15b4661 |
| PCE | 6fde46585a733db2 | 4d57e305a0e3c86e |

## Gaps
Full clean validation, clean save and exact-version readback have not run on COL 2010. No substitute release, alternate mount, or fingerprint override used. Earlier Windows candidate checks passed (`../../retained-candidate-validation/20261117T192911Z-clean-context/handoff.md:120-146`, relative to the pipsystem outputs directory), but the later shared repair dry-run refused all six (`../../qmd-reconciliation-eligibility/20261119T162506Z-pin-diagnosis/handoff.md:18-30,108-118`, same base). The cause of the Mac mismatch and the availability of trusted recovery files remain unverified. Do not rerun the same repair or modify the catalog to bypass the checks. No remote task update attempted without an explicit host write budget.
