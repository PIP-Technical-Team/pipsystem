---
project-name: "pipsystem"
team: "PIP-Technical-Team"
created: "2026-08-21"
last-reviewed: "2026-12-16"
---

# pipsystem

## Objective

Design and build an incremental build system for the PIP data pipeline: a system that detects what changed, whether a household survey, an auxiliary data value, a cleaning rule, or a package version, and reruns only the work affected by that change across more than 2,000 survey databases. It is for the PIP technical team, who currently cannot rerun the full pipeline every time a single CPI value is revised.

## Key Deliverables

- Structured tables documenting how the nine PIP R packages read data, write data, consume auxiliary data, and encode cleaning rules.
- Data contracts per pipeline layer.
- A dependency graph with an explicit invalidation model.
- A planner built on `{stamp}` that decides what needs to run for a given release,
  plus whatever extensions to `{stamp}` that requires, kept separate from the
  executor so the compute platform can change without changing the logic.
- A test release run end to end on real data through `tools/release-run`, with
  each survey's results compared with public PIP.

## Constraints

- Authorized development can read and write the PIP repositories registered in `tools/pipsys/packages.csv` from `pipsystem`, directly or through internal subagents. Package implementation and tests stay in their owning repositories; coordination evidence stays in pipsystem. See `AGENTS.md`, Rules, and `SYSTEM_DESIGN.md`, section 11.
- No fabrication. Every documented fact must trace to a file and line, or be marked UNKNOWN. Gaps sections are mandatory and must never be empty.
- Record the commit SHA of every package repository read. Facts without a SHA are not reusable.
- Planner logic must stay portable and must not depend on any specific cloud platform.
- R dialect is data.table and collapse, matching the existing PIP packages.
- `{stamp}` stays domain agnostic. It knows about artifacts, hashes, parents, and
  versions. It must never learn what a survey, a CPI series, or a release is.
  PIP-specific runtime concepts live in the PIP packages. Release orchestration lives in `pipdata`; `pipsystem` is the design and evidence workspace, and holds `tools/release-run`, which runs test releases stage by stage by calling the packages.

## Current Focus

M3 Widen to all surveys is in progress (`roadmap.json`; intent
`.cg-docs/brainstorms/2026-12-11-m3-widen-to-all-surveys-what-comes-first.md`).
M0 and M2 are done. M1 stays open until row-level change detection (R1) is
decided with M3's rerun evidence and `SYSTEM_DESIGN.md` holds the M1 findings.

- Done in M3: each validated survey module of COL, JPN, BGD and CHN is saved
  by purpose (`pip_pc` for the calculator, `pip_tm` for Table Maker) or has a
  recorded reason; GROUP files become synthetic data. Four GROUP fits miss the
  mean check (COL 1980 and 1989, CHN 1990 and 1993 rural).
- Next, in the order Andres set on 2026-12-16: PFW `use_groupdata` decides
  whether a GROUP file is used, and the CHN/IDN/IND exception in `pipaux`
  goes; the GROUP mean gap is measured and explained, and a wbpip fix is
  decided with Andres; a methods harvest of the old pipeline, then the bottom
  floor by PPP round.
- Then the first piece of the intent resumes: a mean in 2021 PPP for every
  survey, compared with public PIP. Deflation must first read both stores and
  handle synthetic files. The all-country run goes to the Windows server, with
  downloads from the Mac.
- Open: Colombia's 6 FAIL years; 3 GROUP files with no type anywhere.
- Way of working since 2026-12-16: Claude Code from the `pipsystem` hub, the
  Syndesmos map to read code, and the rules in `AGENTS.md`.
