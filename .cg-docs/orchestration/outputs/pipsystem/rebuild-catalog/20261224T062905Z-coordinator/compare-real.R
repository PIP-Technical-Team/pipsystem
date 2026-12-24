# Read-only: the catalog built from the folders against the real catalog. Prints totals only.
# Usage: Rscript --no-init-file compare-real.R <copy of the stamp code> <alias>... (from pipsystem)
arguments <- commandArgs(TRUE)
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf)
use_main_library()
pkgload::load_all(arguments[[1L]], quiet = TRUE)
pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
suppressMessages(library(data.table))
place <- function(p, root) sub(paste0(".*/", tolower(basename(root)), "/"), "", tolower(gsub("\\\\", "/", p)))
# pip_master has an old test store inside it. st_init() would write to the share, so register it only
# in memory, with its own root.
test_store <- file.path(.st_alias_get("pip_master")$root, "old_files", "stamp_tst")
.st_alias_register("old_test_store", test_store, ".stamp", file.path(test_store, ".stamp"))
for (a in arguments[-1L]) {
  root <- .st_alias_get(a)$root
  real <- .st_catalog_read(alias = a)
  t0 <- Sys.time()
  built <- .st_catalog_from_folders(a)
  seconds <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  new <- if (is.null(built$catalog)) built else built$catalog
  table_of <- function(x) {
    v <- as.data.table(x$versions)[, .(version_id, artifact_id, content_hash, code_hash, size_bytes, created_at, sidecar_format)]
    v[, file := place(x$artifacts$path, root)[match(artifact_id, x$artifacts$artifact_id)]][, artifact_id := NULL][]
  }
  m <- merge(table_of(real), table_of(new), by = c("file", "version_id"), all = TRUE, suffixes = c(".r", ".n"))
  both <- m[!is.na(created_at.r) & !is.na(created_at.n)]
  differs <- function(f) sum(!mapply(identical, both[[paste0(f, ".r")]], both[[paste0(f, ".n")]]))
  newest <- function(x) { v <- x$versions[.st_newest_first(x$versions)]; v <- v[!duplicated(artifact_id)]
    setNames(v$version_id, place(x$artifacts$path, root)[match(v$artifact_id, x$artifacts$artifact_id)]) }
  nr <- newest(real); nn <- newest(new); shared <- intersect(names(nr), names(nn))
  cat(sprintf("STORE %-12s files %d/%d versions %d/%d only_real=%d only_built=%d hash=%d code=%d size=%d time=%d notes=%d newest_differs=%d pointer_differs=%d numbered=%d parents_differ=%d two_notes_differ=%d both_copies=%d seconds=%.0f\n",
    a, nrow(real$artifacts), nrow(new$artifacts), nrow(real$versions), nrow(new$versions),
    sum(is.na(m$created_at.n)), sum(is.na(m$created_at.r)), differs("content_hash"), differs("code_hash"),
    differs("size_bytes"), differs("created_at"), differs("sidecar_format"), sum(nr[shared] != nn[shared]),
    sum(real$artifacts$latest_version_id[match(shared, place(real$artifacts$path, root))] != nn[shared]),
    sum(!is.na(new$versions$save_number)),
    nrow(built$parents_differ), nrow(built$notes_differ), sum(new$versions$sidecar_format == "both"), seconds))
  if (nrow(built$left_out)) print(built$left_out[, .N, by = .(reason)])
}
