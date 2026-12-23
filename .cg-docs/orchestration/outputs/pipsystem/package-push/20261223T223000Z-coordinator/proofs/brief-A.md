Part A: estimates and release record of pipdata (plan row P3 and the poverty
part of P5; findings 2, 3, 4, 10, 12, 15)
Work folder: /Users/acastanedaa/temp/pip-runs/pipdata-repair/A/pipdata (a copy at
593173c). Change files only there: R/pd_survey_estimates.R,
R/pd_release_record.R, their two test files, their man pages. Another helper
changes the rest of the package in another copy; if you need another file, stop.

Goal: a saved estimate is used only when it is right for this release, and one
function decides that for both users (reuse in pd_survey_estimates(), the
release record). Root cause: each has its own, incomplete idea of "valid".

Decided (do not change):
1. One internal function says, for one estimate table, which files have a valid
   result. A file's rows are valid when ALL hold: the price-adjusted version is
   the one the shared list names; the method is today's; the coverage is PFW's
   survey_coverage now; the rows are complete. pd_estimate_read() (reuse) and
   pd_release_estimates() (record) both call it, and nothing else decides.
2. The saved tables get a new column `coverage` (PFW's coverage when the row was
   calculated). A table saved before, without it, is not valid: it is calculated
   again once.
3. Complete, for one file: no repeated key; `coverage` is one of its reporting
   levels; every reporting level has the same PPP columns; each level and column
   has exactly the rows of that estimate (1; deciles 1 to 10; the poverty lines
   configured for its PPP year); no missing value. Judge by the file, all or
   none. If pipster can rightly return a missing value, stop and say so.
4. The method covers everything that makes the number. Add the missing pipster
   helper `pipmd_finite` and pipdata's own functions that choose rows, order and
   levels (pd_estimate_file, pd_estimate_levels, data_level_column), because a
   later change there must also trigger a new calculation. Add a test, with
   codetools (already in Suggests), that walks the calls from each estimate's
   pipster functions through the pipster and wbpip namespaces and fails when one
   is not in its `functions` list. Correct the lists it shows to be incomplete.
5. A PPP year without configured poverty lines is an error of the poverty
   estimate of that file (clear message with the year), no longer NULL. The
   file's other estimates go on. The test fixture uses the year 2005 for this
   case: keep one test for it, and give the other tests a year that has lines.
6. After a run, a saved table never holds a row that the run found invalid, also
   when every calculation failed, when the selected files are none (finding 15:
   pd_release_processed_files() must return its key columns also when empty), or
   when nothing was ever saved: an empty table with its columns is saved. So the
   record reports every file of it as missing and goes on; one estimate that
   failed never makes the others invalid. A run for some countries, or for some
   estimates, leaves the rest as it was.
7. The record still stops, saves nothing and names the file when a table holds a
   row that is not valid for the files it records (the estimates stage was not
   run after a change). It gives the reason: version, method, coverage or
   incomplete. Keep the present text for the version case. A file without rows
   is reported in files_without_estimates and does not stop it.
8. The record and the reuse must look at the same version of the table. Today one
   asks stamp for the latest and the other reads the catalog's pointer
   (st_catalog_query()), and the two can differ. Use stamp::st_versions() or
   st_latest() for both, as pd_release_aux_rows() already does.
9. pd_release_read(kind = "estimate") returns only the rows of the files that
   the record names (its "deflated" rows: pip_id and version). Records and
   tables saved before this change must still be readable, without `coverage`.
10. Out of scope: averaging imputations (finding 6), choosing between two files
    of one survey (11), pip_means (13), who decides reruns. Do not touch them.

Tests must include: method changed for one country only, then a full record;
coverage national to rural, and national to urban for a survey by area; poverty
fails for all files after a method change; empty selection; run for one country
and for one estimate; a record for one country read back; an old record and an
old table without `coverage` read back; a stop between two tables' saves, then
the record, then a second run.
