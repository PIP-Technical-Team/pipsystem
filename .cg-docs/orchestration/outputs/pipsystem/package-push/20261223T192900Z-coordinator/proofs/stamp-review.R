source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp")
stopifnot(startsWith(tempdir(), getwd()))
st_opts_reset()
st_opts(verify_on_load = TRUE)
root <- tempfile()
st_init(root, alias = "review", verbose = FALSE)
save_one <- function(x, name) st_save(x, name, alias = "review", verbose = FALSE)
load_one <- function(name, version = NULL) {
  st_load(name, alias = "review", version = version, verbose = FALSE)
}
st_batch_start("review")
full <- data.frame(x = 1:5)
short_read <- function() {
  real_read <- base::readBin
  first <- TRUE
  testthat::local_mocked_bindings(
    readBin = function(con, what, n, ...) {
      if (inherits(con, "connection") &&
          endsWith(summary(con)$description, "/short.csv/short.csv")) {
        if (!first) return(raw())
        first <<- FALSE
        return(real_read(con, what, n = 6L, ...))
      }
      real_read(con, what, n, ...)
    }, .package = "base"
  )
  save_one(full, "short.csv")
}
a <- short_read()
print(a$error)
cat("recorded after read cut short", st_batch_finish(), "\n")
vers <- st_versions("short.csv", alias = "review")
print(vers)
cat("live rows", nrow(load_one("short.csv")), "historical rows", nrow(load_one("short.csv", 0)), "hash matches full input", identical(vers$content_hash, st_hash_obj(full)), "\n")
st_batch_start("review")
entry <- save_one(0, "main.rds")
out <- parallel::mclapply(1:2, function(i) {
  save_one(i, paste0("worker", i, ".rds"))
  st_batch_take()
}, mc.cores = 2L)
rows <- c(st_batch_take(), unlist(out, recursive = FALSE))
cat("three saves recorded", st_batch_finish(rows), "main rows", nrow(st_versions("main.rds", alias = "review")), "\n")
st_batch_start("review")
b <- save_one(full, "late.csv")
target <- file.path(.st_version_dir("late.csv", b$version_id, "review"), "artifact")
writeLines(c("x","1","2"), target)
cat("recorded after damage", st_batch_finish(), "rows", nrow(load_one("late.csv", 0)), "\n")
st_batch_start("review")
target <- .st_artifact_path("open.csv", alias = "review")
.st_write_atomic(full, target, function(x, path) {
  writeLines(c("x", "1", "2"), path)
  cat("mid-write rows", nrow(load_one("open.csv")), "latest", st_latest("open.csv", alias = "review"), "\n")
  writeLines(c("3", "4", "5"), path)
})
st_batch_finish()
st_init(tempfile(), alias = "catalog", verbose = FALSE)
old <- st_save(1, "old.rds", alias = "catalog", verbose = FALSE)
st_batch_start("catalog")
new <- st_save(2, "new.rds", alias = "catalog", verbose = FALSE)
hide_once <- function() {
  real_exists <- fs::file_exists
  hidden <- FALSE
  testthat::local_mocked_bindings(
    file_exists = function(path, ...) {
      if (!hidden && endsWith(path, "/catalog.qs2")) {
        hidden <<- TRUE
        return(FALSE)
      }
      real_exists(path, ...)
    }, .package = "fs"
  )
  st_batch_finish()
}
cat("catalog: recorded", hide_once(), "old", st_latest("old.rds", alias = "catalog"), "new", st_latest("new.rds", alias = "catalog"), "old version still on disk", st_load_version("old.rds", old$version_id, alias = "catalog", verbose = FALSE), "\n")
saved <- save_one(9, "kept.rds")
st_batch_start("review")
target <- .st_artifact_path("kept.rds", alias = "review")
miss_once <- function() {
  actual <- base::file.exists
  hidden <- FALSE
  testthat::local_mocked_bindings(
    file.exists = function(...) {
      if (!hidden && identical(as.character(list(...)[[1L]]), as.character(target))) {
        hidden <<- TRUE
        return(FALSE)
      }
      actual(...)
    }, .package = "base"
  )
  .st_write_atomic(10, target, writer = function(...) stop("write failed"), overwrite = TRUE)
}
cat("failure", tryCatch(miss_once(), error = conditionMessage), "live file remains", file.exists(target), "committed", load_one("kept.rds", 0), "\n")
st_batch_finish()
