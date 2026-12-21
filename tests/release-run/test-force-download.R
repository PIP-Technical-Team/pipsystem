# Made-up listings and saves only. No release setup, shared files or DLW.
#
# From the pipsystem root:
#   Rscript --vanilla tests/release-run/test-force-download.R

suppressPackageStartupMessages(library(testthat))
source("tools/release-run/force-download.R")

run_fake <- function(ids, strict = TRUE, skip = FALSE, fail = FALSE) {
  listing <- data.table::data.table(
    FileName = c("AAA.dta", "bbb.DTA", "AAA.dta", "CCC.dta", "CCC.dta"),
    data_available = c("Yes", "Yes", "No", "Yes", "Yes")
  )
  calls <- character()
  reads <- character()
  normalize <- function(row, source) {
    stopifnot(identical(source, "local"), nrow(row) == 1L)
    row[, normalized := TRUE]
  }
  acquire <- function(row, verbose) {
    stopifnot(verbose, row$normalized, row$data_available == "Yes")
    cat("private worker output\n")
    calls <<- c(calls, row$FileName)
    list(success = !fail, failure = list(phase = "save"))
  }
  latest <- function(file, alias) {
    stopifnot(alias == "dlw")
    written <- paste0(tolower(tools::file_path_sans_ext(calls)), ".qs2")
    if (!skip && file %in% written) "new" else "old"
  }
  read_back <- function(file, version, before) {
    stopifnot(version == "new", before == "old")
    reads <<- c(reads, file)
    list(strict = strict, size = "3 x 2", same = TRUE)
  }

  output <- capture.output(
    code <- force_downloads(ids, listing, normalize, acquire, latest, read_back)
  )
  return(list(code = code, output = output, calls = calls, reads = reads))
}

test_that("available rows are downloaded in order and checked by version", {
  run <- run_fake(c("aaa", "BBB"))
  expect_identical(run$calls, c("AAA.dta", "bbb.DTA"))
  expect_identical(run$reads, c("aaa.qs2", "bbb.qs2"))
  expect_identical(run$code, 0L)
  expect_false(any(grepl("private", run$output)))
  expect_equal(sum(grepl("^done .*new=new .*strict=TRUE .*3 x 2 .*same_as_before=TRUE", run$output)), 2)
})

test_that("missing and duplicate matches fail without blocking the next ID", {
  run <- run_fake(c("DDD", "CCC", "AAA"))
  expect_identical(run$calls, "AAA.dta")
  expect_match(run$output[1], "failed .*not listed")
  expect_match(run$output[2], "failed .*ambiguous")
  expect_match(run$output[3], "^done")
  expect_identical(run$code, 1L)
})

test_that("a failed strict check keeps the version and size in the report", {
  run <- run_fake("AAA", strict = FALSE)
  expect_match(run$output[1], "failed .*new=new .*strict=FALSE .*3 x 2")
  expect_identical(run$code, 1L)
})

test_that("skipped and failed saves never verify an old version", {
  skipped <- run_fake("AAA", skip = TRUE)
  expect_match(skipped$output[1], "failed .*save skipped .*new=NA")
  expect_length(skipped$reads, 0L)
  expect_identical(skipped$code, 1L)
  failed <- run_fake("BBB", fail = TRUE)
  expect_match(failed$output[1], "failed .*save ")
  expect_length(failed$reads, 0L)
  expect_identical(failed$code, 1L)
})

test_that("empty lists stop before any lookup", {
  expect_error(run_fake(character()), "Empty survey list")
  expect_error(run_fake(c("", "  ")), "Empty survey list")
})
