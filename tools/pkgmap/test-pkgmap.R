# Tests of tools/pkgmap/pkgmap.R on two tiny fake packages, built as git
# repositories in a temporary folder that is removed when each test ends.
# Every name below is made up in this file.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/pkgmap/test-pkgmap.R

suppressPackageStartupMessages(library(testthat))
source("tools/pkgmap/pkgmap.R")


# ---- Fake packages ---------------------------------------------------------

git_in <- function(repo, ...) {
  system2(
    "git",
    c("-C", shQuote(repo), "-c", "user.name=pkgmap-test",
      "-c", "user.email=pkgmap-test@example.invalid", ...),
    stdout = FALSE,
    stderr = FALSE
  )
}

commit_files <- function(repo, files) {
  for (path in names(files)) {
    writeLines(files[[path]], file.path(repo, path))
  }
  git_in(repo, "add", ".")
  git_in(repo, "commit", "--quiet", "-m", "fake")
}

# pkga calls inside itself, pkgb::h explicitly, an importFrom function, a
# function passed as a value, an option and a base function. Branch
# `feature` adds one function and changes another (the variant pkga-v).
make_fake_sources <- function(root) {
  repo_a <- file.path(root, "pkga")
  repo_b <- file.path(root, "pkgb")
  dir.create(file.path(repo_a, "R"), recursive = TRUE)
  dir.create(file.path(repo_b, "R"), recursive = TRUE)
  git_in(repo_a, "init", "--quiet")
  git_in(repo_b, "init", "--quiet")

  commit_files(repo_b, list(
    NAMESPACE = c("export(h)", "export(imported_helper)"),
    "R/b.R" = c("h <- function(x) x", "imported_helper = function(x) x")
  ))
  commit_files(repo_a, list(
    NAMESPACE = c("export(clean_all)", "importFrom(pkgb,imported_helper)"),
    "R/clean.R" = c(
      "#' Clean every row",                   # 1
      "#' @export",                           # 2
      "clean_all <- function(x) {",           # 3
      "  checked <- check_one(x)",            # 4  call pkga::check_one
      "  pkgb::h(x)",                         # 5  call pkgb::h
      "  imported_helper(x)",                 # 6  call pkgb::imported_helper
      "  lapply(x, clean_one)",               # 7  ref pkga::clean_one
      "  getOption(\"pkga.verbose\")",        # 8  option
      "  paste(\"done\", checked)",           # 9  base: no edge
      "}",
      "",
      "check_one <- function(x) x",
      "",
      "clean_one <- function(y) y"
    )
  ))
  git_in(repo_a, "checkout", "--quiet", "-b", "feature")
  commit_files(repo_a, list(
    "R/new.R" = c("brand_new <- function() clean_one(1)",
                  "check_one <- function(x) x + 1")
  ))
  git_in(repo_a, "checkout", "--quiet", "-")
  writeLines("check_one <- NULL", file.path(repo_a, "R", "scratch.R"))

  sources <- data.table(
    source_id = c("pkga", "pkga-v", "pkgb"),
    package = c("pkga", "pkga", "pkgb"),
    repo_path = c(repo_a, repo_a, repo_b),
    ref = c("HEAD", "feature", "HEAD"),
    variant_of = c("", "pkga", ""),
    note = ""
  )
  return(sources)
}

build_quietly <- function(sources, output_dir) {
  result <- NULL
  invisible(capture.output(result <- build_map(sources, output_dir)))
  return(result)
}

count_edges <- function(edges, target_package, target_fun, edge_kind) {
  nrow(edges[from_source == "pkga" & from_fun == "clean_all" &
               to_package == target_package & to_fun == target_fun &
               kind == edge_kind])
}


# ---- Tests -----------------------------------------------------------------

test_that("each kind of edge appears exactly once", {
  root <- withr::local_tempdir()
  result <- build_quietly(make_fake_sources(root), file.path(root, "map"))
  edges <- result$edges

  expect_equal(count_edges(edges, "pkga", "check_one", "call"), 1L)
  expect_equal(count_edges(edges, "pkgb", "h", "call"), 1L)
  expect_equal(count_edges(edges, "pkgb", "imported_helper", "call"), 1L)
  expect_equal(count_edges(edges, "pkga", "clean_one", "ref"), 1L)
  expect_equal(count_edges(edges, "option", "pkga.verbose", "option"), 1L)
  expect_equal(edges[from_source == "pkga" & from_fun == "clean_all", .N], 5L)
  expect_equal(edges[from_source == "pkga" & to_fun == "check_one", line], 4L)
})

test_that("base calls and local names make no edge", {
  root <- withr::local_tempdir()
  result <- build_quietly(make_fake_sources(root), file.path(root, "map"))

  expect_equal(nrow(result$edges[to_fun %in% c("paste", "lapply")]), 0L)
  expect_equal(nrow(result$edges[to_fun %in% c("checked", "x")]), 0L)
  expect_equal(result$unresolved[["pkga"]], 0L)
  clean_all <- result$functions[source_id == "pkga" & name == "clean_all"]
  expect_equal(clean_all$uses_other, "base")
  expect_equal(clean_all$exported, "yes")
  expect_equal(clean_all$title, "Clean every row")
  expect_equal(clean_all$args, "x")
})

test_that("the committed version is mapped and dirty R files are flagged", {
  root <- withr::local_tempdir()
  result <- build_quietly(make_fake_sources(root), file.path(root, "map"))

  expect_false("R/scratch.R" %in% result$functions$file)
  expect_equal(result$lock[source_id == "pkga", uncommitted_R_changes], TRUE)
  expect_equal(result$lock[source_id == "pkgb", uncommitted_R_changes], FALSE)
  expect_true(is.na(result$lock[source_id == "pkga-v",
                                uncommitted_R_changes]))
})

test_that("the variant page lists only new and changed functions", {
  root <- withr::local_tempdir()
  build_quietly(make_fake_sources(root), file.path(root, "map"))
  page <- readLines(file.path(root, "map", "pkga-v.md"))

  expect_true(any(grepl("**new** `brand_new`", page, fixed = TRUE)))
  expect_true(any(grepl("**changed** `check_one`", page, fixed = TRUE)))
  expect_false(any(grepl("`clean_one` line", page, fixed = TRUE)))
  expect_true(any(grepl("calls: `pkga::clean_one` (1)", page, fixed = TRUE)))
})

test_that("two builds of the same commits are byte-identical", {
  root <- withr::local_tempdir()
  sources <- make_fake_sources(root)
  build_quietly(sources, file.path(root, "first"))
  build_quietly(sources, file.path(root, "second"))
  first <- list.files(file.path(root, "first"), full.names = TRUE)
  second <- list.files(file.path(root, "second"), full.names = TRUE)

  expect_equal(basename(first), basename(second))
  expect_equal(unname(tools::md5sum(first)), unname(tools::md5sum(second)))
})
