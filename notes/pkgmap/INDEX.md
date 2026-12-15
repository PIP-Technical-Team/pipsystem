# pkgmap: functions and calls of the PIP packages

A map of every top-level R function in the packages below and of which function calls which. Built by `tools/pkgmap/pkgmap.R build` from the git objects of one commit per source, with R's parser; no text is written by a model. Files: `functions.csv`, `edges.csv` (kinds call, ref, option), `sources.lock.csv`, and one page per source (`<source>.md`). Do not edit; rebuild.

## Sources

| source | package | ref | sha | r_files | functions | exported | unresolved | variant_of |
|---|---|---|---|---|---|---|---|---|
| dlw | dlw | main-library | 5315636f9a09d823af03f8a9a81f24d684071598 | 12 | 49 | 18 | 0 |  |
| metapip | metapip | HEAD | c4be592ac9008749dcb13627510ac24ccbeea2ed | 14 | 57 | 24 | 0 |  |
| pipapi | pipapi | HEAD | 123f260b4802ff212c3df65097a42146417041d0 | 50 | 264 | 88 | 1 |  |
| pipaux | pipaux | main-library | aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4 | 37 | 125 | 73 | 3 |  |
| pipdata | pipdata | main-library | 5b410d2b658c0eb1fe2a2544c908adaad23a2a6f | 45 | 495 | 62 | 0 |  |
| pipdata-tm | pipdata | origin/fix/arrow-schema-repair-prevention | 24067c224c9280195d7fd3177dbb2fc2b7c91ee4 | 31 | 183 | 62 | 0 | pipdata |
| pipfaker | pipfaker | HEAD | 5070978187e569bf8815e6514657d9ac57145942 | 9 | 15 | 2 | 0 |  |
| pipfun | pipfun | main-library | a5b8ca60d180921a373080f6a1da0299ebc2629f | 19 | 83 | 59 | 0 |  |
| pipload | pipload | main-library | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 | 30 | 71 | 45 | 2 |  |
| pipster | pipster | main-library | 1a3555647f7389f0e7e19ac24abba959181970e0 | 11 | 25 | 11 | 0 |  |
| stamp | stamp | main-library | df67ba4b5a8ce37990a14acd008fbdbad62e1c97 | 15 | 180 | 39 | 0 |  |
| wbpip | wbpip | main-library | fd2c687ed527ebe33d0a7addf9859f72f71ff39f | 43 | 147 | 55 | 0 |  |

`main-library` = RemoteSha of the package in the main release library. HEAD sources map the committed version only. `unresolved` = calls whose package could not be found (local helpers kept in lists, Depends packages, packages not installed).

## Call edges between packages (rows call columns; pipdata, not -tm)

| from | dlw | metapip | pipapi | pipaux | pipdata | pipfaker | pipfun | pipload | pipster | stamp | wbpip |
|---|---|---|---|---|---|---|---|---|---|---|---|
| dlw | 59 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| metapip | 0 | 78 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| pipapi | 0 | 0 | 481 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 27 |
| pipaux | 0 | 0 | 0 | 172 | 0 | 0 | 56 | 54 | 0 | 16 | 0 |
| pipdata | 2 | 0 | 0 | 2 | 1312 | 0 | 54 | 64 | 1 | 56 | 5 |
| pipfaker | 0 | 0 | 0 | 0 | 0 | 16 | 2 | 0 | 0 | 0 | 12 |
| pipfun | 0 | 0 | 0 | 0 | 0 | 0 | 86 | 0 | 0 | 6 | 0 |
| pipload | 0 | 0 | 0 | 0 | 1 | 0 | 33 | 78 | 0 | 21 | 0 |
| pipster | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 31 | 0 | 16 |
| stamp | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 666 | 0 |
| wbpip | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 264 |

## How to query

From the pipsystem root, `Rscript --no-init-file tools/pkgmap/pkgmap.R`
followed by:

- `fun save_pip_data`: definition, args, title, callers, callees.
- `callers pipdata::save_pip_data --depth=3`: tree of callers.
- `callees pd_process_data`: tree of callees (depth 2 by default).
- `fun generate_arrow_dataset --source=pipdata-tm`: use the variant.
- `check`: OK or STALE per source against today's pins and refs.
- `build`: regenerate every file here.

## Blind spots

- Computed calls: `do.call(f_name, ...)`, `match.fun()`, `get()`.
- S3 and R6 dispatch: `print(x)` does not reach `print.foo`;
  `obj$method()` is skipped.
- Functions stored in lists or built by other calls (`f <- memoise(g)`,
  `R6Class()`), and code outside top-level functions.
- targets plans, replacement functions (`f(x) <- v`), Depends packages.
- A `ref` edge can be wrong when a variable has a function's name.
- `uses_other` and `unresolved` depend on the versions of other packages installed in the release libraries, not on the SHAs.
- The matrix counts call sites (edge rows), not distinct functions.
