# No-write check of the processing stage (clean step) for one country.
#
# From the pipsystem root:
#   Rscript --vanilla tools/release-run/process-dry-run.R COL [survey_id ...]
#
# It runs pipdata's real cleaning and its real "record the result" step for
# each validated file of the country, with every function that writes
# replaced in memory:
#   - the lock check        -> nothing (no lock is taken)
#   - saving a file         -> a receipt built in memory, nothing saved
#   - the two list writers  -> a made-up success, nothing saved
#   - publishing the record -> stops with the words REACHED THE LAST WRITE
# A file that reaches the last write passed every check before it.
#
# Limits: it covers the clean step only, not the metadata and price
# adjustment steps, and it checks each file against the state at the start,
# not one after the other as a real run does.
#
# Add --welfare-check-after to try, in memory only, the check "no missing
# welfare value" after the step that drops rows with missing values.

release  <- "20261207"
identity <- "TEST"

arguments <- commandArgs(trailingOnly = TRUE)
welfare_check_after <- "--welfare-check-after" %in% arguments
arguments <- setdiff(arguments, "--welfare-check-after")
if (!length(arguments)) {
  stop("Give one country code, for example COL.", call. = FALSE)
}
country <- toupper(arguments[[1L]])
wanted  <- arguments[-1L]

source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
use_main_library()
invisible(pipfun::setup_working_release(
  release  = release,
  identity = identity,
  main_dir = pipeline_folder,
  verbose  = FALSE
))
suppressMessages(library(data.table))

pd <- asNamespace("pipdata")
message("pipdata installed: ", utils::packageDescription("pipdata")$RemoteSha)

# Replace a pipdata function for this R session only.
replace_in_pipdata <- function(name, value) {
  environment(value) <- pd
  if (bindingIsLocked(name, pd)) {
    unlockBinding(name, pd)
  }
  assign(name, value, envir = pd)
}

state <- new.env()
state$saves <- 0L
state$rows  <- list()

replace_in_pipdata("pd_lease_assert", function(lease) invisible(TRUE))
replace_in_pipdata("pd_manifest_publish", function(...) {
  stop("REACHED THE LAST WRITE")
})

# Stored versions whose content equals `x`. Each stored hash is compared
# with `x` hashed by the method that version recorded (stamp from 0.1.1.9001;
# a version without a method used obj-v1). With an older stamp there is one
# method, so `x` is hashed once.
dry_matching_versions <- function(x, versions) {
  if (!NROW(versions)) {
    return(versions)
  }
  with_methods <- "method" %in% names(formals(stamp::st_hash_obj))
  methods <- versions[["hash_method"]] %||% rep(NA_character_, nrow(versions))
  methods[is.na(methods) | !nzchar(methods)] <- "obj-v1"
  if (!with_methods) {
    methods[] <- "default"
  }
  hashes <- vapply(unique(methods), function(method) {
    if (with_methods) stamp::st_hash_obj(x, method = method)
    else stamp::st_hash_obj(x)
  }, character(1L))
  versions[versions$content_hash == hashes[methods]]
}

# Saving: build the receipt a real save would give, and save nothing. When a
# version with this content is already stored, a real save would skip and
# point at it; otherwise it would add a version.
dry_save <- function(x, id, alias, verbose = FALSE, lease = NULL) {
  state$saves <- state$saves + 1L
  state$rows[[id]] <- nrow(x)
  path <- file.path(stamp::st_alias_get(alias)$root, paste0(id, ".qs2"))
  versions <- tryCatch(
    data.table::as.data.table(stamp::st_versions(path, alias = alias)),
    error = function(e) NULL
  )
  same <- dry_matching_versions(x, versions)
  hash <- if (NROW(same)) same$content_hash[[1L]] else stamp::st_hash_obj(x)
  list(
    alias = alias, artifact = id, path = path,
    version_id = if (NROW(same)) same$version_id[[1L]] else "would-be-new",
    content_hash = hash, skipped = NROW(same) > 0L, success = TRUE,
    error = NA_character_
  )
}
environment(dry_save) <- environment()
if (bindingIsLocked("pd_save_receipt", pd)) {
  unlockBinding("pd_save_receipt", pd)
}
assign("pd_save_receipt", dry_save, envir = pd)

real_revalidate_receipt <- pd$pd_revalidate_receipt
dry_revalidate <- function(receipt) {
  if (identical(receipt$version_id, "would-be-new")) {
    return(invisible(receipt))
  }
  real_revalidate_receipt(receipt)
}
environment(dry_revalidate) <- environment()
if (bindingIsLocked("pd_revalidate_receipt", pd)) {
  unlockBinding("pd_revalidate_receipt", pd)
}
assign("pd_revalidate_receipt", dry_revalidate, envir = pd)

made_up_writer <- function(candidate, lease) {
  list(success = TRUE, version_id = "not-written")
}

if (welfare_check_after) {
  replace_in_pipdata("format_wlf", function(dt) {
    if (!"welfare" %in% colnames(dt)) {
      rlang::abort(
        "Input is missing required column `welfare`.",
        class = c("pipdata_clean_validation_error", "piperr")
      )
    }
    dt[, welfare := as.double(welfare)]
    dt[, welfare := welfare / 365]
    return(dt)
  })
  message("TRIAL: welfare check moved after the drop step (in memory only)")
}

invisible(utils::capture.output(
  pd$.pd_register_pipeline_stores(pipeline_folder, only_missing = TRUE),
  type = "message"
))
valid  <- pipload::load_gmd_valid_inv(verbose = FALSE)
master <- as.data.table(pipload::load_pip_master_inventory(verbose = FALSE))
inv <- pd$.filter_completed_dlw_validation_inventory(valid)
inv <- inv[pd$pd_survey_country(inv$survey_id) %in% country]

execution <- pd$pd_prepare_execution_locked(
  inv = inv,
  master = master,
  context = pd$pd_dependency_context(),
  lease = NULL,
  bootstrap = TRUE,
  verbose = FALSE,
  metadata_measures = c("cpi", "ppp", "pop"),
  strict_bootstrap_selectors = TRUE,
  scope_surveys = inv$survey_id
)
execution <- pd$pd_accept_stage_wave(execution, "clean")
recode_spec <- list(
  spec = pd$load_package_recode_spec(),
  version_id = NA_character_
)
actions <- execution$plan$actions[execution$plan$actions$stage == "clean"]
if (!length(wanted)) {
  wanted <- sort(actions$survey_id)
}

results <- list()
for (id in wanted) {
  started <- Sys.time()
  action  <- actions[actions$survey_id == id]
  inv_row <- inv[inv$survey_id == id]
  outcome <- tryCatch({
    result <- suppressMessages(
      pd$pd_execute_clean(action, inv_row, execution, recode_spec, FALSE)
    )
    if (!isTRUE(result$success)) {
      list(
        where = "clean fails (recorded, run goes on)",
        what = paste(result$condition$code, result$condition$message)
      )
    } else {
      receipts <- result$receipts
      note <- paste0(
        receipts$pip_id,
        ifelse(receipts$skipped, " same content as stored", " new content"),
        ", rows ", unlist(state$rows[receipts$pip_id]),
        collapse = "; "
      )
      stopped <- tryCatch({
        pd$pd_finalize_checkpoint(
          execution, master, "clean", receipts,
          made_up_writer, made_up_writer,
          survey_id = id,
          expected_pip_ids = action$expected_pip_ids[[1L]]
        )
        "finished without reaching the last write"
      }, error = function(e) {
        paste(class(e)[[1L]], conditionMessage(e), e$reason)
      })
      if (grepl("REACHED THE LAST WRITE", stopped, fixed = TRUE)) {
        list(where = "OK", what = note)
      } else {
        list(
          where = "record step fails (would stop the run)",
          what = paste(stopped, "|", note)
        )
      }
    }
  }, error = function(e) {
    list(
      where = "clean fails hard (would stop the run)",
      what = paste(class(e)[[1L]], conditionMessage(e))
    )
  })
  seconds <- round(as.numeric(difftime(Sys.time(), started, units = "secs")))
  cat(sprintf(
    "%-40s %4ss  %s: %s\n",
    id, seconds, outcome$where,
    substr(gsub("\\s+", " ", outcome$what), 1L, 300L)
  ))
  results[[id]] <- data.table(survey_id = id, result = outcome$where)
  gc(verbose = FALSE)
}

cat(
  "\nFiles saved by this script: 0. The save function was replaced; it was",
  "asked", state$saves, "times.\n"
)
print(rbindlist(results)[, .N, keyby = result])
