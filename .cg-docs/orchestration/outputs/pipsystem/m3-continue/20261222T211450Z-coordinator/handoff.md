---
schema: pip-handoff-v2
project: pipsystem
task: m3-continue
run: 20261222T211450Z-coordinator
status: completed
updated: 2026-12-22T21:58:00Z
owner: Claude coordinator (Opus 5.6, T3 Code)
repo: /Users/acastanedaa/Developer/pip-backend-v2/pipsystem
branch: plan/m3-widen-to-all-surveys
head: 3403a9e4b5cefc43b774697eec6889de97f4dd5b (this run is committed on top of it, not pushed)
plan: .cg-docs/plans/2026-12-22-stamp-planner-reads-once.md rev 1 (result on Windows added)
next: New session (Andres starts it) writes a plan so that stamp accepts its records when the store is reached through another address. No code before Andres approves that plan.
---

# stamp's planner timed on the Windows computer
## Summary
On Windows, against the release share, stamp plans one unchanged file in 271 ms (df67ba4) or 218 ms (b975f9a). 4,150 files: about 15 minutes with b975f9a, plus about 1 minute to put them in order; from this Mac 4.8 hours. **Recommendation (coordinator): no more changes to stamp for speed; plan and save on Windows, not on the Mac.**
## Changes
- This folder; the plan's Result section; one row in experiments/m3/steps.md (left uncommitted, because that file holds edits of other sessions). No change to stamp or pipdata.
## Checks run
- Start state: pipsystem 3403a9e; stamp origin/fix/plan-reads-once b975f9a52c7a1bea179fd7384183f3dc4f16bce6; release library pipdata 0be39cf216b97c78e4883725d343744f8e749298, stamp df67ba4b5a8ce37990a14acd008fbdbad62e1c97 -> match.
- `planner_timing(files = 1L)` on this Mac -> PASS (`mac-test-1-file.txt`). A first try failed: the packages held Mac attributes that R cannot read, and R fell back to the release library's stamp; the script now stops on that.
- `planner_timing(release_share = TRUE)`, run by Andres on Windows, R 4.5.1, 20 files -> all current, both versions checked by SHA (`windows-20-files.txt`). `kilo_temp` is on that same computer: 242 and 188 ms there. The release share is another server: 271 and 218 ms, ping under 1 ms, 0.7 s to save one file (34.5 s from the Mac).
- `scale-check.R` on this Mac's disk, 20, 200 and 1,000 files -> time per file flat (b975f9a: 16, 12, 12 ms).
- Test folders gone from the release share and `kilo_temp`; the script's folder in `kilo_temp` deleted.
- **ClickUp sync: 2026-12-22T21:55Z, verified.** Comment 1700670000062699 on 1gar0bknz55, key `[host-op:pipsystem-m3-20261222-55-windows-time]`, also reports the address problem. 4 calls; status not changed; nothing pending.
## Gaps
- **Open, blocks switching a stage:** stamp's records hold the full address of the store (`R/execution_state.R:51`, written at `:716`, compared at `:594`, at b975f9a). Records saved from Windows are refused from the Mac and the reverse (`20261222T172920Z-coordinator/two-addresses.R`). The full addresses of the file itself (`:130`) and of each parent (`:80`) are also part of the request, and the request's digest is made from it (`:152-158`), so changing only the comparison may not be enough. A drive letter against a network address on the same Windows computer: not tested.
- 4,150 is an estimate from 20 small files. A real plan also reads the saved and the current file, about 11.8 GB for the clean survey store (2 x 5.9 GB). Speed not measured on Windows: 2 minutes at 100 MB/s (assumed), 17 at this Mac's 11.7 MB/s.
- `st_rebuild()` looks at every planned file again, so a full cycle costs about twice the planning time (from the last handoff, not timed on Windows). The 1 minute of ordering was measured on the Mac.
- Later, only if needed: on Windows 120 of the 218 ms go to looking up the same folder addresses, 68 times per file (`.st_normalize_path()`, `R/aaa.R:156`). Remembering them within a plan would save up to about 8 minutes per 4,150 files.
- b975f9a is not merged or installed; the release library still has df67ba4.
