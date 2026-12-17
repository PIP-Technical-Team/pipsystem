# M3 steps

| Date | Step | Check command | Result | Handoff |
|---|---|---|---|---|
| 2026-12-16 | pipaux: remove the CHN/IDN/IND line in `aux_gdm` (`f07dc81`) | `Rscript --vanilla <handoff folder>/gdm-check.R` | PASS | `m3-two-approved-changes/20261216T224217Z-code` |
| 2026-12-16 | pipdata: PFW `use_groupdata` decides GROUP use (`0491280`) | `devtools::test()` in pipdata (45 known failures, none new) | PASS | `m3-two-approved-changes/20261216T224217Z-code` |
| 2026-12-16 | wbpip: rescale synthetic GROUP incomes to the mean (`5bb1e31`) | `devtools::test()` in wbpip (170 tests, 0 fail; old code fails the 2 new tests); `before-after.R` on 4 areas | PASS | `m3-mean-gap/20261216T231008Z-code` |
