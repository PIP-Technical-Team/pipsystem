# Read-only, counts only: the prototype's rule on the 13 stores of the test release.
# Rscript real-stores.R <R/version_store.R of the prototype>
rule_file <- commandArgs(TRUE)[1L]
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf)
use_main_library(); suppressPackageStartupMessages(library(data.table))
pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
code <- parse(rule_file)
is_rule <- vapply(code, function(e) length(e) == 3L && identical(as.character(e[[2L]])[1L], ".st_newest_first"), NA)
`%||%` <- rlang::`%||%`; eval(code[[which(is_rule)]])
for (a in unique(stamp::st_alias_list()$alias)) {
  cat_ <- stamp:::.st_catalog_read(alias = a); v <- as.data.table(cat_$versions)
  if (!nrow(v)) next
  took <- system.time(i <- .st_newest_first(v))[["elapsed"]]
  new <- v[i, .(artifact_id, version_id)]
  old <- setorder(copy(v), artifact_id, -created_at, -version_id)[, .(artifact_id, version_id)]
  first <- new[!duplicated(artifact_id)]
  p <- cat_$artifacts$latest_version_id[match(first$artifact_id, cat_$artifacts$artifact_id)]
  cat(sprintf("STORE %-12s same order as today=%s  query answers that change=%d  files listed=%d of %d  seconds=%.3f\n",
    a, identical(new, old), sum(p != first$version_id), nrow(first), nrow(cat_$artifacts), took))
}
