# Survey coverage · December 18, 2026

[Delivery steps 01 and 04](../DELIVERY_PLAN.md#survey-results-and-reruns) ·
[Survey list from PFW](https://app.clickup.com/t/1gar0bknz57) ·
[End of run report](https://app.clickup.com/t/1gar0bknz5e)

The test release lists **2,542 distinct surveys in 172 countries**. The master
inventory has a calculator file entry for **2,305**. This is a check of lists
and saved versions. A file entry does not establish that an estimate exists.

## How to reproduce

From the project folder, run `Rscript --vanilla .cg-docs/orchestration/outputs/pipsystem/survey-list-from-pfw/20261218T160608Z-coordinator/survey-counts.R`.
The [read-only check](../.cg-docs/orchestration/outputs/pipsystem/survey-list-from-pfw/20261218T160608Z-coordinator/survey-counts.R) uses
the December 17 save list and the versions below. It checks their identity
before reporting aggregate counts. If a current version changes, recover
the specified version before comparing with these results.

| Input | Version | Evidence in the check |
|---|---|---|
| 20261207_TEST release record | `1bf08b2e775cc226` | Lines 35–44 |
| Price framework file (PFW), the release survey list | `3ef941f81aba888c` | Lines 39–65 |
| Master inventory | `dca85f79b5708bcd` | Lines 45–48 and 67–115 |
| Saved DatalibWeb survey listing | `e948c58a9a8d6dd1` | Lines 152 onward |

## Worldwide count

A survey is identified by country, year ID, survey acronym and welfare type.
All 2,542 rows in this saved PFW have the inclusion flag set. There were
no duplicate identities, incomplete comparison fields or competing surveys
for the same country, year ID and welfare type. Exclusions before this PFW
was saved cannot be measured from it. See [design sections 3 and 4](../SYSTEM_DESIGN.md#33-decisions-as-inputs).

| Inventory entries per survey | Surveys | Treatment |
|---|---:|---|
| One calculator file | 1,916 | Retain its identity. |
| Two calculator files | 389 | Prefer GPWG over BIN in 381 and over HIST in 4. In 4 more, PFW rules out GROUP and leaves HIST. |
| No calculator file | 237 | Keep in the denominator and report the reason. |
| **Total** | **2,542** | **One row per survey.** |

The resulting candidates are 1,748 GPWG, 110 HIST, 395 BIN and 52 GROUP.
No master file was outside PFW by survey identity. None of the 389 pairs
required a choice between HIST and BIN. That general decision remains
open. The [report](../tools/release-run/survey-status.R) keeps ambiguous
choices as NOT RUN. Table Maker files remain in the file details.

| Missing from master | Listed with compatible file type | No such match | Missing total |
|---|---:|---:|---:|
| Household | 104 | 12 | 116 |
| BIN | 2 | 3 | 5 |
| GROUP | 115 | 1 | 116 |
| **Total** | **221** | **16** | **237** |

The saved download list lacks welfare type. These matches use country,
year ID and acronym plus the expected file type. They are candidates.
Verify the welfare type, version, availability and validation separately.
All 16 without available matches have corresponding entries in the full
listing marked unavailable (12 GPWG, 3 BIN and 1 GROUP). The [December 7 download record](../.cg-docs/orchestration/outputs/pipsystem/m3-continue/20261218T204026Z-coordinator/checks.md#survey-availability)
shows that access was refused for all 16 across 15 countries. Ask the
data access owner to confirm current subscriptions before any download.
Do not substitute Table Maker. The other 221 have 259 possible saved
files. None matched this release’s four-country validation list.

## Four-country check

The December 17 save list matches 103 exact catalog versions across
Colombia, Japan, Bangladesh and China. There were 46 non-grouped
calculator files, 30 grouped files and 27 Table Maker files. All 76
calculator identities matched PFW, with no missing or extra selections.
The check also verified the contents of all 30 grouped files against their
recorded values (lines 117–150 of the check).

- Four grouped files have an urban label, consistent with the urban PFW
  setting. This answers the [earlier Colombia label question](../.cg-docs/orchestration/outputs/pipsystem/m3-mean-gap/20261217T150524Z-code/handoff.md#Gaps).
- Three have no explicit area label and PFW requests national results.
- For 23, PFW requests national results and the files have separate rural
  and urban areas. No national mean was calculated or assumed.

The [local record of the pilot](../.cg-docs/orchestration/outputs/pipsystem/m3-continue/20261218T204026Z-coordinator/checks.md#pilot-sources)
links all 103 original downloads to the checked files and all 103 cleaned
files to their saved versions. The shared master list has only 95 original
version pairs. Six GROUP files, one GPWG and one ALL lack both the original
version and its content check. No source fields were filled from another list.

## Saved comparison means

The September 22, 2026 production files for 2017 and 2021 PPP (both
01_02) each have 2,588 rows. For each round, all 2,542 PFW surveys match
one finite mean on survey identity, reporting year and reporting level.
This includes 168 grouped selections. No match was ambiguous. These
are saved historical references.

On December 18 the [public PIP values](https://api.worldbank.org/pip/v1/pip?country=all&year=all&version=20260922_2021_01_02_PROD&fill_gaps=false&format=csv)
for September 22, 2026, 2021 PPP, 01_02 gave exactly one match per
eligible survey. All 2,542 means agreed with the archived means within
0.01%. Another 46 public rows were outside the eligible list. The
[area check](../.cg-docs/orchestration/outputs/pipsystem/m3-continue/20261218T204026Z-coordinator/areas.R)
linked them to 23 grouped pilot surveys, one rural and one urban result
each. For both 2017 and 2021, all 46 historical area means agree with
the weighted observations for their own area within 0.01%. Neither
the extra rows nor their weights establish a national pooling rule. The
[report rehearsal](../.cg-docs/orchestration/outputs/pipsystem/m3-continue/20261218T204026Z-coordinator/worldwide.R)
counted 2,931 file or gap lines and 2,542 distinct results. All were
NOT RUN because the check used no new release estimates. The report
option `--public-pip` records the public version and retrieval date.

## Exact version checks

The [second check](../.cg-docs/orchestration/outputs/pipsystem/scoped-mode/20261218T165640Z-coordinator/checks.md)
retrieved all 103 pilot files by version. In the two newer stores the
contents of every calculator and Table Maker file matched the recorded
check. This confirms those formatted files are readable.

In the older store the 20 earlier versions and one current example also
opened. All 21 failed the content check. Reading the stored file directly
gave the same columns as reading through the package. A [diagnostic](../.cg-docs/orchestration/outputs/pipsystem/m3-continue/20261218T204026Z-coordinator/versions.R)
reproduced each recorded check using the R version and the way column
names were stored in that file. Neither detail alone was sufficient.
The files passed their internal checks. The standard check still fails. Do not treat these
files as verified or infer a failure rate for the rest of that store.

**December 21 update** ([evidence](../.cg-docs/orchestration/outputs/pipsystem/m3-continue/20261221T230229Z-coordinator/)).
Against the current master (`61e700ee7876337c`) the same 21 still fail, and
so do the 21 downloads they were built from. They belong to 16 countries
outside the pilot (AGO, ARE, ARM, BGR, CMR, CRI, DZA, GUY, IND, MDA, MDG,
MWI, RWA, SEN, TCD, ZMB) and none is on the test release's validation list.
Andres decided to leave them to the M3 expansion, which re-cleans every
country into the new stores. Until then, treat them as unverified.

The four Colombia raw downloads behind the two changed GPWG source versions
(2021 and 2022, old and current) were downloaded again. Each new version
passes the standard check and equals the previous one. Comparing the old
and current source versions: same number of rows; welfare and every other
numeric column hold the same values once sorted (only the row order
differs); two subnational ID columns were recoded, and four columns are
new while two were dropped. The source version change does not change
welfare values for these two surveys.

## Gaps

The master refers to 4,053 versions in the older store, including 20
earlier versions. The other 103 are in the two new stores. All 4,156
inventory entries match catalog versions, but reading every underlying
file was outside this check. Reading only the newest file would lose
the distinction for those 20 entries. Resolve the older content mismatch
before relying on those versions in a wider comparison.

The test release record still names 49 earlier clean files and 48 means.
It does not establish coverage of the new four-country pilot. Price
adjustment and comparison with public PIP remain separate steps.
