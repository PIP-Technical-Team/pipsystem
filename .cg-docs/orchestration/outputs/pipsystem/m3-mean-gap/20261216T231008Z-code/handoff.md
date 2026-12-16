---
schema: pip-handoff-v2
project: pipsystem
task: m3-mean-gap
run: 20261216T231008Z-code
status: completed
updated: 2026-12-16T23:25:00Z
owner: Claude Code (read-only mean gap analysis, on Andres's request)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 7d9febe3b94f78d1568b70340406f8756dce5f68
plan: NONE
next: Andres chooses the wbpip fix (recommendation below); then a wbpip branch and the before/after numbers
---

# Why GROUP synthetic means miss the gdm mean

## Summary

53 GROUP areas in 30 files (COL, BGD, CHN; JPN has none). Under the model wbpip chooses (quadratic in all 53), 49 areas hit the mean exactly (gap 0.000%) and 4 miss: CHN 1990 rural -0.140%, CHN 1993 rural -5.674%, COL 1980 national -8.986%, COL 1989 national -1.588%. Beta forced: every area misses a little (-0.002% to -0.742%), and in 51 of 53 areas beta gives some incomes that are not positive or not finite.

**Cause.** Synthetic incomes are the mean times the slope of the fitted curve at 100,000 points (wbpip `R/sd_create_synth_vector.R:135`), so their average is the mean times L(1), where the curve ends. At p = 1 the quadratic equation has two roots, L = 1 and L = A + C; the formula takes the smaller, so L(1) = min(1, A + C). wbpip calls the quadratic fit valid when A + C >= 0.9 (`R/gd_compute_pip_stats_lq.R:274`), so a fit ending at 0.9 to 1 is accepted. Data agree: the 4 misses are exactly the 4 areas with A + C < 1, and gap = A + C - 1 (COL 1980: A + C = 0.910, gap -9.0%); the 49 others have A + C from 1.020 to 1.161 and gap 0. pipdata's call is not the cause (same means as production, handoff `m3-production-mean-check`).

## Recommended fix (for Andres to decide)

In `sd_create_synth_vector()`, after the model branch (line 152, both models), rescale: `welfare_s <- welfare_s * mean / mean(welfare_s)`. This divides the fitted curve by its end point, so it ends at 1; income shares keep their shape and the mean is exact for both models. Touches only synthetic data, not wbpip's Lorenz-based poverty functions. It changes published-type numbers for the 4 areas (CHN 1993 rural +6%, COL 1980 +9.9%); production has the same gap today. Alternatives rejected: raise 0.9 to 1 (changes every function that calls `check_curve_validity_lq`, 4 places, and sends these areas to beta, which still misses and gives non-positive incomes); force beta (same problems).

## Changes

NONE in any package. Added `gap-all.R` (this folder) and two `GLOSSARY.md` terms (local, not in Git).

## Checks run

1. `Rscript --no-init-file <scratchpad>/gap-all.R` → exit 0; 53 rows, aggregates only. Reproduces the known COL 1980 numbers (-8.986% q, -0.742% b) and pipdata's CHN misses (0.14%, 5.7%). wbpip in release library 0.1.6, RemoteSha `fd2c687ed527ebe33d0a7addf9859f72f71ff39f`; lines cited at that SHA (checkout `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` has the same lines; PROD, clean).
2. Inputs: latest GROUP file per survey in `dlw_repository/dlw_data` (read only), cleaned with `wbpip::gd_clean_data` (gd_type 5 for all), gdm monthly mean × 12/365, as pipdata `R/pd_group_synth.R` at `0491280a7f1176d5376de6befca7a530199478aa`.

## Gaps

- The rescale is not tested in wbpip; its unit tests and the numbers before and after are the next step.
- Whether production's published poverty numbers for these 4 areas use the synthetic data or the Lorenz parameters directly is still UNKNOWN.
- Beta's non-positive incomes (51 areas) do not matter today (quadratic chosen everywhere) but would if beta were ever chosen. Not analysed.
- The 0.9 threshold's source (Datt 1998 or a PovcalNet choice) is UNKNOWN.
- Open-item evidence: none for `SYSTEM_DESIGN.md`. ClickUp not updated (no milestone).
