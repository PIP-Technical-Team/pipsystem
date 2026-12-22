# Trial of path 1 on the price adjustment stage (deflate). Made-up surveys,
# temporary folders. For each case: what does the older engine redo, and what
# does stamp say must run, given the same description of each file (its named
# inputs and its code)? Nothing in either package is changed.
# Usage, from pipsystem:
#   Rscript price-adjustment-trial.R <helper.R> [pipdata source folder]
source("tools/release-run/main-library.R")
use_main_library()
suppressMessages({library(testthat); library(data.table)})
arguments <- commandArgs(trailingOnly = TRUE)
if (length(arguments) > 1L) {
  suppressMessages(pkgload::load_all(
    arguments[[2L]], helpers = FALSE, export_all = FALSE, quiet = TRUE
  ))
}
pd <- asNamespace("pipdata")
message("pipdata: ", if (length(arguments) > 1L) arguments[[2L]] else
  utils::packageDescription("pipdata")$RemoteSha)
message("stamp: ", utils::packageDescription("stamp")$RemoteSha)

# --- The bridge under trial: pipdata describes, stamp decides --------------
# Upstream files count by version and content; price tables by the content of
# the rows the survey uses (the older engine's own rule).
sha <- function(x) digest::digest(x, algo = "sha256", serialize = FALSE)
describe <- function(row, store) {
  inputs <- row$input_rows[[1L]][name != "canonical"]
  if (!nrow(inputs)) {
    return(NULL)
  }
  values <- inputs[, fifelse(
    startsWith(name, "aux_"), content_hash,
    paste(version_id, content_hash, sep = ":")
  )]
  values <- c(calculation = row$code_hash[[1L]], setNames(values, inputs$name))
  list(
    schema = 1L,
    path = file.path(store, paste0(row$entity_id[[1L]], ".rds")),
    root = TRUE, parents = list(),
    required_components = names(values),
    components = lapply(as.list(values), function(value) list(
      hash = sha(value), algorithm = "sha256", schema = "pipdata-input-v1"
    )),
    semantic_schema = NULL, semantic = list(), format = "rds"
  )
}

# --- One session: the older engine and stamp side by side ------------------
# The made-up stores last as long as the calling frame, so the caller's is used.
new_session <- function(frame = parent.frame()) {
  force(frame)
  helper <- new.env(parent = pd)
  sys.source(arguments[[1L]], envir = helper)
  store <- tempfile("trial-store-")
  dir.create(store)
  alias <- basename(store)
  s <- new.env()
  s$helper <- helper
  s$store <- store
  s$fixture <- do.call(helper$c4_pipeline_fixture, list(), envir = frame)
  stamp::st_init(store, alias = alias, verbose = FALSE)
  s$run <- function(..., fail = NULL, fail_class = "stamp_deterministic_failure") {
    seen <- new.env()
    real <- pd$pd_snapshot_current
    old <- testthat::with_mocked_bindings(
      helper$c4_pipeline_run(
        s$fixture, ...,
        recoverable_stage = if (!is.null(fail)) "deflate",
        recoverable_entity = fail
      ),
      pd_snapshot_current = function(snapshot) {
        seen$current <- real(snapshot)
        seen$current
      },
      .package = "pipdata"
    )
    rows <- seen$current[stage == "deflate"]
    requests <- Filter(Negate(is.null), lapply(
      seq_len(nrow(rows)), function(i) describe(rows[i], store)
    ))
    plan <- stamp::st_plan_rebuild(
      vapply(requests, `[[`, "", "path"),
      include_targets = TRUE, requests = requests
    )
    name_of <- function(path) sub("[.]rds$", "", basename(path))
    done <- stamp::st_rebuild(plan, rebuild_fun = function(path, parents) {
      if (name_of(path) %in% fail) {
        rlang::abort("Made-up failure.", class = fail_class)
      }
      list(x = data.frame(id = name_of(path), at = runif(1L)), format = "rds")
    })
    list(
      old = sort(unique(old$counters$workers$deflate)),
      new = sort(name_of(plan$path[plan$decision == "run"])),
      why = paste(sort(unique(plan$reason[plan$decision != "skip"])),
                  collapse = ", ")
    )
  }
  s$file <- function(id) {
    found <- list.files(store, pattern = paste0("^", id, "[.]rds$"),
                        recursive = TRUE, full.names = TRUE)
    found[!dir.exists(found) & !grepl("/versions/|/stmeta/", found)]
  }
  s
}

col_2018 <- c("COL_2018_GEIH_CON_ALL", "COL_2018_GEIH_INC_ALL")
col_2019 <- "COL_2019_GEIH_INC_ALL"
per_2018 <- "PER_2018_ENAHO_INC_ALL"
everyone <- sort(c(col_2018, col_2019, per_2018))
results <- list()
add <- function(case, right, run) {
  short <- function(x) if (length(x)) paste(length(x), "file(s)") else "none"
  results[[length(results) + 1L]] <<- data.table(
    case = case, should_redo = short(right),
    older_engine = if (identical(run$old, sort(right))) "right" else
      paste("WRONG:", short(run$old)),
    stamp = if (identical(run$new, sort(right))) "right" else
      paste("WRONG:", short(run$new)),
    stamp_reason = run$why
  )
}
change_code <- function(s, stage, part) s$helper$c4_pipeline_change_code(
  s$fixture, stage, part, paste0(stage, "-v2"))
change_aux <- function(s, table, change) s$helper$c4_pipeline_change_aux(
  s$fixture, table, change)

simple <- list(
  "nothing changed" = list(character(), function(s) NULL),
  "CPI value of COL 2018 changed" = list(col_2018, function(s) change_aux(
    s, "cpi", function(x) x[
      year == 2018L & survey_acronym == "GEIH", cpi_value := cpi_value + 1][])),
  "CPI row no survey uses changed" = list(character(), function(s) change_aux(
    s, "cpi", function(x) {
      extra <- copy(x[1L]); extra[, `:=`(country_code = "ZWE")]
      rbindlist(list(x, extra))
    })),
  "new download of COL 2019" = list(col_2019, function(s) s$fixture$inv[
    surveyid_year == 2019L, `:=`(latest_version_id = "dlw-2019-v2",
                                 content_hash = "dlw-2019-h2")]),
  "cleaning code changed" = list(everyone, function(s)
    change_code(s, "clean", "pd_execute_clean")),
  "metadata code changed" = list(everyone, function(s)
    change_code(s, "metadata", "pd_execute_metadata")),
  "price adjustment code changed" = list(everyone, function(s)
    change_code(s, "deflate", "pd_execute_deflate"))
)

test_that("trial", {
  for (case in names(simple)) {
    s <- new_session()
    s$run()                       # stamp's first build: the starting point
    simple[[case]][[2L]](s)
    add(case, simple[[case]][[1L]], s$run())
    add(paste0("  ... and run again"), character(), s$run())
  }

  s <- new_session(); s$run()
  change_code(s, "deflate", "pd_execute_deflate")
  add("code changed, run Colombia only", c(col_2018, col_2019),
      s$run(countries = "COL"))
  add("  ... then run Peru", per_2018, s$run(countries = "PER"))
  add("  ... then run all", character(), s$run())

  s <- new_session(); s$run()
  s$fixture$hidden$pip_deflated <- col_2019
  unlink(s$file(col_2019))
  add("saved file missing (COL 2019)", col_2019, s$run())

  # Peru fails; its input and code do not change; then the code changes.
  s <- new_session(); s$run()
  change_aux(s, "cpi", function(x) x[
    survey_acronym == "ENAHO", cpi_value := cpi_value + 1][])
  add("CPI of Peru changed, and Peru fails", per_2018, s$run(fail = per_2018))
  add("  ... same error, nothing changed: wait", character(),
      s$run(fail = per_2018))

  s <- new_session(); s$run()
  change_aux(s, "cpi", function(x) x[
    survey_acronym == "ENAHO", cpi_value := cpi_value + 1][])
  s$run(fail = per_2018, fail_class = "stamp_external_failure")
  add("outside service failed: try again next run", per_2018, s$run())

  # After a failure the price is corrected. Two kinds of error: one the code
  # recognises as certain to repeat, and one it does not recognise.
  for (kind in c("stamp_deterministic_failure", "some_other_error")) {
    s <- new_session(); s$run()
    fix_cpi <- function(x) x[
      survey_acronym == "ENAHO", cpi_value := cpi_value + 1][]
    change_aux(s, "cpi", fix_cpi)
    s$run(fail = per_2018, fail_class = kind)
    change_aux(s, "cpi", fix_cpi)
    add(paste0("failed (", if (startsWith(kind, "stamp")) "known" else
      "unrecognised", " error), then CPI corrected"), per_2018, s$run())
  }
  succeed()
})
options(width = 200L)
print(rbindlist(results), nrows = 100L)
