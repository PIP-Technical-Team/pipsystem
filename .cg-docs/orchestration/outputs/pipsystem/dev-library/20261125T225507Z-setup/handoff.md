---
schema: pip-handoff-v2
project: pipsystem
task: dev-library
run: 20261125T225507Z-setup
status: completed
updated: 2026-11-25T22:56:44Z
owner: library setup
repo: /Users/acastanedaa/Developer/pip/pipsystem
branch: main
head: dcfd90671a25fd048162aead88e4674d3ec90e10
plan: NONE
next: Use the private library for fixture-only Step 06 development.
---

## Summary
Mac project library setup. Separate activation from installation; no real survey access or publication.

## Changes
Project `.Rprofile`, `tools/pipsys/dev-library.R` and `tools/pipsys/install-dev.R`.

## Checks run
`git rev-parse --show-toplevel HEAD` and `git status --branch --short`: expected checkout and upstream, unrelated changes untouched. R 4.6.2 aarch64 with remotes installed.

## Gaps
`Rscript --vanilla tools/pipsys/install-dev.R` installed the six required registered snapshots (full SHAs below); repeating it produced no installs. Fresh project R verified `.libPaths()[1]` and the loaded namespace paths of all six against the private library. The installer used git archives of HEAD, excluding any uncommitted work. No commit or push.

| Package | Installed SHA |
|---|---|
| stamp | db1b29cd248a3a6cb737c71db176ae6bd76d2a1d |
| pipfun | 7d534516a8c17c33d537681610eccd4c29211762 |
| pipload | 4ef0d90a974cb6ff0725da69373bde421dd04ad5 |
| pipaux | 5f5e8531592ca7668b33bbd23564ef90f1c8c688 |
| wbpip | ae0d3937bc61b27fa4566e72a75c56e562ac7f88 |
| pipdata | c70ae403acde648aff1a49d8d3178ca0202c6064 |

Fixture acceptance is separate from namespace loading.
