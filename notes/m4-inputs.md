# M4 inputs for common years and countries with missing data

This note supports [delivery step A1](../DELIVERY_PLAN.md#common-years-and-missing-countries)
in revision 1. Rule IDs below point to the file and line in the
[old methods table](old-pipeline-methods.md), which records the old pipeline
revision `38d066e42b5b913b520c7d533d10ff63006030b6`. The table records code
evidence. Which records and numbers it affected is **UNKNOWN**. Method
owners are proposed and keep or drop marks still need review.
[Old methods table, lines 3–5 and 255–260](old-pipeline-methods.md#L3)

## Common-year estimates, Open item 7

A common-year estimate, or lineup, moves a survey's welfare figures to a
target calendar year. The new design requires national results and lets the
set of available surveys change which ones are chosen.
[Design, lines 192–194 and 204](../SYSTEM_DESIGN.md#L192)

| Old inputs | How they affect results |
|---|---|
| PPP round, auxiliary versions and year limits | The old revision uses 2017 and 2021 PPP, the development branch of the auxiliary inputs and a `00` version request. It limits country years to 2025 and aggregate and lineup years to 2026. These settings limit which inputs and target years the old results can contain. R001–R012, R113, R221. |
| Price framework file (PFW), survey inventory, prices and grouped inputs | The PFW match supplies survey inclusion, reporting year and settings. The old route uses files for the poverty calculator, with a separate route for grouped files requested in PFW. Grouped points, their means and population produce individual-style welfare records. CPI, the consumer price index, matches by country, survey date, survey acronym and level. PPP, the conversion for comparing buying power across countries, matches by country and level. Both affect survey means and welfare in PPP. R009–R012, R015–R021, R029–R037, R041–R047, R053–R056, R068, R076–R078, R102–R105. |
| Available survey means and distributions, welfare type, dates, geography, target years | The old code starts with matched means, keeps the first welfare type after sorting within each country and reporting year, and filters single and multiple reporting levels differently. It gives exact survey dates priority. Between surveys it takes the nearest survey on either side within welfare type. Outside the survey range it takes the closest date across types. Further rules resolve two to four candidates and can favor consumption. R081–R092, R102–R108, R113–R120, R221–R223. |
| GDP, private consumption expenditure (PCE) and historical income group | GDP measures output. The old code matches GDP and PCE by country, geographic level and year, attaches income group by country and year, and builds an index that tracks growth over time. It uses GDP in low and lower-middle income groups and PCE in the other groups when both are available. If one series is missing, it uses the other. It applies 70% of growth to consumption welfare and 100% to income welfare. A fractional survey date uses a weighted average of the two adjacent index values. The index helps determine the predicted mean and the factor that shifts the welfare distribution. R093–R101, R109–R112, R122–R125, R217–R220. |
| Survey-year gaps, population for the target year, and survey welfare and weights | A selected pair can be interpolated in the growth index if the target index lies strictly between the survey indices and moves in the same direction as welfare. Otherwise the index ratio scales the predicted mean where needed. The distribution uses a multiplier from the predicted mean or the index ratio, with one as the default. The old code weights two surveys by closeness to the target date and assigns the target population across them by reporting level. After adjusting welfare and reapplying the PPP floor, it computes statistics, then uses 20,000 welfare points per reporting level to save the distribution. The floor raises welfare below the minimum. R121–R128, R217–R236. |
| Available survey dates, population, country region, Africa split, historical income group, and an existing withholding list | These feed survey coverage, the population share with a qualifying survey. The old code tests whether a survey is within three years, with a common break at 2019.5. Coverage below 50% affects which regional and world results are withheld. This is a separate output branch in the evidence. Its use to select missing-country rows is **UNKNOWN**. The old code takes region from the country list. A new release must follow PFW if those values differ. R155–R185, R194–R199. [Design, line 127](../SYSTEM_DESIGN.md#L127). |

## Countries with missing data, Open item 8

| Old inputs | How they affect results |
|---|---|
| Missing-data rows with country, year, reporting population and welfare type | The old code selects a country's own rows and initially assigns its population equally across 10,000 welfare points at the national level. Welfare type is attached to the statistics by country and year. How a country-year enters the missing-data list is **UNKNOWN** from the table. R195–R201, R206, R213. |
| Coefficients, the numbers used to estimate welfare, from the `main` version of the auxiliary series | The old code chooses the PPP round and matches coefficients by country and year. It skips an absent match and errors on duplicates, with processing continuing at the next country. It uses the second pair of coefficients if the first intercept is missing. The intercept and slope turn each probability into a welfare value, which is then subject to the PPP floor. Which countries or series were used to produce the coefficients is **UNKNOWN**. R032–R035, R194–R205. |
| Matching population and the two sets of estimated statistics | The old code computes missing-country statistics before rescaling the saved distribution weights to the population table where needed. Both distribution routes produce running totals of weights and welfare measures. The output joins the welfare labels to the survey-based statistics, then appends the missing-country statistics. R207–R213, R237–R245. |

## Country exceptions recorded in the old table

| Rule and old source | Effect to compare if removed |
|---|---|
| R157, `_targets.R:304` and `R/db_create_coverage_table.R:72–81` | Argentina and China used nonnational populations for coverage. Compare their population shares and any affected regional or world coverage and withheld results. |
| R226, `R/lineup_estimate.R:39,120–138` | Argentina's combined lineup weights were scaled to the first national population row, with an error if it was absent. Compare the combined weight total, mean and affected output statistics. |

Both start at **drop**. The longer default list in the coverage helper is
overridden. The grouped mean helper naming China, Indonesia and India has no
active caller in the reviewed evidence. The new design requires survey
decisions to follow PFW and forbids named country exceptions in code.
[Methods table, lines 165, 234 and 259](old-pipeline-methods.md#L255)
and [design, lines 118–135](../SYSTEM_DESIGN.md#L118).

## Open questions and next checks

The following are proposals for review. The work to compare numbers remains
pending. [Delivery steps A2–A7](../DELIVERY_PLAN.md#common-years-and-missing-countries)
and [design Open items, lines 373–383](../SYSTEM_DESIGN.md#L373).

| Step and owner | Gap and check |
|---|---|
| A2, Andres with `pipdata` | **Open 11.** The table shows old `targets` code, the tool that runs named steps, choosing inputs and years, directing both calculation routes and combining outputs. Use these boundaries to review what must be covered by `pipdata` coordination and `stamp` rebuild decisions. Full replacement is still Open. The complete list of live steps and exact inputs, saved versions and output files remains **UNKNOWN** from the table. R001–R015, R194–R198, R214–R223, R243–R245. [Design, lines 188, 206–214, 347 and 377](../SYSTEM_DESIGN.md#L347). |
| A3 and A4, `pipster`, `pipdata` and `stamp` | **Open 7.** Confirm the exact input versions, year ranges, rules for competing surveys and how comparability limits eligible pairs. R079–R080 show comparability grouping, while R114–R120 describe date and type choices. Use approved rules to check an exact survey year, a year between surveys and one after the last survey. Compare selected surveys, predicted mean and total weight. Add a survey and check which target years change and that an unrelated country's result is reused. R004–R006, R102–R128, R217–R225. |
| A5 and A6, `pipster`, `pipdata` and `stamp` | **Open 8.** Identify how missing rows and coefficients are built, including contributing countries, exact versions and how survey-based results and missing rows are reconciled. Compare one national example's mean, welfare distribution summaries and population total. Once the upstream contributors are known, change one contributor and verify which estimates must rerun and which can be reused. R194–R213, R245. |
| A7, PIP team | Confirm the exact reference release and available old aggregate outputs. Compare kept rules with those saved outputs and show the effects of dropping the two named exceptions. Record discrepancies and affected scopes. The old table calls out unverified package defaults, including the direction test, distribution statistics and weighted welfare points. [Methods table, lines 255–260 and 266–294](old-pipeline-methods.md#L255). |
