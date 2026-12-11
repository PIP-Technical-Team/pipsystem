# How survey data flow through the system

Source: Andres's explanation in chat, 2026-12-08, written down by the
session as it understood it. The rules are in `SYSTEM_DESIGN.md` (sections
3.1, 3.3, 8 and 9); this note is the longer version, with what exists today.
It covers survey data only, not auxiliary data (CPI, PPP, population).

Statements marked **Andres** are his. Statements marked **Seen** were read
from files or code on 2026-12-08 (pipdata
`202e17c5cbdb9aeb1fe1fdb45b5fe6dd45c1d5e8`, pipeline folder
`PIP_ingestion_pipeline_v2`, release `20261207_TEST`). Anything else is
marked UNKNOWN or Question.

## 1. Where survey data come from (Andres)

- Survey data live in DataLibWeb (DLW). DLW is a collection of folders: one
  folder per country, and inside it every survey available for that country.
- Each survey has two kinds of files:
  - the **raw file**, as the national statistics office delivered it;
  - the **GMD file**. GMD (Global Monitoring Database) is the collection of
    household surveys harmonized so that all have the same variables.
- GMD files come in **modules**:
  - **GPWG**: a small module, used to calculate poverty and inequality. It
    is a subset of ALL.
  - **ALL**: every variable available in the GMD collection.
  - **BIN**: could not be harmonized under the GMD rules; it comes from the
    Luxembourg Income Study.
  - **HIST**: historical data whose origin could not be traced.
  - **GROUP**: data that arrive grouped (points of the distribution), not as
    microdata.
- The system must handle all of these modules.
- Each module of each survey has **versions**. Some modules depend on each
  other, some do not.

## 2. What happens when a survey arrives (Andres)

1. A survey is "new" in two cases: it was never in the GMD collection, or it
   is a new version of a survey already there.
2. The first part of the system must notice that it is there.
3. Once noticed, it is processed and at least saved. Surveys arrive at
   different times, and we process them as they arrive. One survey's
   processing does not depend on any other survey.
4. It does not matter whether the survey is in PFW. If it is not, the user
   is told before processing begins. Nothing stops.

## 3. PFW and releases (Andres)

- PFW is the source of truth for the data that will be available in one PIP
  release. It does not decide what is downloaded, processed or stored.
- Three normal cases between a first and a second release:

| Case | Example | Release 1 | Release 2 | In storage |
|---|---|---|---|---|
| Left out | Colombia 2010; the country asks that it not be used | included | not included | stays processed and saved; may return later |
| New version | Colombia 2011 changes version | old version | new version | both versions kept |
| No change | Colombia 2012 | version A | version A | one version, used twice |

- The system must always know which version of which survey belongs to
  which release.
- For the final release, every survey PFW lists should be available before
  the API takes the release in. If some are missing, or we hold surveys PFW
  does not list, the user is told. The system does not stop.
- All of this is recorded in the inventory files and the log files.

## 4. Inventory and log files today (Seen)

Folders are inside the pipeline folder. "Shared" means one file for all
releases; "per release" means one copy in each release's folder.

| File | Folder | Shared or per release | What one row is | Size seen |
|---|---|---|---|---|
| `dlw_gmd_inv` | `dlw_repository/dlw_inventory` | shared | one survey file listed by DLW, with its checksum and whether we downloaded it | 10,609 rows; 10,577 downloaded |
| `dlw_gmd_log` | `dlw_repository/dlw_inventory` | shared | one event of the download stage | 51 rows |
| downloaded files | `dlw_repository/dlw_data` | shared | one stored file per DLW ID, with its saved versions | 10,579 files |
| `gmd_valid_inv` | `dlw_repository/dlw_metadata/<release>` | per release | one validated file: DLW ID, saved version, valid or invalid, date | 191 rows (Colombia only) |
| `validation_report` | `dlw_repository/dlw_metadata/<release>` | per release | one check of one file: passed, warning or error | 7,907 rows |
| `pip_master_inventory` | `pip_repository/pip_data/master_inventory` | shared | one processed file: PIP ID, DLW ID, saved versions of data and metadata | 4,148 rows, 4,122 DLW IDs |
| `pip_release_inventory` | `pip_repository/pip_inventory/<release>` | per release | one processed file as that release uses it, with the same version columns | April release: 4,148 rows, 38 columns; this release: not written yet |
| `cleaning_log` | `pip_repository/pip_logs` | UNKNOWN | UNKNOWN (not opened) | one entry |

- There are 17 release inventory folders, from `20250203_TEST` to
  `20261207_TEST`.
- Example from the April release inventory: `COL_2023_GEIH_INC_GPWG` points
  to DLW ID `COL_2023_GEIH_V01_M_V02_A_GMD_GPWG` and data version
  `57c222463ed6f4de`. This is the "which version belongs to which release"
  record.
- PFW of this release: 2,542 rows, 2,527 country-year-survey combinations,
  30 for Colombia. All 30 are validated. 244 PFW combinations have never
  been processed; nothing processed is missing from PFW.

## 5. Where today's code differs from the rules (Seen)

| Rule | Today | Where |
|---|---|---|
| Work with what is available | The processing function stops when a survey processed before is not in the validated list | `R/pd_run_pipeline.R:481,516`; `R/dependency_execution.R:412-438` |
| Process and save a survey even if PFW does not list it | Download and validation do not look at PFW, so the file is downloaded, validated and saved. Cleaning needs a PFW row marked `inpovcal == 1`; without it the survey fails cleaning and nothing more is saved. The run goes on. | `R/get_country_pfw.R:88-105`; `R/pipeline_stage_cores.R:130-134` |
| Tell the user what PFW lists and we lack, and the reverse | No such report was found | UNKNOWN whether one exists elsewhere |
| The release name reaches every package | pipdata reads two R options that pipfun does not set | `R/dependency_contract.R:266-273` |

| The release inventory says which surveys and versions belong to the release | At every checkpoint the processing function writes the release inventory as a full copy of the shared survey list (master inventory): every survey ever processed, whatever the release and whatever PFW lists. It then writes the version of that copy on every row of the shared list (column `latest_release_version_id`). | pipdata `R/dependency_manifest.R` (`pd_finalize_checkpoint()`, `pd_release_inventory_candidate()`), seen at `76518dc…` plus the working changes |

The plan `.cg-docs/plans/2026-12-08-m2-process-what-we-have.md` covers rows
1, 3 and 4. Row 2 waits for Question 1. Row 5 was found on 2026-12-08 while
testing that plan; it waits for Question 5.

Status on 2026-12-08, pipdata branch `feat/process-what-we-have`: rows 1, 3
and 4 are changed in code. The run goes on, limits its work list to the
surveys validated now (and to the chosen countries), and reports the others
in the `warnings` of its result. `pd_completeness_report()` compares PFW with
what is available. The release name comes from pipfun.

## 6. Questions for Andres (open on 2026-12-08)

1. **A survey PFW does not list: how far is it processed?** Cleaning takes
   the welfare type and the reporting level from the PFW row. Proposed: such
   a survey is downloaded, validated and saved (this works today), and it is
   cleaned later, when PFW lists it.
2. **Several versions available at once.** DLW has 191 Colombia files for 30
   surveys. Proposed: process only the newest version of each module; an
   older version is in storage only if it was processed when it was the
   newest. (The older code route does this in `last_ver_inv()`,
   `R/utils.R:335-366`.) Seen on 2026-12-08: the new route
   (`pd_run_pipeline()`) does not. The 191 files are 52 survey-module groups
   with 1 to 7 versions each; the route would clean all 191, and 42 output
   names would be written by more than one version, because the output name
   does not carry the version (example: `COL_2001_ECH_INC_ALL` from versions
   6 and 5). The shared survey list holds 47 Colombia rows and all 47 are
   the newest validated version, so earlier releases did keep the newest
   only. April (`20260401_TEST`): 10,533 validated files, 4,511 groups,
   4,148 rows in the shared list.
   **Answered 2026-12-09 (decision D5 of the plan): yes, newest version
   only.** The new route now keeps, for each survey and module, the highest
   master version and then the highest alternative version, chosen among all
   the files that were checked (`pd_newest_survey_versions()`,
   `R/dependency_execution.R`, pipdata branch `feat/process-what-we-have`).
   My own reading, not yet confirmed by Andres: when the newest version is
   not valid, the older valid version does not take its place (this is what
   `last_ver_inv()` does). Colombia has no such case (0 of 52). Still open:
   how a release uses an older version on purpose (the Colombia 2011 case in
   section 3); that needs PFW or the release inventory to name the version.
3. **How PFW leaves a survey out.** By deleting its row, or by setting
   `inpovcal` to 0? The code keeps rows with `inpovcal == 1`.
4. **The notice before processing.** Proposed: a printed notice and a saved
   table; the run does not wait for an answer.
5. **What the release inventory holds.** Today it is a full copy of the
   shared survey list (section 5, row 5). After a Colombia-only run, the
   release inventory of `20261207_TEST` would list about 4,100 surveys, most
   of them not processed in this release. Under the rules of section 3 it
   should hold the surveys of this release only, each with the version the
   release uses. Proposed: keep the copy as it is for this test run (it is
   what the code does and earlier versions are kept), and decide the right
   content of the release inventory as its own design item before any
   release that leaves the team.

## 7. UNKNOWN

- Whether the April release inventory was filtered by PFW. It has the same
  number of rows as the master inventory, and the processing code writes it
  as a full copy of that list (section 5, row 5), so probably not; the April
  run itself was not traced.
- 354 of 4,148 rows in the shared list (60 countries, none Colombian) have
  no PCE (349) or CPI (5) value in the auxiliary data of `20261207_TEST`.
  Whether PCE is expected to be missing for them was not checked.
- What the log files in `pip_repository/pip_logs` record, and which other
  logs exist.
- Whether the price-adjusted store (`pip_repository/pip_deflated`, one
  shared folder) is meant to be shared by all releases.
