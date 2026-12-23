Part B: saves, PFW pairing, failed files, population, prices, synthetic mean
(plan rows P1, P2, P4, P5 without the poverty lines, P6; findings stamp 8 and
pipdata 1, 5, 7, 8, 9)
Work folder: /Users/acastanedaa/temp/pip-runs/pipdata-repair/B/pipdata (a copy at
593173c). Change files only there. Do NOT change R/pd_survey_estimates.R,
R/pd_release_record.R or their tests and man pages: another helper has them.

Goal: a failure is never recorded as a success, and an old or wrong input never
passes in silence. Decided (do not change):
P1. R/save_pip.R. Root: "stamp skipped it" and "stamp failed" are read as the
   same thing. In pd_save_receipt(): a result with an error, or with neither a
   version nor an explicit skip, is a failure, decided BEFORE any look at older
   versions; its receipt names no version. Only an explicit skip (skipped = TRUE)
   may be matched to a saved version. save_pip_data() uses the same decision: a
   returned error is logged like a thrown one and gives NULL. One shared helper
   for both. Read what stamp's st_save() returns for a save, a skip and each kind
   of refusal (/Users/acastanedaa/Developer/pub-Rpackages/stamp/R/IO_core.R,
   read only). Test with the real stamp, in and out of a batch, using a failure
   like the one in proofs/stamp-downstream.R.
P2. R/pd_cpfw_merge.R:43. Root: two lists paired by position. Pair each file with
   its own PFW row by name (cache_id). Names must be unique, each list element
   must be one PFW row, and both lists must have the same names; otherwise stop
   the survey with a classed error like the ones around it. Test both orders of
   the PFW rows, with rows that differ in survey_year, reporting_year,
   pop_domain and use_imputed, and one welfare type.
P4. R/pd_process_data.R:192. Root: a failed clean step is taken out by the
   survey ID, which holds the file's version, so rows of an older version of the
   same file stay in the release. Take out by survey and module (country, year,
   acronym, module), both welfare types; other modules and surveys stay. Reuse
   the package's way of reading these parts from a survey ID or pip_id if there
   is one. Test with the real writers (pd_inventory_writer()) and
   pd_persist_failed_invalidation(): both lists; a stop between the release list
   and the master list, then a second try; and that the next run does not put the
   older version back. Read callers in R/pipeline_stage_cores.R:191,407 and
   R/pd_deflate_pipeline.R:248: a saved file or a historical version is never
   deleted, only the list changes.
P5a. adjust_population() (R/pd_deflation.R:1198). Root: an area without a match
   gets a missing factor and the weights become missing. In both paths (named
   vector and data.table) stop the survey with the function's class when an area
   has no population, or its value or the area's survey weight is missing, not
   finite or not positive. The message names the area. Find every caller; the
   grouped path (.deflation_pipgd_core) too.
P5b. filter_aux_data() (R/pd_aux_attr.R:199). Root: "one default PPP version per
   year" is assumed, not checked. After the default filter, more than one version
   of a PPP year for one reporting level stops the survey with
   pd_entity_input_abort() and names the versions. Several areas (rural, urban)
   with one version each are right and must pass. If a table without the column
   ppp_default_by_year holds several versions, keep today's behaviour and say so
   in your report.
P6. R/pd_group_synth.R:117. Root: the mean is checked before negative incomes
   become zero. Make them zero first, then check. Keep the tolerance (0.1%) and
   the check that values are finite (a missing or infinite value must still
   stop). Test a curve that passes today and is 50% too high after zeroing
   (proofs/pipdata-prices.R), and one with small negative values that passes.
S. DESCRIPTION, Remotes: stamp@71a137bc36d8a23080d334462b36ca66a916a7e7 in place of
   748bec3...; change nothing else there. If a test of the interface with stamp
   (test-dependency-api-contract.R) disagrees, report it.
Out of scope: imputations, choosing between two files of one survey, pip_means,
the damaged newest run record (finding 14).
