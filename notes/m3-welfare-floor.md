# M3 welfare floor | Step 02 decision sheet

The floor raises low daily welfare (income or consumption) to a minimum.
Andres approved keeping R032–R037 on December 18, 2026. [Delivery
plan, step 02](../DELIVERY_PLAN.md#survey-results-and-reruns)

## What the old pipeline did

The methods table records revision `38d066e42b5b913b520c7d533d10ff63006030b6`.
The floor amounts are in dollars per day in the named purchasing power parity
(PPP) round, the year of the international price comparison. [Methods table,
lines 3–5 and 40–45](old-pipeline-methods.md)

| Rule | Old behavior | Old source at that revision |
| --- | --- | --- |
| R032 | Set the 2021 PPP floor to 0.28. | `R/process_svy_data_to_cache.R:173–174` |
| R033 | Set the 2017 PPP floor to 0.25. | `R/process_svy_data_to_cache.R:175–176` |
| R034 | Set the 2011 PPP floor to 0.22. This round is outside the two current release options. | `R/process_svy_data_to_cache.R:177–178` |
| R035 | Use zero for other numeric PPP years. This raises negative welfare to zero. | `R/process_svy_data_to_cache.R:180` |
| R036 | Multiply the floor by PPP and by the consumer price index (CPI) factor to express it in local currency per day. | `R/process_svy_data_to_cache.R:186` and `R/from_gd_2_synth.R:292` |
| R037 | Replace welfare at or below the local floor with the floor, then divide by the price factor to get daily PPP welfare. The old grouped route also did this after reconstructing observations. | `R/process_svy_data_to_cache.R:188–200` and `R/from_gd_2_synth.R:275–303` |

## Decision for survey estimates

In stage 4, for each observation and round, multiply that round's minimum
by its own PPP × CPI factor. Raise daily welfare in local currency to at
least this amount, then convert to PPP. Start each round from the original
local amount. Use 0.28 for 2021, 0.25 for 2017, 0.22 for 2011 and zero for
every other numeric round. Check that the price inputs exist and are positive
before applying the rule. Keep the original stage 3 values unchanged.

This applies to households and to reconstructed grouped observations before
stage 5 calculates means. Current comparisons cover 2017 and 2021. Separate
rules for missing countries and common years remain open.
[Design, sections 3–5](../SYSTEM_DESIGN.md#5-stages) ·
[Methods table, R032–R037, R205 and R227](old-pipeline-methods.md)

**Which mean to compare.** For households, each observation contributes in
proportion to its survey weight, the amount of population it represents. For
grouped surveys, the supplied mean describes the grouped input. Flooring the
observations reconstructed from those groups can raise their average above
the supplied mean even when the averages matched before flooring. Keep both
means visible in the check. The old table records a supplied-mean route and a
reconstruction route. [System design, lines 60–66](../SYSTEM_DESIGN.md#31-microdata-from-dlw)
[Methods table, R047, R055–R056 and R062–R066](old-pipeline-methods.md)

## Check on made-up numbers and old results

Two equally weighted observations have daily welfare of 0.20 and 0.92 in
local currency. With PPP × CPI equal to 2, they become 0.10 and 0.46 in 2021
PPP. Their average is 0.28. The local floor is 0.28 × 2 = 0.56. Applying it
raises one observation, so the PPP values become 0.28 and 0.46 and average
0.37. The increase is 0.09. If 0.28 were the supplied grouped mean, a floor
applied to that one number would leave it at 0.28. The example uses
[R032 and R036–R037 in the methods table, lines 40–45](old-pipeline-methods.md).

## December 18 evidence

The [aggregate check](../.cg-docs/orchestration/outputs/pipsystem/survey-list-from-pfw/20261218T160608Z-coordinator/survey-counts.R)
uses the September 22, 2026 production references for 2017 and 2021 PPP,
both 01_02. It never runs the old pipeline or saves observations.

- **Historical inputs, lines 213–265.** The new calculation reproduced
  saved local thresholds, adjusted amounts and converted values within
  0.000000001 for all 76 pilot files in each round. For 46 household
  and seven grouped files, the mean also matched within 0.01%. For 23
  other grouped files, the reference is national and the observations
  are labelled rural or urban. No national mean was inferred.
- **Before and after, lines 267–310.** The historical files already
  contain many observations at the minimum. To isolate the effect, use
  the December 17 household inputs with the historical national prices,
  keeping weights and observations fixed. A match means the absolute
  relative difference from the historical mean is at most 0.01%.

| Round | Means within tolerance before | After | Surveys with an increase | Observations raised |
|---|---:|---:|---:|---:|
| 2017 | 40 of 46 | 46 of 46 | 34 | 91,649 |
| 2021 | 40 of 46 | 46 of 46 | 35 | 93,488 |

**Colombia, lines 312–332.** Before applying the 2021 floor the check
reproduced all 26 relative differences in the [December 10 report](../.cg-docs/orchestration/outputs/pipsystem/real-data-release-run-20261207-test/20261210T173111Z-colombia-49/handoff.md)
to six decimal places in percent. The six means outside tolerance were
1992, 1996, 1999, 2000, 2001 and 2020. Their shortfalls ranged from
0.0336% to 0.2006%. With the floor, all 26 differences were below
0.00000000001% in absolute value. This explains the previous pattern
under fixed prices. Confirm with a new pilot and dated public PIP data.

**Household sources.** The [label check](../.cg-docs/orchestration/outputs/pipsystem/scoped-mode/20261218T165640Z-coordinator/source-labels.R)
gave the same counts in both rounds. Removing the old `PC-` prefix
matched all 46 module labels (6 HIST, 13 BIN, 27 GPWG). The collection
labels still differ in every case. Both source version fields agree in
44 cases. Of the two remaining GPWG cases, one differs in both fields
and one differs in the secondary field only. Matching a mean alone
cannot establish that the same source was used.

The [source check](../.cg-docs/orchestration/outputs/pipsystem/m3-continue/20261218T204026Z-coordinator/checks.md#additional-source-checks)
located both versions for the two changed pairs. All four original
downloads passed their internal file checks but failed the standard
content check under R 4.6.2. Comparing their observations remains on hold.
The four failures are separate from the 21 older formatted examples.

**Missing prices.** In the [local tests](../.cg-docs/orchestration/outputs/pipsystem/scoped-mode/20261218T165640Z-coordinator/checks.md#price-inputs-and-survey-selection)
a survey with no year common to CPI and PPP stopped before saving.
A year with both inputs remained usable when a different year was absent.
Invalid prices stopped the affected survey. The next valid one reached
the save step. This check used made-up inputs and wrote no survey files.

## Gaps

Exact source equivalence remains unverified. The historical comparison
uses fixed prices and does not establish that a release will match.
The historical September release has no 2011 or other round to check.
Those two branches have made-up examples only. Grouped national aggregation,
which rounds a release must require and independent numerical review remain
open. The release package has not been installed or run with this change.
