---
type: intent
schema: 2
title: "M3 Widen to all surveys: what comes first"
date: 2026-12-11
status: decided
approval: .cg-docs/approvals/2026-12-11-m3-widen-to-all-surveys-what-comes-first.c60be0a2b87cf8e3.1.json
---

# M3 Widen to all surveys: what comes first

The human confirms this intent as it reads below. `cg.py approve` records their reply against this text, so a later change to it needs a new yes.

## Goal

M3 starts with one piece of work: a saved mean, in 2021 PPP, for every
survey of the test release, compared with the mean public PIP shows. It
reuses the chain that works for Colombia today (download, check, clean,
price-adjust, mean, release record). The readers of this intent are Andres
and the session that writes the M3 Plan.

The first piece goes in this order:

1. **Micro data, test countries.** About five countries, run from the Mac.
2. **Micro data, all countries, on the Windows server.** The server has a
   direct connection to the drives and does not stop. Downloads stay on the
   Mac, because the server cannot reach datalibweb yet. This step also shows
   that the chain works on Windows.
3. **GROUP files, without holding back steps 1 and 2.** Cleaning turns the
   different types of grouped data into one type. Then the synthetic data
   are built: a synthetic welfare distribution from the parametrized Lorenz
   curve, with the method that exists in wbpip. After that a GROUP survey
   goes through the same chain as micro data. A rerun adds the GROUP
   surveys, and it should touch only them.

The first piece is finished when every survey PFW lists has PASS, FAIL or
NOT RUN with its reason, and the share of FAIL is reported. It does not
wait until every FAIL is explained.

After the first piece, in this order:

2. Numbers: explain the FAILs (Colombia's 6 years included) and build the
   module selection table.
3. Reruns: show on real data, at scale, that a change reruns only what uses
   it, and decide row-level change detection (M1 R1) with that evidence.
   This closes M1.
4. Estimates: median, Gini, deciles.
5. Last: legacy auxiliary repositories, the ALL module for Table Maker,
   parallel workers, plan-only mode as a public function.

## Out of scope

For the first piece:

- A national number built from separate urban and rural grouped files.
- Median, Gini, deciles and any estimate other than the mean.
- The cause of any FAIL, Colombia's 6 years included. FAILs are listed.
- The module selection table and the HIST against BIN rule.
- The ALL module for Table Maker (stage 9).
- Parallel workers.
- datalibweb on the Windows server, and downloading from Windows.
- New auxiliary work: the 25 saved datasets are used as they are; legacy
  repositories are not touched.
- Any change to `SYSTEM_DESIGN.md`, the row-level decision included.
- Moving the synthetic-data method from wbpip to pipster.
- Lineups, the release folder, the API, and anything that leaves the team.

For this brainstorm: no code, no data, no run; `compound-gpid.md`,
`roadmap.json` and `SYSTEM_DESIGN.md` are not edited.

## A wrong result

A FAIL is not a wrong result. FAILs are expected (Colombia: 6 of 26 years)
and may also come from a survey version newer than the one public PIP used.
A wrong result is one of these:

- A mean more than 0.01% away from published PIP that is reported as PASS,
  or a tolerance loosened, or rows dropped, to get a PASS.
- A survey PFW lists that has no line in the result. The counts of PASS,
  FAIL and NOT RUN must add up to the number of PFW surveys in scope.
- A NOT RUN or a FAIL without its reason.
- A synthetic distribution whose mean, in local currency, is not the mean
  it was given as an input.
- The Windows server building again files the Mac already built and that
  did not change, or saving other content from the same input.
- The rerun that adds the GROUP surveys also redoing micro-data surveys.
- A file read as "the newest" where the release record names a version.

What tells right from wrong: one comparison table with a row per survey;
the published means saved with the date they were read; the run logs,
which show what each run saved and what it skipped.

## Facts

What was looked up, each with where it was found. Package facts were read
from handoffs and from the checkouts named in the last rows; no data file
was opened and no code was run.

| Fact | Source |
|---|---|
| M3's objective is "Run stages 1 to 5 and stage 9 for every survey and auxiliary series". It has 17 features, all `idea`, none with a plan. | `roadmap.json:60-82` |
| M2 is `done`, 9 of 9 features. M1 is `in-progress`: `decide-row-level-change-detection` is `idea`, `update-system-design-with-m1-findings` is `active`. | `roadmap.json:25-57` |
| The charter's Current Focus still describes M2 at 5 of 9 features. | `compound-gpid.md:34-39` |
| What M3 must show to finish: estimates compared with the reference at scale; affected estimates rerun and unaffected ones do not; failures and blocked work appear in the run result. Table Maker internals are outside. "Resolve M1 questions before the features that need them." | `.cg-docs/brainstorms/2026-11-24-pip-system-roadmap-agreement.md:42` |
| Each M3 feature's meaning and what it depends on (for example, "Row level change detection" depends on the M1 decision; "Format validate and deflate all surveys" depends on the module selection table and the survey list from PFW). | `.cg-docs/strategy/2026-10-07-pip-backend-roadmap.md:94-114` |
| Dates: the project target is 2027-02-28. ClickUp has M3 from 2026-12-21 to 2027-01-22, with subtask due dates from 2027-01-05 to 2027-01-22. The first roadmap had M3 for mid December 2026. | `AGENTS.md` ("ClickUp tracking"); ClickUp task `1gar0bknz25`, read 2026-12-11; strategy `:39` |
| The run script already has eight stages: `check`, `release`, `aux`, `download`, `validate`, `process`, `means`, `record`. Without country codes a stage works on every country. | `tools/release-run/run-release.R:3-28,40-43` |
| Auxiliary data: the `aux` stage saved 25 datasets through stamp for `20261207_TEST`, and all 25 read back. The package fixes it needed sat on branches, not merged, on 2026-12-07. | handoff `real-data-release-run-20261207-test/20261207T232720Z-release-aux`:27-35,54-66 |
| Downloads: the shared download list has 10,609 files, 10,577 downloaded (all countries). | `notes/survey-data-flow.md:72` |
| Checked (validated) files in `20261207_TEST`: 191, Colombia only. The April test release had 10,533 validated files in 4,511 survey-module groups and 4,148 rows in the shared survey list. | `notes/survey-data-flow.md:75,129-130` |
| Processing in `20261207_TEST` covered Colombia only: 52 survey-module groups, 150 steps, 147 succeeded; the first full run took 72 minutes (17:31 to 18:43 UTC) from the Mac. | handoff `…/20261210T173111Z-colombia-49`:25-27,46-53 |
| Inferred, not measured: all surveys are about 87 times Colombia's file count (4,511 against 52). If time grows with the file count, one first full run is about 100 hours on one Mac session. | the two rows above |
| Colombia against published PIP: 26 years, 20 PASS, 6 FAIL (1992, 1996, 1999, 2000, 2001, 2020), at a tolerance of 0.01% on the mean in 2021 PPP. Every year, PASS or FAIL, is slightly below published. The price factor matches exactly in all FAIL years; the cause is UNKNOWN. Postponed by Andres. | handoff `…/20261210T173111Z-colombia-49`:28-31,79-125,133-142 |
| Which file stands for a survey year in that comparison (GPWG, else HIST) was the session's choice, not taken from PFW. | same handoff:184-185 |
| GROUP files: 3 of Colombia's 4 fail cleaning on every run (`gd_type_miss`, called F16). The mean step lists GROUP files and does not compute them. Means for GROUP and for subnational levels are under "Later". | same handoff:55-65; `.cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md:78,146,150-153` |
| pipster offers one micro-data estimate, `pipmd_mean`. Median, Gini and deciles for micro data are not there yet. | pipster `NAMESPACE:3-13` at `1a3555647f7389f0e7e19ac24abba959181970e0` (branch `PROD`, clean) |
| A known stop when widening: a survey in scope that cannot match PCE or CPI stops the processing plan. 354 of 4,148 rows in the shared list (60 countries, none Colombian) have no PCE (349) or CPI (5) value. Marked "still open" on 2026-12-09. | `SYSTEM_DESIGN.md:419`; `notes/survey-data-flow.md:161-163` |
| Reruns work on Colombia: a no-change run saves nothing; in fixtures, one changed CPI value redoes only the two files that use it. pipdata keeps, per survey, a hash of the CPI, PPP and population rows that survey uses. | handoff `m2-rerun-checks/20261211T170303Z-code`:19-33,81-92,97-105 |
| Row-level change detection is still Open in the design (M1 R1). The harvest proposed a comparison step; nothing is approved. | `SYSTEM_DESIGN.md:212-217,363-364`; `notes/FINDINGS.md:49-60` |
| Module selection: a generated selection table is Decided; the HIST against BIN rule, the choice between two surveys with the same welfare type, and where those choices are kept are Open. | `SYSTEM_DESIGN.md:135-139,368,420` |
| Parts of other M3 features exist in some form: run by country (`countries`), run one survey, failures recorded while the run goes on, a PFW completeness report, a read-only plan script on the temp share. None was tried beyond Colombia. | `tools/release-run/run-release.R:6-18,151-168,263-306`; handoff `m2-rerun-checks/…`:47-49 |
| On the Mac the pipeline share does not support file locking; stamp warns "Use one writer at a time". | handoff `…/20261210T173111Z-colombia-49`:71-72 |
| Still under "Later" from M2: old checks T4 to T10 and T12; request mode for the mean (a changed mean function is not detected); mean staleness on Windows; final table contents; how often lists are saved. | `.cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md:148-153` |
| pipdata's M2 work is on branch `feat/process-what-we-have` at `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f`; pull request 47 is open against `fix/validation-report-real-data`, not merged. | `gh pr view 47 --repo PIP-Technical-Team/pipdata`, 2026-12-11; `git rev-parse` in `~/temp/pip-release-20261207/pipdata` |
| Module preference is Decided: GPWG over everything, HIST over GROUP, BIN over GROUP. So a GROUP file stands for a survey only when it is the only module; the Open rule is HIST against BIN. | `SYSTEM_DESIGN.md:68-74,135-137` |
| The mean of grouped data cannot be computed from the file: it is entered by hand and kept in the auxiliary table `gdm`, one of the 25 saved datasets. pipdata does not read `gdm` anywhere. | pipaux `R/aux_gdm.R:1-10` at `456cdd4bbb038f5df342754db1118b0d6c6ff3ee`; `git grep -i gdm` in pipdata `R/` at `5b410d2`: no match; aux handoff:29-31 |
| F16: cleaning a GROUP file stops when the file has no `gd_type` value; pipdata takes it from a `gd_type` column of the downloaded file. Why three Colombia files lack it is UNKNOWN. | pipdata `R/pd_wbpip_clean.R:104-119`, `R/inv_dlw_load.R:176-179` at `5b410d2b658c0eb1fe2a2544c908adaad23a2a6f` |
| pipdata contacts datalibweb in two places only: the list of what the server holds and the download itself. Inferred, not traced in full: with downloading switched off (the `validate` stage) neither is called, and `process`, `means` and `record` read saved files only. | pipdata `R/pipdata_dlw_compare.R:219`, `R/pipdata_get_gmd.R:522`, `R/pipdata_dlw_process.R:808-810` at `5b410d2`; `tools/release-run/run-release.R:234-259` |
| The Windows server has no datalibweb access today. | the human, 2026-12-11 |
| Grouped data come in several types (1, 2 and 5) and cleaning already turns them into one form, per area, by calling `wbpip::gd_clean_data()`. This is the step where F16 stops. | pipdata `R/pd_wbpip_clean.R:60-73,113-135` at `5b410d2`; wbpip `R/gd_clean_data.R:5-9,50-60,175` at `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` (branch `PROD`, clean) |
| Synthetic data: wbpip has the method, `sd_create_synth_vector(welfare, population, mean, pop, p0, nobs = 1e5, selected_model)`. It picks the better Lorenz fit (beta or quadratic) and needs the mean as an input. It is an internal function, not public. pipdata and pipster have no synthetic-data code. | wbpip `R/sd_create_synth_vector.R:1-33`, `NAMESPACE` (no entry) at `ae0d393…`; `git grep -i "synth\|lorenz"` in pipdata `R/` at `5b410d2`: no match; `grep -i synth` in pipster `R/` at `1a35556…`: no match |
| The wbpip checkout read here (`ae0d393…`) is not the wbpip installed in the release library (`fd2c687ed527ebe33d0a7addf9859f72f71ff39f`). | `git rev-parse HEAD` in `~/Developer/pip/wbpip`; handoff `…/colombia-49`:42 |
| Grouped data are "used to fit a parametric Lorenz curve and build a synthetic distribution" (Decided). The design does not say which stage or package builds it. Andres counts it as part of cleaning and formatting the grouped data. | `SYSTEM_DESIGN.md:65,163-173`; the human, 2026-12-11 |
| The run script is Mac-only today: its supervisor calls `/usr/bin/caffeinate`. On Windows, writes must go to the approved E: location. "Mean staleness on Windows (parents are found by address)" is an M2 "Later" item. | `tools/release-run/run-release.R:72-84`; `AGENTS.md` ("pipsys"); `.cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md:150-151` |
| A real-data run needs Andres's approval for each run; a rerun after a plain fix of an approved run does not. | `AGENTS.md` ("Autonomy", "Development evidence"); handoff `…/colombia-49`:129-131 |

## Decisions

Each one was put to the human. The answer is theirs, and the recommended answer is never written in its place.

| ID | Decision | Recommended answer, with its trade-off | The human's answer |
|---|---|---|---|
| D1 | What M3 does first. | Width before depth: take the chain that works for Colombia, mean only and micro-data files only, to a few test countries and then to all countries, and compare each mean with published PIP. Trade-off: Colombia's 6 FAIL years and the GROUP files stay unsolved for now, and unexplained gaps may show up in many countries at once. | Width before depth, as recommended ("Width first (Recommended)", chosen in the question dialog, 2026-12-11). |
| D2 | When the first piece counts as right. | The reference is the published PIP survey mean (2021 PPP), PASS at a relative difference of 0.01% or less, as for Colombia. The first piece is finished when every micro-data survey that PFW lists has PASS, FAIL or NOT RUN with its reason, and the FAIL share is reported; it does not wait until every FAIL is explained. Trade-off: M3 moves on while some gaps have no known cause. | Published PIP mean, 0.01%, finished when every survey has a result with its reason; explaining the FAILs comes after ("Report all, explain later (Recommended)", chosen in the question dialog, 2026-12-11). |
| D3 | What stays out of the first piece (the mean, micro data, all countries). Offered to bring in: GROUP files; Colombia's 6 FAIL years; the ALL module for Table Maker. | Nothing comes in: GROUP files and their means, urban/rural means, median, Gini, deciles, the cause of Colombia's 6 FAIL years, the ALL module, parallel workers, new auxiliary work, design changes and the API all stay out. Trade-off: surveys that only have GROUP data get NOT RUN. | GROUP files come in; the rest stays out ("GROUP files", the only box ticked in the question dialog, 2026-12-11). What "GROUP files in" covers is D7. |
| D4 | How the first piece is stepped. | About five test countries first, chosen in the Plan to cover the kinds of cases; measure the time per file; then decide where and how the all-country run happens. Andres approves each real run. Trade-off: one extra round before the full run. | Test countries first, then all countries on the Windows server ("Test a few countries, then all. Yet, I think that, when we move to test all the countries, it should be done in the Windows server that has direct connection to the drives. Of course, we need to make sure that access to datalibweb is available in that server by then, which currently is not, but I think that is the way to test. In thise way we will be testing two thing. First, we will test that it also works in Windows and second we will have a server running that won't stop.", 2026-12-11). The datalibweb point is D6. |
| D5 | What comes after the first piece. This also settles when row-level change detection (M1 R1) is decided. | Numbers, then reruns, then estimates: (2) explain the FAILs and build the module choice table, so every PFW survey has a mean; (3) reruns at scale on real data, and decide row-level change detection with that evidence, which closes M1; (4) median, Gini, deciles; (5) last: legacy auxiliary repositories, ALL module, parallel workers, plan-only as a public function. Trade-off: the row-level design question stays Open a bit longer. | Numbers, reruns, estimates, as recommended ("Numbers, reruns, estimates (Recommended)", chosen in the question dialog, 2026-12-11). GROUP files moved from group 2 into the first piece by D3. |
| D6 | The all-country run on the Windows server and datalibweb, which the server cannot reach today. | Do not wait: the `download` stage runs from the Mac, where datalibweb works; the server runs `check`, `validate`, `process`, `means` and `record`. Getting datalibweb onto the server becomes its own item and does not block the first piece. Trade-off: the first piece does not show that downloading works on Windows. | Do not wait; download from the Mac, as recommended ("Don't wait: download from the Mac (Recommended)", chosen in the question dialog, 2026-12-11). |
| D7 | What "GROUP files in" covers. | Find why GROUP files fail cleaning (F16) and fix the code or list the files as needing revision; take each GROUP file's mean from the `gdm` auxiliary table, price-adjust it, save one mean per file and area as the file has it, and compare it with published PIP at that level. A national number built from urban and rural grouped files stays out. Trade-off: a new small step in pipdata, and `gdm` becomes an input of the mean. | Changed by Andres: clean the grouped data so the different types become one type, and, more important, build the synthetic data ("Yes, the group data should be properly cleaned because there are different types of group data, but they should be converted to just one type. In addition, and more importantly, we need what we call synthetic data, which is basically a synthetic welfare distribution derived from the group data using the parametrized Lorenz curve. We have a methodology for that in the wbpip R package, and I'm not sure whether it's currently implemented in pipdata. That's what I meant by cleaning and formatting the group data, including the synthetic data.", 2026-12-11). What follows from it is D9; whether the wide runs wait for it is D10. |
| D8 | The new Current Focus text for `compound-gpid.md`. | The text under "Proposed Current Focus text" below. A proposal only: this brainstorm does not apply it, and applying it needs Andres's word. Trade-off: the charter names the order of M3, so a later change of order means editing the charter again. | The text below, as recommended ("Accept this text (Recommended)", chosen in the question dialog, 2026-12-11). |
| D9 | What happens to a GROUP survey once its synthetic data exist. | It goes through the same chain as micro data: price-adjust, mean, comparison with published PIP. The mean the method needs as an input comes from the `gdm` table. One synthetic distribution per area the file has; a national number built from urban and rural files stays out of the first piece. Trade-off: China, India and Indonesia years that rest on urban and rural grouped files have no national mean to compare yet. | The same chain as micro data, as recommended ("Same chain as micro data (Recommended)", chosen in the question dialog, 2026-12-11). |
| D10 | Whether the wide runs wait for the GROUP work, which is new code. | They do not wait: the test countries and the all-country run on the server start with micro data; GROUP surveys show NOT RUN until the synthetic step exists, then join through a rerun that should touch only them. Trade-off: two passes over all countries, the second one small. | They do not wait; micro data first, as recommended ("Don't wait: micro first (Recommended)", chosen in the question dialog, 2026-12-11). |

## Assumptions

```
Assumptions I am making:
1. The wide runs use the test release 20261207_TEST. If it is wrong: a new
   test release is created first (stages release and aux again).
2. "Published PIP" is the survey mean public PIP serves on the day of the
   comparison, and a dated copy is saved with the result. If it is wrong:
   another reference must be named before any comparison.
3. The Plan picks the test countries from PFW so that they cover a BIN
   country, a HIST country, a consumption survey, a country with urban and
   rural prices, and one of the 60 with a missing PCE or CPI match; Andres
   sees the list when he approves the Plan. If it is wrong: Andres names
   them.
4. The synthetic step is built in pipdata's cleaning and formatting and
   calls the method that exists in wbpip. If it is wrong: the method is
   moved to pipster first, and the GROUP part gets bigger.
5. The mean the synthetic method needs comes from the gdm table saved in
   the release. If it is wrong: the right source must be named before the
   synthetic step is written.
6. Where the Decided module preference picks the file (GPWG first; HIST
   and BIN before GROUP), the comparison uses that file. Where HIST and BIN
   both exist, both are compared and no choice is made. If it is wrong: the
   module selection table must come before the first piece.
7. The known stop for a survey with no PCE or CPI match is removed in the
   smallest way: the survey is reported and the run goes on. If it is
   wrong: those 60 countries wait for a decision.
8. Before the all-country run, a no-change Colombia run on the server
   shows that Windows reads what the Mac built. If it is wrong: the
   all-country run starts directly.
9. Nothing from the first piece leaves the team. If it is wrong: the FAILs
   must be explained first.
10. No roadmap change is proposed. The synthetic step counts under the
    feature "Format validate and deflate all surveys". ClickUp subtask
    dates follow the old order and are set again when the Plan is written.
    If it is wrong: a roadmap proposal is added to the Plan.
Correct me now.
```

## Approaches considered

| Approach | What it costs | What it risks |
|---|---|---|
| A. Width before depth, in steps: mean only, micro data only; a few test countries, then all. | Fix each stop as it appears (the PCE/CPI match stop is known). A first full run may take days. One approval from Andres per real run. | Gaps like Colombia's 6 FAIL years in many countries, with no known cause. Not checked: how long checking and processing 4,500 groups takes; whether published means can be read for every survey. |
| B. Depth before width: finish Colombia first (the 6 FAIL years, GROUP files, median, Gini, deciles), then widen. | New calculations in pipster (only the mean exists). An open-ended search for the 6 FAIL years' cause. | Scale problems found late, in January. Work fitted to one country. |
| C. Design before width: decide row-level change detection, the module selection rules and the estimate table shapes first. | Several decision rounds with Andres and no run. | Decisions taken without evidence from other countries; the calendar. |
| D. The roadmap order as listed (all auxiliary work first, then surveys). | The most work before any new number can be compared. | Not a small first piece; no early check that the chain holds outside Colombia. |

## Proposed Current Focus text

For `compound-gpid.md`, section "Current Focus", in place of lines 36-39.
Not applied by this brainstorm.

> M2 Walking Skeleton is done (9 of 9 features; closed 2026-12-11 on test
> release `20261207_TEST`, Colombia; `.cg-docs/plans/2026-12-10-m2-finish-walking-skeleton.md`).
> Left open: 6 Colombia years differ from published PIP, cause unknown.
>
> M3 Widen to all surveys is next, in the order agreed in
> `.cg-docs/brainstorms/2026-12-11-m3-widen-to-all-surveys-what-comes-first.md`:
> - First: the survey mean for every country, compared with published PIP.
>   Micro data in a few test countries from the Mac, then all countries on
>   the Windows server. GROUP files join when their cleaning and synthetic
>   data work. Every survey gets PASS, FAIL or NOT RUN with its reason.
> - Then: explain the FAILs and build the module selection table; reruns at
>   scale and the row-level change detection decision; median, Gini and
>   deciles; last, legacy auxiliary repositories, the ALL module, parallel
>   workers and plan-only mode.
> - M1 stays open until row-level change detection (R1) is decided and
>   `SYSTEM_DESIGN.md` is updated with the M1 findings.
