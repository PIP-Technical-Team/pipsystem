source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp")
stopifnot(startsWith(tempdir(), getwd()))
st_opts_reset()
st_opts(verify_on_load = TRUE)
root <- tempfile()
st_init(root, alias = "review", verbose = FALSE)
st_batch_start("review")
req <- list(
  schema = 1L, path = file.path(root, "failed.rds"), root = TRUE,
  parents = list(), required_components = "calculation",
  components = list(calculation = list(
    hash = "aaaaaaaaaaaaaaaa", algorithm = "siphash13", schema = "test-v1"
  )), semantic_schema = NULL, semantic = list(), format = "rds"
)
st_save(1, "a.rds", alias = "review", verbose = FALSE)
path <- .st_catalog_path("review")
cat("before", file.exists(path), "\n")
out <- st_record_outcome("failed.rds", "failed", req,
  failure = list(class = "external", message = "error"), alias = "review")
cat("after", file.exists(path), "on-disk versions", nrow(.st_read_qs2(path)$versions), "\n")
cat("recorded", st_batch_finish(), "status", st_execution_info("failed.rds", alias = "review")$state, "\n")
second <- tempfile()
st_init(second, alias = "cycle", verbose = FALSE)
st_batch_start("cycle")
workers <- parallel::mclapply(1:2, function(i) {
  path <- paste0("failed", i, ".rds")
  req$path <- file.path(second, path)
  x <- st_record_outcome(path, "failed", req, failure = list(class = "external", message = "error"), alias = "cycle")
  list(id = x$id, notes = st_batch_take())
}, mc.cores = 2L)
st_batch_finish(unlist(lapply(workers, function(x) x$notes), recursive = FALSE))
for (i in 1:2) {
  cat("record", i, "id", workers[[i]]$id, "state", st_execution_info(paste0("failed", i, ".rds"), alias = "cycle")$state, "\n")
}
