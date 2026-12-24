# Read-only: does the ID of each version in the real catalogs match the facts of its row? Totals only.
# An ID is the hash of the file's identifier, content, code and time. Usage: Rscript seal-real.R (from pipsystem)
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf)
use_main_library(); pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp", quiet = TRUE)
suppressMessages({
  pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
  pipdata:::.pd_register_pipeline_stores(only_missing = TRUE); library(data.table) })
seal <- function(aid, v) vapply(paste(aid, v$content_hash, v$code_hash, v$created_at, sep = "|"),
  secretbase::siphash13, "", USE.NAMES = FALSE)
for (a in c("pip_tm", "aux", "dlw_inv", "piplog", "dlw_meta", "pip_inv", "pip_master", "dlw", "pip", "pip_deflated", "pip_meta", "pip_pc")) {
  real <- .st_catalog_read(alias = a); v <- real$versions; root <- .st_alias_get(a)$root
  path <- real$artifacts$path[match(v$artifact_id, real$artifacts$artifact_id)]
  base <- sub("-[0-9]{10}$", "", v$version_id)
  rel <- sub(paste0(".*/", tolower(basename(root)), "/"), "", tolower(gsub("\\", "/", path, fixed = TRUE)))
  portable <- vapply(rel, secretbase::siphash13, "", USE.NAMES = FALSE)
  absolute <- vapply(path, function(p) secretbase::siphash13(.st_norm_path(p)), "", USE.NAMES = FALSE)
  k <- seal(v$artifact_id, v) == base; p <- seal(portable, v) == base; l <- seal(absolute, v) == base
  cat(sprintf("SEAL %-12s versions %5d  own_id %5d  portable %5d  absolute %5d  none %5d  files_with_none %d\n", a, nrow(v),
    sum(k), sum(p), sum(l), sum(!k & !p & !l), uniqueN(v$artifact_id[!k & !p & !l])))
}
