---
date: 2026-12-22
title: "Which engine decides what reruns"
status: decided  # path 1, Andres, 2026-12-22
scope: "Standard"
artifact-schema-version: 1
tags: [m3, pipdata, stamp, reruns, decision]
---

# Which engine decides what reruns

**Decided by Andres on December 22, 2026 (chat): path 1, join the two engines, and
fix the defect now.** This approves step 1 (the fix) and step 2 on made-up
surveys. The shared-drive timing and step 3 (switching a stage) need their own
approval. No Decided item changes: this carries out `SYSTEM_DESIGN.md:208,339`.

Read at pipdata
`5f5f3eaac9269f0547aadad34dcb4314b1d97900`, stamp
`f6426144b8d92e32ecd1ec075b2b746c91fdbe83`; tests ran on the release library
(pipdata `97507a8a469457147d1fc98964dab15b3f6fea6e`, stamp
`df67ba4b5a8ce37990a14acd008fbdbad62e1c97`). Scripts: folder
`.cg-docs/orchestration/outputs/pipsystem/m3-continue/20261221T230229Z-coordinator/`.

## The root

The design gives the rerun decision to stamp (`SYSTEM_DESIGN.md:208,339`,
Decided October 7). pipdata already had its own planner, finished September 1.
M2 did not connect the two. It built a separate test route where stamp decides
(pipdata `36ea541`, October 28) and left the working route alone on purpose. The
November 3 review left the connection to "its explicit later design gate"
(`.cg-docs/orchestration/outputs/pipsystem/pipdata-upstream-review/20261103T152032Z-orchestrator/handoff.md:36`). That
gate was never held.

So today there are three ways to decide a rerun:

| Where | Who decides | Runs real data | Sees a code change |
|---|---|---|---|
| Clean, metadata, price adjustment | pipdata's planner | yes | yes, with the defect below |
| Recipes route | stamp | no, test only | yes |
| Survey means (`pipdata/R/pd_survey_means.R:153`) | stamp, simple check of input versions | yes | no (known, M2 plan decision D2) |

Each new stage (other estimates, lineups, missing countries) would have to pick
one or add a fourth.

## What each side does well

**pipdata's planner** runs the real cleaning code, and compares only the price
rows a survey uses, so one CPI change does not redo every survey
(`pipdata/R/dependency_execution.R:941-965`). It covers three fixed stages only
(`pipdata/R/dependency_contract.R:2`).

**Its defect (confirmed, `partial-code-change.R`).** It keeps one code record
per stage, not per file, and any partial run overwrites it
(`pipdata/R/dependency_manifest.R:605-619`; compared at `pipdata/R/dependency_execution.R:991-1024`).
On made-up surveys: change the code, run Colombia, then Peru. Peru is not
redone, in all three stages. Without the Colombia run, Peru is redone. The
November 3 review had flagged it as a risk (`engine-review.md`, third P1). It
matters since December 8, when runs by country began. In the test release's
current build record, all 103 files carry the installed code (`code-mix.R`), so
no harm is seen there.

**stamp's planner** keeps the proof per file, so it does not have that defect:
in the same case it reruns Peru (`stamp-planner-limits.R`). It also accepts the
rows a survey uses as a named fingerprint and then reruns only that survey.
Limits:

- An input must be in the same store as the output; ours are in different
  stores. Tested: refused, "Artifact path escapes alias root"
  (`stamp/R/execution_state.R:36-51`).
- One request makes one file, and stamp does the saving. Our cleaning can make
  two files from one survey and saves them itself.
- Planning took about 12 ms per file, growing in line with the number of files
  (400 files, this Mac's disk). On the shared drive it is far slower: see
  "Planning time" below.

The "plain base R only" limit belongs to pipdata's recipes route
(`pipdata/R/code_fingerprint.R`), not to stamp.

## Paths

| Path | Root it fixes | Pros | Cons |
|---|---|---|---|
| **1. Join the halves (recommended).** pipdata keeps its stages and describes each file: inputs, rows used, code. stamp compares and decides | Two authorities | Keeps the design. Reuses working code from both sides. The defect cannot occur. New stages use the same way | Changes the working engine during M3. stamp must accept inputs from other stores, or receive them as fingerprints |
| 2. Grow the recipes route until it runs real stages | Two authorities | Also keeps the design | Cleaning would have to be rewritten in plain base R, or the route's limits removed, which leads back to path 1 |
| 3. Change the design: pipdata's planner decides | Two authorities, by choosing the other one | Least change now; tested on Colombia | Changes a Decided item. Its three stages are fixed, so each new stage means extending it. The means step would have to move to it. stamp's planner goes unused |

## Recommendation

Path 1, one stage at a time, with the working engine kept until each stage
agrees.

1. **Fix the defect now** (task 05, scoped runs), whichever path is chosen:
   compare each file's own code record, which is already saved. Check: the
   made-up case above redoes Peru; the pipdata suite has no new failure.
2. **Proof on one stage, price adjustment**, before D1 (January 21). On made-up
   surveys, both planners decide the same cases: nothing changed, one CPI row,
   new file version, code change, partial run, missing output, failure. They
   must agree, except where the older one is wrong. Measure planning time on the
   shared drive too; that needs its own approval. Nothing is switched.
3. **Switch stage by stage** within task 11, after the 06a and 06b comparisons
   give numbers to check against. The old planner is removed at the end, and the
   run then returns the table that `SYSTEM_DESIGN.md:237` asks for.

If step 2 fails or is too slow, path 3 is the fallback, with evidence.

## Trial result (December 22, step 2, made-up surveys)

`price-adjustment-trial.R` ran the price adjustment stage of the older engine
(pipdata `97507a8`) and, beside it, asked stamp (`df67ba4`) about the same files.
pipdata's own description of a file (named inputs, rows used, code) was turned
into a stamp request by one short function. No package changed.

| Case | Should redo | Older engine | stamp |
|---|---|---|---|
| Nothing changed; a price row nobody uses changed | none | right | right |
| One CPI value, new download, code of any stage, missing file | the files affected | right | right |
| Code changed, Colombia run, then Peru | Peru | **misses it** | right |
| Same error, nothing changed | none (Decided, `SYSTEM_DESIGN.md:212`) | **tries again** | right |
| Outside service failed | that file | right | right |
| Known error, then the price is corrected | that file | right | **waits for a review** |
| Unrecognised error, then the price is corrected | that file | right | **blocked for good** |

- **Inputs in another store are not an obstacle here:** the inputs go in as
  fingerprints, so stamp needs no change for this.
- **Waiting for a review is what the design says** ("waits for analyst review and
  an input or rule change"). The analyst needs a simple way to say "reviewed";
  none exists in pipdata's working route.
- **An unrecognised error has no way out in stamp** (`failure-release.R`: blocked
  after a correction, a review, or both; `stamp/R/execution_state.R:277-279`, on
  purpose). Proposal: pipdata labels every error it catches as "known" unless it
  comes from an outside service. Then stamp needs no change.

The older engine's miss is now fixed on its own branch (pipdata
`0be39cf216b97c78e4883725d343744f8e749298`, pushed and installed in the release
library on December 22, not merged). It still repeats an
unchanged error, which goes away when stamp decides.

Not covered: Force, the metadata and clean stages.

## Planning time (December 22, from this Mac)

Time to decide, for one file that needs nothing:

| Planner and place | Time per file | Measured on |
|---|---|---|
| stamp, this Mac's disk | 12 to 16 ms | 10 to 160 small made-up files |
| stamp, shared drive (`kilo_temp`) | 4,800 ms | 10 small made-up files, two plans |
| pipdata's planner, pipeline store, read only | 35 to 81 ms | 156 steps of Colombia, two plans |

Saving a small file with stamp on the shared drive took 33 s. Scripts:
`planner-timing.R`, `plan-country-timed.R`.

**As it stands, stamp's planner is too slow for the shared drive from this Mac.**
At this speed, 4,150 files (the clean survey store today) need about 5.5 hours
to plan. This is an estimate from 10 files.

**Root:** stamp repeats the same reads for every file. For one unchanged file it
makes about 60 trips to the disk, reads the whole version list 5 times and the
data file about 3 times (`planner-trips.R`, `planner-file-size.R`). Each trip to
the share costs about 64 ms or more. pipdata's planner reads each store's list
once and compares the records.

**Why stamp reads the data file:** on purpose, so that a missing or damaged file
is never taken as good (stamp plan `stamp/.cg-docs/plans/2026-10-14-m2-stamp-generic-gaps.md:178`).
pipdata's planner does not have this protection: its code compares records and
does not open the data files. The protection needs one read per file, not three. At
the 11.7 MB per second of one 20.7 MB file (`read-speed.R`), reading the 5.9 GB
of the clean survey store once takes about 8 minutes, plus the opening of each
file.

**What this means for path 1:** the trips are the cost, not the protection. The
fix belongs in stamp: read each version list once per plan, and each data file
at most once. Whether that is enough is UNKNOWN until it is built and timed.
Step 3 should wait for it.

**Decided by Andres on December 22, 2026 (chat: "option 1, go"):** change stamp
this way. Plan: `.cg-docs/plans/2026-12-22-stamp-planner-reads-once.md`.

## Gaps

- The size of step 3 is UNKNOWN; step 2 will show it.
- How rows are compared is decision D1 and stays open. The test above is
  evidence for it, not a choice.
- How Force works with stamp's decisions is Open (`SYSTEM_DESIGN.md`, section 7).
- Not checked: whether earlier generations of the build record, or files built
  before it, mixed code versions.
