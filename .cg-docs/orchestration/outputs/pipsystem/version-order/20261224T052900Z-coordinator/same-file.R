source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf); use_main_library()
pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
# A batch gives its versions to the list in one write. Two units on one file in one batch would
# leave two versions of a file saved within minutes, side by side in the list.
for (a in c("pip_pc", "pip_tm", "pip_meta", "pip_deflated")) {
  v <- stamp:::.st_catalog_read(alias = a)$versions
  t <- as.POSIXct(v$created_at, format = "%Y-%m-%dT%H:%M:%OSZ", tz = "UTC")
  d <- data.table::data.table(f = v$artifact_id, t = t, n = seq_along(t))[order(f, t)]
  d[, gap := as.numeric(difftime(t, data.table::shift(t), units = "secs")), by = f]
  cat(sprintf("STORE %-12s files=%d versions=%d pairs under 60 s=%d under 600 s=%d\n", a, data.table::uniqueN(d$f), nrow(d), sum(d$gap < 60, na.rm = TRUE), sum(d$gap < 600, na.rm = TRUE)))
}
