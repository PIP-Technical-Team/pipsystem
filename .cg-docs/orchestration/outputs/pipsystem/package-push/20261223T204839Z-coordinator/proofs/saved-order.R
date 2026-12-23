# Read-only, counts only: in each store of the test release, does the order of
# the rows in the catalog give the same newest version as the order by time?
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
use_main_library(); suppressPackageStartupMessages(library(data.table))
pipfun::setup_working_release(release = "20261207", identity = "TEST",
  main_dir = pipeline_folder, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
one <- function(alias) {
  cat_ <- stamp:::.st_catalog_read(alias = alias)
  v <- as.data.table(cat_$versions)[, row := .I]
  if (!nrow(v)) return(sprintf("%s: empty", alias))
  v[, created_at := as.character(created_at)]
  v[, whole_second := !grepl(".", created_at, fixed = TRUE)]
  by_time <- copy(v); setorder(by_time, artifact_id, -created_at, -version_id)
  by_row <- copy(v); setorder(by_row, artifact_id, -row)
  time1 <- by_time[, .(t = version_id[1L]), by = artifact_id]
  row1 <- by_row[, .(r = version_id[1L]), by = artifact_id]
  m <- merge(merge(time1, row1), cat_$artifacts[, .(artifact_id, latest_version_id)])
  sprintf("%s: files=%d versions=%d newest differs=%d recorded latest differs from last row=%d any position differs=%d whole-second times=%d",
    alias, nrow(m), nrow(v), sum(m$t != m$r), sum(m$latest_version_id != m$r),
    sum(by_time$version_id != by_row$version_id), sum(v$whole_second))
}
res <- parallel::mclapply(unique(stamp::st_alias_list()$alias), function(a)
  tryCatch(one(a), error = function(e) paste(a, "ERROR", class(e)[1L])), mc.cores = 4L)
cat(unlist(res), sep = "\n")
