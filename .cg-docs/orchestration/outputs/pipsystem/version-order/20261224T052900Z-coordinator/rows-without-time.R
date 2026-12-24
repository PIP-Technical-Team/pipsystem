# Read-only, counts only: rows without a time in the stores of the test release.
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf)
use_main_library()
pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
for (a in unique(stamp::st_alias_list()$alias)) {
  time <- stamp:::.st_catalog_read(alias = a)$versions$created_at
  cat(sprintf("STORE %-12s rows=%d without a time=%d\n", a, length(time), sum(is.na(time) | !nzchar(time))))
}
