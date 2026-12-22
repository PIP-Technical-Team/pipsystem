# Made-up surveys, temporary folder only. Question: after the code of a stage
# changes and only Colombia is run, does the older engine still see that Peru
# was built with the old code? Usage: Rscript partial-code-change.R <helper.R>
source("tools/release-run/main-library.R")
use_main_library()
suppressMessages({library(testthat); library(data.table)})
helper <- commandArgs(trailingOnly = TRUE)[[1L]]
message("pipdata ", utils::packageDescription("pipdata")$RemoteSha)

try_stage <- function(stage, component, first) {
  local_env <- new.env(parent = asNamespace("pipdata"))
  sys.source(helper, envir = local_env)
  environment(body_fun) <- local_env
  body_fun(stage, component, first)
}
body_fun <- function(stage, component, first) {
  fixture <- c4_pipeline_fixture()
  # Control: before any change nothing is out of date.
  start <- c4_pipeline_run(fixture)
  c4_pipeline_change_code(fixture, stage, component, paste0(stage, "-v2"))
  col <- if (first) c4_pipeline_run(fixture, countries = "COL")
  per <- c4_pipeline_run(fixture, countries = "PER")
  count <- function(run) if (is.null(run)) NA else
    length(run$counters$workers[[stage]])
  data.table::data.table(
    stage = stage, colombia_first = first,
    start_work = sum(lengths(start$counters$workers)),
    colombia_redone = count(col), peru_redone = count(per)
  )
}
test_that("reproduction", {
  parts <- c(clean = "pd_execute_clean", deflate = NA, metadata = NA)
  local_env <- new.env(parent = asNamespace("pipdata"))
  sys.source(helper, envir = local_env)
  known <- local_env$c4_pipeline_fingerprints()$components
  for (stage in names(parts)) {
    this <- stage
    parts[[stage]] <- known$component[known$stage == this][[1L]]
  }
  rows <- list()
  for (stage in names(parts)) for (first in c(FALSE, TRUE)) {
    rows[[length(rows) + 1L]] <- try_stage(stage, parts[[stage]], first)
  }
  print(rbindlist(rows))
  succeed()
})
