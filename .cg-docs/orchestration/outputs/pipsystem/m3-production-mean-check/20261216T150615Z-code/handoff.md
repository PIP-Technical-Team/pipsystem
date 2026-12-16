---
schema: pip-handoff-v2
project: pipsystem
task: m3-production-mean-check
run: 20261216T150615Z-code
status: completed
updated: 2026-12-16T15:10:00Z
owner: Claude Code (on Andres's word: option 1, push, diagram, hard-coding audit)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 1034a56deb957d848197cd350c3a81b18f434cb3 (plus the install-main.R commit with this handoff)
next: Andres decides the synthetic mean check and the soft-coding changes below
---

# How production treats GROUP fits that miss the gdm mean; push; diagram; hard-coding

## Summary

Production makes the same synthetic data and keeps it with no mean check. Our synthetic means equal production's to 4-6 digits for all four files. Both branches pushed. Diagram page published (private): https://claude.ai/artifact/1WK7BCrDr6GhaoqGANiCKo. M3 added no country, year or survey exception.

## Production evidence (read-only)

- Code: `PIP-Technical-Team/pip_ingestion_pipeline` master `38d066e42b5b913b520c7d533d10ff63006030b6`, `R/from_gd_2_synth.R`: GROUP rows from PFW `use_groupdata == 1` (:52); gdm mean × 12/365 (:80); type from gdm (:235); `wbpip:::sd_create_synth_vector(..., mean, pop)` (:275-278); bottom floor 0.28/0.25/0.22 by PPP round (:257-296); no mean check; an area is dropped only on error or warning (:307-313).
- Data: release `20260922_2021_01_02_PROD`, `pc_data/cache/clean_survey_data/*_SYNTH.fst` and `output-tfs-sync/.../estimations/survey_means.fst`. Weighted synthetic mean = published `survey_mean_lcu`: COL 1980 urban 109.7255 (ours 109.726; gdm 120.559), COL 1989 urban 852.3535 (ours 852.354; gdm 866.104), CHN 1990 rural 1.599504 (ours 1.5995; gdm 1.60175), CHN 1993 rural 1.989071 (ours 1.98907; gdm 2.10871). COL 1988 643.2968 and BGD 1983 9.789699 match gdm.
- Production weights sum to the area population; ours are 1 per row (plan Q2: population at deflation).

## Checks

1. `Rscript --no-init-file scratchpad/prod-synth.R` → exit 0; table above.
2. `gh api repos/PIP-Technical-Team/pip_ingestion_pipeline/contents/R/from_gd_2_synth.R` → read at the SHA above.
3. `git push -u origin feat/m3-save-by-purpose` (pipdata) → new branch, remote head `a03c9609e4331df70f889f8add179aae1faf91e9`. `git push origin plan/m3-widen-to-all-surveys` (pipsystem) → `d695f74..1034a56`, fast-forward.
4. `install-main.R pipdata` from `PIP-Technical-Team/pipdata@a03c960…` → exit 0; RemoteType github, RemoteSha `a03c9609e4331df70f889f8add179aae1faf91e9`.
5. Hard-coding audit: Opus read-only sub-agent on pipdata `5b410d2..a03c960` and pipsystem `3eef731..1034a56`; key claims spot-checked (pipaux `aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4` `R/aux_gdm.R:120-121` CHN/IDN/IND exception writes `survey_coverage`, dropped at :214-226; only quoted code in the M3 diff is module "ALL"). Result in the diagram page.

## Open items (evidence for Andres; nothing applied)

- Mean check: production has none. Options: keep 0.1% (four files out), drop it as production does, or record the gap as a warning and keep the file.
- PFW `use_groupdata` is not read by pipdata (`grep use_groupdata R/` empty at a03c960); production uses it to choose GROUP files. It would exclude MAR 1990/1998 by data, not by name.
- Bottom floor on synthetic incomes: in production, not in pipdata (`grep censor|bc_lcu` empty). SYSTEM_DESIGN.md has no item on either rule (`grep` lines 65, 332 only).
- Soft-coding: module→store rule in 3 copies (pipdata `save_pip.R:106`, `inv_dlw_load.R:168`, pipsystem `survey-status.R:63`); synthetic constants in code (`pd_group_synth.R:11,15,20`); gdm matched by country-year, not `survey_id`; pipaux CHN/IDN/IND line.

## Gaps

- The page is private to Andres; this server cannot share it.
- Production code read on GitHub master, not the exact commit that built `20260922_2021_01_02_PROD` (UNKNOWN).
- Why the Lorenz fit misses the mean for these four areas was not analysed.
