---
schema: pip-handoff-v2
project: pipsystem
task: m3-mean-gap
run: 20261216T231008Z-code
status: blocked
updated: 2026-12-17T01:10:00Z
owner: Claude Code (mean gap analysis; wbpip rescale approved by Andres 2026-12-16)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 7d9febe3b94f78d1568b70340406f8756dce5f68
plan: NONE
next: Andres chooses where the fix is merged (DEV_v2, which pipdata installs, or PROD); install and GROUP rerun wait on that
---

# Why GROUP synthetic means miss the gdm mean

## Summary

53 GROUP areas in 30 files (COL, BGD, CHN; JPN has none). Under the model wbpip chooses (quadratic in all 53), 49 areas hit the mean exactly (gap 0.000%) and 4 miss: CHN 1990 rural -0.140%, CHN 1993 rural -5.674%, COL 1980 national -8.986%, COL 1989 national -1.588%. Beta forced: every area misses a little (-0.002% to -0.742%), and in 51 of 53 areas beta gives some incomes that are not positive or not finite.

**Cause.** Synthetic incomes are the mean times the slope of the fitted curve at 100,000 points (wbpip `R/sd_create_synth_vector.R:135`), so their average is the mean times L(1), where the curve ends. At p = 1 the quadratic equation has two roots, L = 1 and L = A + C; the formula takes the smaller, so L(1) = min(1, A + C). wbpip calls the quadratic fit valid when A + C >= 0.9 (`R/gd_compute_pip_stats_lq.R:274`), so a fit ending at 0.9 to 1 is accepted. Data agree: the 4 misses are exactly the 4 areas with A + C < 1, and gap = A + C - 1 (COL 1980: A + C = 0.910, gap -9.0%); the 49 others have A + C from 1.020 to 1.161 and gap 0. pipdata's call is not the cause (same means as production, handoff `m3-production-mean-check`).

## Fix (approved by Andres, on a pushed wbpip branch, not merged)

In `sd_create_synth_vector()`, after the model branch (line 152, both models), rescale: `welfare_s <- welfare_s * mean / mean(welfare_s)`, skipped when an income is not finite. This divides the fitted curve by its end point, so it ends at 1; income shares keep their shape and the mean is exact for both models. Touches only synthetic data, not wbpip's Lorenz-based poverty functions. It changes published-type numbers for the 4 areas (CHN 1993 rural +6%, COL 1980 +9.9%); production has the same gap today. Alternatives rejected: raise 0.9 to 1 (changes every function that calls `check_curve_validity_lq`, 4 places, and sends these areas to beta, which still misses and gives non-positive incomes); force beta (same problems).

Before (installed wbpip) and after (branch), `before-after.R` in this folder, daily LCU:

| Area | gdm mean | Synth mean before → after | Median before → after | Gini (both) |
|---|---|---|---|---|
| CHN 1990 rural | 1.6018 | 1.5995 → 1.6018 | 1.3375 → 1.3394 | 0.30476 |
| CHN 1993 rural | 2.1087 | 1.9891 → 2.1087 | 1.7277 → 1.8316 | 0.28044 |
| COL 1980 national | 120.5589 | 109.7255 → 120.5589 | 62.7572 → 68.9533 | 0.55091 |
| COL 1989 national | 866.1041 | 852.3535 → 866.1041 | 508.5679 → 516.7724 | 0.52844 |

Gap after: 0 in all four; no non-positive incomes before or after. "Before" means equal production's published `survey_mean_lcu` (handoff `m3-production-mean-check`).

## Changes

- wbpip `/Users/acastanedaa/Developer/pip/wbpip`, new branch `fix/synth-mean-rescale` from PROD `ae0d3937bc61b27fa4566e72a75c56e562ac7f88`: commit `5bb1e318c7dd9e5897563ed928ce6bb254ba810c` (`R/sd_create_synth_vector.R`, `tests/testthat/test-sd_create_synth_vector.R`). Pushed on Andres's word: `git push -u origin fix/synth-mean-rescale` → new branch; `git ls-remote` → `5bb1e318c7dd9e5897563ed928ce6bb254ba810c`. Not merged. Syndesmos `refresh` run (2 files modified).
- pipsystem: this handoff, `gap-all.R`, `before-after.R`; one row in `experiments/m3/steps.md`; two `GLOSSARY.md` terms (local, not in Git).

## Checks run

1. `Rscript --no-init-file <scratchpad>/gap-all.R` → exit 0; 53 rows, aggregates only. Reproduces the known COL 1980 numbers (-8.986% q, -0.742% b) and pipdata's CHN misses (0.14%, 5.7%). wbpip in release library 0.1.6, RemoteSha `fd2c687ed527ebe33d0a7addf9859f72f71ff39f`; lines cited at that SHA (checkout `ae0d3937bc61b27fa4566e72a75c56e562ac7f88` has the same lines; PROD, clean).
2. Inputs: latest GROUP file per survey in `dlw_repository/dlw_data` (read only), cleaned with `wbpip::gd_clean_data` (gd_type 5 for all), gdm monthly mean × 12/365, as pipdata `R/pd_group_synth.R` at `0491280a7f1176d5376de6befca7a530199478aa`.

3. wbpip `devtools::test()` on the branch → 170 tests, 0 failed, 4 skipped. Same suite on a scratch copy with the old function → only the 2 new tests fail (toy mean 9.40 for 10; gd_ex2 mean 7.9999953 for 8). Test file rerun after the last title edit → 4 tests, 0 failed.
4. `before-after.R before` (release library) and `before-after.R after` (`devtools::load_all` of the branch) → exit 0; table above.

## Merge stopped (2026-12-17)

Andres approved: merge into PROD, install, rerun CHN and COL GROUP. Stopped before any push: pipdata asks for `wbpip@DEV_v2` (pipdata `DESCRIPTION:45`, origin/PROD the same), and `install-main.R` installs that; the release library's `fd2c687` is DEV_v2's head. PROD is 47 commits behind DEV_v2. A PROD merge would not reach the runs.

- Local wbpip PROD: fast-forwarded to origin/PROD `325044f7b37dd0effa90d2b9d54da0f05b7e19cd`, then merged the fix: `8f6a73009a98dedefbae685451482e0624a8df4f`. Not pushed.
- New local branch `fix/synth-mean-rescale-dev` from origin/DEV_v2 `fd2c687`, fix cherry-picked: `a9be74974f41510372dfda2d20f61b5210df0bf5`. Not pushed. (A plain merge of the PROD-based branch into DEV_v2 would also delete LICENSE.)
- `devtools::test()`: DEV_v2 unchanged → 183 tests, 0 failed, 3 errors (`test-gd_compute_pip_stats_lb.R` "GAMMLN returns NA when tmp <= 0", `test-gd_compute_pip_stats_lq.R` "gd_compute_pov_gap_lq ... headcount negative"); the dev branch → 186 tests, same 3 errors, new tests pass.

## Gaps

- The release library still has wbpip `fd2c687`; pipdata runs keep the old behaviour until the branch is merged and installed (push, merge and install need Andres's word).
- Made-up case found while testing: a quadratic fit with A + C = 0.898 (below 0.9, so invalid) was still used, because wbpip falls back to quadratic when both fits are invalid (`R/gd_select_lorenz.R:185-195`). The rescale fixes its mean too; whether such fits should be used at all is not decided.
- Whether production's published poverty numbers for these 4 areas use the synthetic data or the Lorenz parameters directly is still UNKNOWN.
- Beta's non-positive incomes (51 areas) do not matter today (quadratic chosen everywhere) but would if beta were ever chosen. Not analysed.
- The 0.9 threshold's source (Datt 1998 or a PovcalNet choice) is UNKNOWN.
- Open-item evidence: none for `SYSTEM_DESIGN.md`. ClickUp not updated (no milestone).
