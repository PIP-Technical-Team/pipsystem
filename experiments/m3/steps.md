# M3 steps

| Date | Step | Check command | Result | Handoff |
|---|---|---|---|---|
| 2026-12-16 | pipaux: remove the CHN/IDN/IND line in `aux_gdm` (`f07dc81`) | `Rscript --vanilla <handoff folder>/gdm-check.R` | PASS | `m3-two-approved-changes/20261216T224217Z-code` |
| 2026-12-16 | pipdata: PFW `use_groupdata` decides GROUP use (`0491280`) | `devtools::test()` in pipdata (45 known failures, none new) | PASS | `m3-two-approved-changes/20261216T224217Z-code` |
