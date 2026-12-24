# Tests of tools/release-run/run-release.R: a failure in any stage is told at
# the end, and the run goes on. The real script runs in a temporary folder with
# small stand-in packages; no drive, no GitHub, no real data. macOS only,
# because the script starts each stage with caffeinate.
#
# From the pipsystem root:
#   Rscript --no-init-file tests/release-run/test-run-release.R

suppressPackageStartupMessages(library(testthat))

DRIVE_LOST <- 75L
SOME_FAILED <- 76L
CHAIN <- c("aux", "download", "validate", "process", "estimates", "record")
# The stages that read and write only our own drive get one second try.
OWN_DRIVE <- c("validate", "process", "estimates")


# ---- Stand-in packages -----------------------------------------------------

# Each stand-in returns what the real function returns, cut to the parts the
# script reads. FAKE_CALLS is a file that gets one line per call. These name the
# stages that go wrong: FAKE_FAILS (some surveys fail), FAKE_STOPS (an error)
# and FAKE_LOSES_DRIVE (the drive goes away, then an error). With
# FAKE_PASSES_LATER they go wrong only the first time.
stand_ins <- list(

  pipfun = '
    called <- function(stage) {
      cat(stage, "\\n", sep = "", file = Sys.getenv("FAKE_CALLS"), append = TRUE)
      is_first <- sum(readLines(Sys.getenv("FAKE_CALLS")) == stage) == 1L
      goes_wrong <- function(how) {
        named <- stage %in% strsplit(Sys.getenv(how), ",")[[1L]]
        named && (is_first || !nzchar(Sys.getenv("FAKE_PASSES_LATER")))
      }
      if (goes_wrong("FAKE_LOSES_DRIVE")) {
        unlink(Sys.getenv("FAKE_ROOT"), recursive = TRUE)
        stop("the folder does not exist")
      }
      if (goes_wrong("FAKE_STOPS")) {
        stop("a real error")
      }
      goes_wrong("FAKE_FAILS")
    }
    setup_working_release <- function(...) invisible(NULL)
    get_pip_folders <- function(...) Sys.getenv("FAKE_ROOT")
    log_init <- function(...) invisible(NULL)
    # The real log names a dataset once per step that failed.
    log_get <- function(name) {
      if (name != "pipaux_update_log") stop("no log")
      failed <- "aux" %in% strsplit(Sys.getenv("FAKE_FAILS"), ",")[[1L]]
      event <- if (failed) c("info", "error", "error") else "info"
      log <- data.frame(event = event, message = "made up")
      log$logmeta <- lapply(event, function(x) list(measure = "cpi"))
      log
    }',

  pipaux = '
    update_aux_measures <- function(...) {
      pipfun::called("aux")
      invisible(NULL)
    }',

  pipload = '
    pip_read <- function(...) data.frame(Country_code = c("AAA", "BBB"))',

  pipdata = '
    pd_completeness_report <- function(...) data.frame()
    pipdata_dlw_process <- function(get_dlw_data, ...) {
      stage <- if (get_dlw_data) "download" else "validate"
      failed <- pipfun::called(stage)
      unsaved <- identical(Sys.getenv("FAKE_LIST_NOT_SAVED"), stage)
      outcome <- if (unsaved) "failed" else if (failed) "partial" else "success"
      part <- list(
        outcome = outcome,
        summary = list(
          n_failed = as.integer(failed),
          surveys_valid = "AAA", surveys_invalid = character(),
          surveys_failed = if (failed) "BBB" else character()
        ),
        failures = data.frame()
      )
      off <- list(outcome = "not_run", summary = list(reason = "disabled"))
      list(
        outcome = outcome,
        acquisition = if (get_dlw_data) part else off,
        validation = if (get_dlw_data) off else part
      )
    }
    pd_run_pipeline <- function(...) {
      failed <- pipfun::called("process")
      structure(
        list(terminal = FALSE, counts = list(failed = as.integer(failed))),
        class = "pipdata_pipeline_result"
      )
    }
    pd_survey_estimates <- function(...) {
      failed <- pipfun::called("estimates")
      list(
        tables = data.table::data.table(estimate = "gini"),
        files = data.table::data.table(
          pip_id = c("AAA", "BBB"), estimate = "gini",
          status = c("calculated", if (failed) "failed" else "current"),
          message = NA_character_
        )
      )
    }
    pd_release_record <- function(...) {
      pipfun::called("record")
      list(
        version_id = "v1", skipped = FALSE, record = data.frame(),
        pfw_without_files = data.frame(),
        files_without_estimates = data.frame()
      )
    }'
)

make_stand_in <- function(package, code, folder) {
  source_folder <- file.path(folder, package)
  dir.create(file.path(source_folder, "R"), recursive = TRUE)
  writeLines(
    c(
      paste("Package:", package), "Version: 0.0.1", "Title: Stand-In",
      "Description: Made up for a test.", "License: none",
      "Author: none", "Maintainer: none <none@example.org>"
    ),
    file.path(source_folder, "DESCRIPTION")
  )
  writeLines("exportPattern(\".\")", file.path(source_folder, "NAMESPACE"))
  writeLines(code, file.path(source_folder, "R", "code.R"))

  return(source_folder)
}

# A copy of the script in a folder where the files it sources are stand-ins.
work <- tempfile("run-release-")
library_folder <- file.path(work, "library")
dir.create(library_folder, recursive = TRUE)
dir.create(file.path(work, "tools/release-run"), recursive = TRUE)
dir.create(file.path(work, "experiments/one-survey"), recursive = TRUE)
# The one change in the copy: it does not wait before the second try.
script <- readLines("tools/release-run/run-release.R")
wait_line <- which(script == "drive_wait_seconds <- 300")
stopifnot(length(wait_line) == 1L)
script[wait_line] <- "drive_wait_seconds <- 0"
writeLines(script, file.path(work, "tools/release-run/run-release.R"))
writeLines(
  c(
    sprintf("main_library <- \"%s\"", library_folder),
    "use_main_library <- function() .libPaths(c(main_library, .libPaths()))"
  ),
  file.path(work, "tools/release-run/main-library.R")
)
# Like the real one, it connects the drive again when it is not there.
writeLines(
  "read_pip_main <- function(...) {
    dir.create(Sys.getenv(\"FAKE_ROOT\"), showWarnings = FALSE)
    Sys.getenv(\"FAKE_ROOT\")
  }",
  file.path(work, "experiments/one-survey/local-root.R")
)
sources <- mapply(
  make_stand_in, names(stand_ins), stand_ins,
  MoreArgs = list(folder = file.path(work, "sources"))
)
installed <- system2(
  file.path(R.home("bin"), "R"),
  c("CMD", "INSTALL", "--no-docs", "--no-test-load",
    paste0("--library=", library_folder), sources),
  stdout = FALSE, stderr = FALSE
)
stopifnot(installed == 0L)

# Run the script. Returns its exit status, its output and the stages called.
run_release <- function(stage, fails = "", ...) {
  calls <- tempfile("calls-", work)
  file.create(calls)
  withr::local_dir(work)
  withr::local_envvar(
    FAKE_ROOT = file.path(work, "drive"), FAKE_CALLS = calls,
    FAKE_FAILS = fails,
    GITHUB_PAT = "made-up", ...
  )
  output <- suppressWarnings(system2(
    "Rscript", c("--no-init-file", "tools/release-run/run-release.R", stage),
    stdout = TRUE, stderr = TRUE
  ))
  status <- attr(output, "status")

  return(list(
    status = if (is.null(status)) 0L else status,
    output = paste(output, collapse = "\n"),
    calls = readLines(calls)
  ))
}


# ---- Tests -----------------------------------------------------------------

test_that("a chain without failures ends as a success", {
  run <- run_release("all")

  expect_identical(run$status, 0L)
  expect_identical(unique(run$calls), CHAIN)
  expect_no_match(run$output, "with failures")
})

for (failing in setdiff(CHAIN, "record")) {
  test_that(paste("failures in", failing, "are told; the chain goes on"), {
    run <- run_release("all", fails = failing)

    expect_identical(run$status, SOME_FAILED)
    expect_identical(unique(run$calls), CHAIN)
    expect_match(
      run$output,
      paste0("Finished, with failures in: ", failing, "\\.")
    )
    # Validation has one call per try, because both made-up countries are in
    # one group.
    expect_identical(
      sum(run$calls == failing),
      if (failing %in% OWN_DRIVE) 2L else 1L
    )
  })
}

test_that("one stage alone tells its failures too", {
  run <- run_release("estimates", fails = "estimates")

  expect_identical(run$status, SOME_FAILED)
  expect_match(run$output, "Stage 'estimates' finished, with 1 failed\\.")
})

test_that("a dataset that failed in several steps counts once", {
  run <- run_release("aux", fails = "aux")

  expect_match(run$output, "Stage 'aux' finished, with 1 failed\\.")
})

test_that("the stages that failed are named together", {
  run <- run_release("all", fails = "download,estimates")

  expect_identical(run$status, SOME_FAILED)
  expect_match(run$output, "with failures in: download, estimates\\.")
})

for (own in OWN_DRIVE) {
  test_that(paste("what passes the second time in", own, "is no failure"), {
    run <- run_release(own, fails = own, FAKE_PASSES_LATER = "yes")

    expect_identical(run$status, 0L)
    expect_identical(run$calls, c(own, own))
  })

  test_that(paste("a drive lost once in", own, "gets one second try"), {
    run <- run_release(own, FAKE_LOSES_DRIVE = own, FAKE_PASSES_LATER = "yes")

    expect_identical(run$status, 0L)
    expect_identical(run$calls, c(own, own))
  })

  test_that(paste("a drive lost twice in", own, "ends the run"), {
    run <- run_release(own, FAKE_LOSES_DRIVE = own)

    expect_identical(run$status, DRIVE_LOST)
    expect_identical(run$calls, c(own, own))
    expect_match(run$output, "drive was lost\\. Give the same command again")
  })
}

test_that("a lost drive gives the other stages no second try", {
  for (other in setdiff(CHAIN, OWN_DRIVE)) {
    run <- run_release(other, FAKE_LOSES_DRIVE = other)

    expect_identical(run$status, DRIVE_LOST)
    expect_identical(run$calls, other)
  }
})

test_that("a real error stops the chain at once", {
  for (stopping in CHAIN) {
    run <- run_release("all", FAKE_STOPS = stopping)

    expect_false(run$status %in% c(0L, DRIVE_LOST, SOME_FAILED))
    expect_identical(run$calls, CHAIN[seq_len(match(stopping, CHAIN))])
    expect_match(run$output, "a real error")
    expect_no_match(run$output, "Give the same command again")
  }
})

test_that("check names the packages that are not installed", {
  run <- run_release("check")

  expect_false(run$status == 0L)
  expect_match(run$output, "Not installed: stamp, dlw, pipster\\.")
})

test_that("a download whose list was not saved is a failure", {
  run <- run_release("download", FAKE_LIST_NOT_SAVED = "download")

  expect_identical(run$status, SOME_FAILED)
})

unlink(work, recursive = TRUE)
