---
schema: pip-handoff-v2
project: pipsystem
task: pkgmap-build
run: 20261215T145226Z-code
status: completed
updated: 2026-12-15T15:11:00Z
owner: Claude Code (internal subagent, pkgmap build)
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: plan/m3-widen-to-all-surveys
head: f88dab2d51b89bb0d921bee0e50a4e785140ee2f
plan: NONE
next: Parent reviews; decides on script length and wbpip pin (Gaps); commit only on Andres's instruction.
---

# pkgmap: deterministic function and call map of the PIP packages

## Summary
- `tools/pkgmap/pkgmap.R` builds `notes/pkgmap/` from git objects only (`git ls-tree`, `git show`, `parse()` + `getParseData()`); queries `fun`, `callers`, `callees`, `check` work. 12 sources, 1,694 functions, 4,556 edges (call 4,031, ref 196, option 329).
- SHAs mapped (`notes/pkgmap/sources.lock.csv`): dlw 5315636f9a09d823af03f8a9a81f24d684071598, metapip c4be592ac9008749dcb13627510ac24ccbeea2ed (HEAD), pipapi 123f260b4802ff212c3df65097a42146417041d0 (HEAD), pipaux aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4, pipdata 5b410d2b658c0eb1fe2a2544c908adaad23a2a6f, pipdata-tm 24067c224c9280195d7fd3177dbb2fc2b7c91ee4, pipfaker 5070978187e569bf8815e6514657d9ac57145942 (HEAD), pipfun a5b8ca60d180921a373080f6a1da0299ebc2629f, pipload 4ef0d90a974cb6ff0725da69373bde421dd04ad5, pipster 1a3555647f7389f0e7e19ac24abba959181970e0, stamp df67ba4b5a8ce37990a14acd008fbdbad62e1c97, wbpip fd2c687ed527ebe33d0a7addf9859f72f71ff39f. HEAD sources: no uncommitted R/ changes (lock column FALSE).
- Deviation: wbpip IS in the main library (`RemoteSha: fd2c687...`, `RemoteRef: DEV_v2` in its DESCRIPTION), so rule 1 (pin) was used, not HEAD (ae0d3937bc61b27fa4566e72a75c56e562ac7f88, branch PROD).
- pipdata 5b410d2 exists in `~/Developer/pip/pipdata` (`git cat-file -e`), so the temp clone was not used.
- Variant: pipdata-tm forked from pipdata at 4d5308b6f9b7b9d73fd269737090928b340462c1 (`git merge-base`); the pin is 164 commits past it, the variant 34. Compared with the pin: 34 new, 47 changed, 347 pin-only. The page splits functions in files the branch changed (R/aaa.R and the 4 arrow/manifest files) from those that differ only because pipdata moved on.

## Changes
New, uncommitted: `tools/pkgmap/pkgmap.R` (850 lines, 751 without comments/blank), `tools/pkgmap/test-pkgmap.R`, `tools/pkgmap/sources.csv`, `notes/pkgmap/` (INDEX.md, 12 source pages, functions.csv, edges.csv, sources.lock.csv), this handoff. No package repository written.

## Checks run
1. Start: `git rev-parse --abbrev-ref HEAD` -> plan/m3-widen-to-all-surveys; `git rev-parse HEAD` -> f88dab2d...; only ` M .cg-docs/plans/2026-12-02-m2-colombia-test-release.md` (untouched).
2. Test: `Rscript --no-init-file tools/pkgmap/test-pkgmap.R` -> PASS, 5 tests, 24 expectations (call, `pkgb::h`, importFrom, `lapply(x, clean_one)` ref, getOption each exactly once; base call no edge; dirty-file flag; variant page; double build identical).
3. Determinism: build twice, `md5 -r notes/pkgmap/*` diffed -> PASS, 16 files identical.
4. (a) `pkgmap.R fun save_pip_data` -> PASS: `pipload::pip_write  R/save_pip.R:60  call`.
5. (b) `pkgmap.R callers save_pip_data --depth=1` -> PASS: `<- pipdata::deflate_one [call R/pd_deflate_pipeline.R:625]`, `<- pipdata::process_data [call R/pd_process_data.R:373, ...:374]`.
6. (c) `fun generate_arrow_dataset --source=pipdata-tm` -> PASS `R/arrow_generation.R:565-677`; without `--source` -> `No function generate_arrow_dataset in the sources read.`
7. (d) `callers pd_aux_attr --depth=1` -> PASS: `<- pipdata::pd_execute_clean [call R/pd_process_data.R:250]`.
8. `pkgmap.R check` -> OK for all 12 sources.
9. Unresolved calls: 6 (chain_val 3, `%>%` 1, sf_keep_pc_module 1, sf_keep_pc_source 1). They were 1,040 before `build` added the release libraries (data.validator and assertr are only in the dev library) and mapped data.table's `.()`.
10. Sizes: 811,665 bytes total (edges.csv 368,698; functions.csv 210,498; pipdata.md 50,311; others < 30 KB). Under 5 MB.

### Evidence for Open items
None found (`SYSTEM_DESIGN.md` not read for this task).

## Later
- Fewer false `ref` edges: skip `:=` targets and column names inside `[`.
- `match.fun("f")`, `get("f")`, `options(x =)` setters, S3 dispatch through S3method rows, R6 methods, Depends packages.
- Windows: `path` column and a Windows main-library path; `git cat-file --batch` for speed (build takes about 18 s).
- Trim the script toward 400 lines; show options in trees; header on "not found".

## Gaps
- Script length: 850 lines against the ~400 aim. Parent decides whether to trim.
- wbpip uses the pin, not HEAD (Summary). Parent decides whether that is right.
- `ref` false positives exist, for example `welfare_lcu` at pipdata R/pd_deflation.R:1069 and :1128 (data.table columns). Listed as a blind spot in INDEX.md.
- `uses_other` and unresolved counts depend on installed versions of non-mapped packages, not on the SHAs.
- Not covered by the test: `import(<mapped package>)`. No mapped NAMESPACE uses it at these SHAs (grep of `import(` lines).
- At the start, plain `git status --porcelain -- R` (without `--no-optional-locks`) ran once in wbpip, pipapi, pipfaker and metapip. It may refresh git's index cache; no content changed. The tool itself uses `--no-optional-locks`.
- ClickUp not updated by this subagent (parent owns tracking). GLOSSARY.md not touched. macOS only.
