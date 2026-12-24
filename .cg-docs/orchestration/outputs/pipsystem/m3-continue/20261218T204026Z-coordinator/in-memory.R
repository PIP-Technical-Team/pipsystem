# Run from pipsystem. Evaluate only selected pipdata examples and their
# local helper definitions. No folder fixtures, downloads or shared runs.
source("tools/release-run/main-library.R")
use_main_library()
setwd("../pipdata")
library(testthat)
library(data.table)

stopifnot(packageDescription("pipdata", fields = "RemoteSha") ==
            "0491280a7f1176d5376de6befca7a530199478aa")
run_examples <- function(file, titles) {
  tests <- new.env(parent = asNamespace("pipdata"))
  for (name in getNamespaceExports("testthat")) {
    if (startsWith(name, "expect_") || name == "test_that") {
      tests[[name]] <- getExportedValue("testthat", name)
    }
  }
  code <- parse(file.path("tests/testthat", paste0("test-", file, ".R")))
  for (expr in code) {
    if (is.call(expr) && identical(expr[[1L]], as.name("<-")) &&
        is.call(expr[[3L]]) && identical(expr[[3L]][[1L]], as.name("function"))) {
      eval(expr, tests)
    }
  }
  for (title in titles) {
    selected <- Filter(function(expr) {
      is.call(expr) && identical(expr[[1L]], as.name("test_that")) &&
        startsWith(expr[[2L]], title)
    }, as.list(code))
    stopifnot(length(selected) == 1L)
    print(selected[[1L]][[2L]])
    eval(selected[[1L]], tests)
  }
}

run_examples("pd-run-pipeline", c(
  "pipeline pure guards", "a survey not validated now is reported",
  "recoverable clean failure"
))
run_examples("dependency-execution", c(
  "failed units never", "persisted failed deflation",
  "cleared durable clean", "cleared durable metadata",
  "completed validation filter excludes", "only the newest version",
  "the completed validation filter keeps", "a scope set before"
))
run_examples("pipdata_dlw_compare", c(
  "candidate selection is pure", "a new harmonization",
  "authoritative merge", "files without a checksum", "country scope is NULL"
))
run_examples("pipdata_get_gmd", "acquisition orchestrator isolates")
run_examples("pipdata_dlw_process", "validation continuation requires")
run_examples("pipdata_validate_gmd", "authoritative validation state prunes")
