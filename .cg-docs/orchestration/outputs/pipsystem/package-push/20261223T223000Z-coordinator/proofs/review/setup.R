source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/use-library.R")
suppressMessages({library(data.table); library(testthat); pkgload::load_all(Sys.getenv("PKG","/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/pkg"), quiet=TRUE, helpers=FALSE)})
src <- function(f, stop_at) { ex <- parse(f); for (e in ex) { if (is.call(e) && identical(e[[1]], quote(test_that))) break; eval(e, globalenv()) } }
P <- "/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/pkg/tests/testthat/"
