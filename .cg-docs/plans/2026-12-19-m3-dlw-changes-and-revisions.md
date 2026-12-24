---
type: plan
title: "M3: DLW changes and the revision manifest (07–08)"
date: 2026-12-19
status: active
---

# M3 · DLW changes and the revision manifest (07–08)

Revision 1 · December 19, 2026 · **Approved by Andres on December 21, 2026: all five recommendations** ·
[Delivery plan](../../DELIVERY_PLAN.md) revision 1, steps 07 and 08 ·
Evidence: [gap study](../orchestration/outputs/pipsystem/m3-continue/20261220T020700Z-coordinator/checks.md#07-08-gap-study),
pipdata `97507a8a469457147d1fc98964dab15b3f6fea6e`, stamp `a9413131b4ef0302ff3ab7b4803f98ed9249af35`.

Rules: smallest version that works end to end; a safeguard only against
near-irreversible harm; one change and one check per step; installed
tools; one writer per file. Package work in pipdata only, on invented
fixtures. No live DLW, shared run or push without its own approval.

## What exists

- A download is chosen when its file name is new or its checksum changed
  (pipdata R/pipdata_dlw_compare.R:236–275). DLW gives no checksum for some
  files; those are matched by name only (:141–144), so a same-name
  correction without a checksum is not seen. Seven modules are known,
  five are downloaded (:1–8).
- A failed download is saved as `data_available = "No"` and is retried on
  the next run by default (R/pipdata_get_gmd.R:1440–1466; selection :236–275).
- stamp keeps every version by default (`retain_versions = Inf`,
  stamp R/aaa.R:208); pruning runs only when configured.
- Nothing records "needs revision" (`grep -rn revision R tests` → none),
  which SYSTEM_DESIGN.md:235 (Decided) requires.

## Decisions for Andres

| # | Question | Recommended | Other option |
|---|---|---|---|
| 1 | Where the revision mark lives | **A new value `Revision` with a reason, in the existing acquisition inventory.** It is already saved and read by selection. | A separate table saved through stamp. Cleaner, but one more file to read everywhere. |
| 2 | What counts as "needs revision" | **The file arrived but fails a content check before saving** (not a table, required columns missing, checksum differs where DLW gives one). Connection errors stay `No` and retry. | Treat every failed download as needing revision. Simpler, but blocks surveys for network blips. |
| 3 | How a mark is cleared | **Only by a new DLW file name or checksum** (a new key is selected again). | Also allow a person to clear it. More flexible; needs a record of who cleared it. |
| 4 | Modules covered by 07 | **The five downloaded modules.** | All seven. |
| 5 | Same-name corrections without a checksum | **Record as a known gap for now.** | Compare another DLW field (whether one exists is UNKNOWN). |

## Steps once approved

1. 07: label each catalog row new, corrected or unchanged in the selection
   result. Check: a test with invented catalogs for each label.
2. 07: save a same-name correction twice in a temporary stamp store.
   Check: both versions read back.
3. 08: the download worker returns `Revision` and a reason when a content
   check fails before saving. Check: a test for each failure kind.
4. 08: selection and validation skip `Revision` keys; a new key is selected.
   Check: blocked across two runs, a valid sibling advances, a new checksum
   reopens.

R = 2 (it decides which surveys proceed): fresh review by the other
provider before commit. Existing numerical and exact-version tests stay.

## Gaps

- Open, SYSTEM_DESIGN.md:288: how history is protected from pruning, and
  the deployed stamp retention setting (UNKNOWN). Not changed by this plan.
- Whether DLW checks files itself is UNKNOWN.
- Found while building (December 21): the third content check of decision 2,
  "checksum differs where DLW gives one", cannot run in pipdata. dlw
  `5315636` reads the downloaded file into a table and deletes the raw file
  (dlw R/dlw_get_data.R, `dlw_download`), so pipdata never sees the bytes
  DLW's checksum describes. dlw is read-only here. Built: the other two
  checks. Proposal for later: dlw returns the file's checksum with the table.
- Later (kept by Andres on December 21, 2026, after the fresh review): a
  Revision file whose DLW checksum is empty stays blocked forever if DLW
  fixes it under the same name, since decisions 3 and 5 together retry only
  on a new name or checksum. Not changed now.
