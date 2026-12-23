# Read-only, counts only: 45 raw survey files have a catalog pointer to their
# first version. Which version does the list of validated surveys name?
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf, width = 150)
use_main_library(); suppressPackageStartupMessages(library(data.table))
suppressMessages({
  pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
  pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
})
key <- function(x) tolower(sub("[.][^.]*$", "", basename(gsub("\\", "/", x, fixed = TRUE))))
cat_ <- stamp:::.st_catalog_read(alias = "dlw")
v <- merge(as.data.table(cat_$versions), as.data.table(cat_$artifacts)[, .(artifact_id, path, latest_version_id)], by = "artifact_id")
setorder(v, artifact_id, -created_at, -version_id)
s <- v[, .(newest = version_id[1L], pointer = latest_version_id[1L], id = key(path[1L]), n = .N), by = artifact_id]
stopifnot(!anyDuplicated(s$id))
stale <- s[newest != pointer]
cat("stale pointers:", nrow(stale), "\n")
x <- as.data.table(pipload::load_gmd_valid_inv(verbose = FALSE))
listed <- data.table(id = tolower(x$survey_id), listed = x$latest_version_id, status = x$status)
m <- merge(listed, s, by = "id")
cat("validated rows:", nrow(x), "found in the store:", nrow(m), "\n")
m[, stale_pointer := newest != pointer]
print(m[, .N, by = .(stale_pointer, status, names_newest = listed == newest, names_pointer = listed == pointer)])
