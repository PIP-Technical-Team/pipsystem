source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp")
stopifnot(startsWith(tempdir(), getwd()))
st_opts_reset()
st_opts(verify_on_load = TRUE)
root <- tempfile()
st_init(root, alias = "review", verbose = FALSE)
source(file.path(Sys.getenv("D"), "R/save_pip.R"))
`%||%` <- rlang::`%||%`
cat("pipload", packageDescription("pipload")$RemoteSha, "\n")
full <- data.frame(x = 1:5)
st_batch_start("review")
cut <- function() {
  real_read <- base::readBin
  first <- TRUE
  testthat::local_mocked_bindings(
    readBin = function(con, what, n, ...) {
      if (inherits(con, "connection") &&
          endsWith(summary(con)$description, "/short.qs2/short.qs2")) {
        if (!first) return(raw())
        first <<- FALSE
        return(real_read(con, what, n = 6L, ...))
      }
      real_read(con, what, n, ...)
    }, .package = "base"
  )
  pd_save_receipt(full, "short", "review")
}
a <- cut()
cat("receipt", a$success, a$error, "batch recorded", st_batch_finish(), "\n")
if (isTRUE(a$success)) {
  pd_revalidate_receipts(data.table::as.data.table(a))
  size <- file.size(file.path(.st_version_dir("short.qs2", a$version_id, "review"), "artifact"))
  cat("revalidated", a$size_bytes, "actual", size, "\n")
  cat("read", tryCatch(nrow(pipload::pip_read("short", version = a$version_id, alias = "review", verbose = FALSE)), error = conditionMessage), "\n")
}
original <- pd_save_receipt(1L, "other", "review")
current <- pd_save_receipt(2L, "other", "review")
force_error <- function() {
  testthat::local_mocked_bindings(
    .st_copy_file = function(...) stop("copy failed"), .package = "stamp"
  )
  pd_save_receipt(1L, "other", "review")
}
st_batch_start("review")
attempt <- force_error()
cat("copy failure success", attempt$success, "skipped", attempt$skipped, "error", attempt$error, "old id", identical(attempt$version_id, original$version_id), "recorded", st_batch_finish(), "\n")
pd_revalidate_receipts(data.table::as.data.table(attempt))
cat("revalidated failed save, latest is still", st_load("other.qs2", version = 0, alias = "review", verbose = FALSE), "\n")
