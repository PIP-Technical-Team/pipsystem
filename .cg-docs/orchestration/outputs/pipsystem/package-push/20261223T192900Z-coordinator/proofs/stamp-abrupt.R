source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp")
stopifnot(startsWith(tempdir(), getwd()))
st_opts_reset()
st_opts(verify_on_load = TRUE)
root <- commandArgs(trailingOnly = TRUE)[[1L]]
st_init(root, alias = "crash", verbose = FALSE)
modern_save <- function(value) {
  req <- list(
    schema = 1L, path = file.path(root, "modern.rds"), root = TRUE,
    parents = list(), required_components = "calculation",
    components = list(calculation = list(
      hash = "aaaaaaaaaaaaaaaa", algorithm = "siphash13", schema = "test-v1"
    )), semantic_schema = NULL, semantic = list(), format = "rds"
  )
  st_save(value, "modern.rds", request = req, alias = "crash", verbose = FALSE)
}
if (length(commandArgs(trailingOnly = TRUE)) == 1L) {
  modern_save(1)
  st_save(1, "old.rds", alias = "crash", verbose = FALSE)
  st_batch_start("crash")
  modern_save(2)
  st_save(2, "old.rds", alias = "crash", verbose = FALSE)
  .st_write_atomic(data.frame(x = 1:5), .st_artifact_path("interrupted.csv", "crash"),
    function(obj, path) {
      writeLines(c("x", "1", "2"), path)
      quit(save = "no", status = 0L, runLast = FALSE)
    })
} else {
  for (name in c("modern.rds", "old.rds", "interrupted.csv")) {
    cat(name, "live", unlist(st_load(name, alias = "crash", verbose = FALSE)),
      "committed", tryCatch(st_load(name, alias = "crash", version = 0, verbose = FALSE),
        error = function(e) "none"), "\n")
  }
  cat("retry modern", tryCatch(modern_save(2)$version_id, error = conditionMessage), "\n")
  cat("retry old", st_save(2, "old.rds", alias = "crash", verbose = FALSE)$version_id, "\n")
}
