# One-off repair: move downloads saved in the datalibweb client's own layout
# into the layout the pipeline reads.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/release-run/repair-downloads.R <list> [force]
#
# <list> is a text file with one survey file ID per line (no extension), for
# example COL_2024_GEIH_V01_M_V01_A_GMD_GPWG.
#
# `force` makes stamp record a version even when the table equals what is
# already in the folder. It is for a file whose earlier save stopped half
# way: the file was written but its version was never recorded, so stamp
# skips the save as "unchanged" and then cannot name the kept version.
#
# Why: the download run of 2026-12-08 used pipdata before it saved downloads
# itself. dlw saved each file in the shared `dlw_data` folder with the `pins`
# package (<NAME>.qs2/<timestamp id>/<NAME>.qs2). Validation and the pipeline
# load downloads through stamp, alias "dlw", under the lower-case name.
#
# For each ID, in this order, so nothing is removed before its copy is proven:
#   1. read the table from the pins copy, as dlw returns it;
#   2. save it through stamp, exactly as pipdata's download stage now does;
#   3. load it back with the pipeline's reader and compare size and columns;
#   4. remove the pins copy.
# An ID that fails a step is reported and left as it is.
#
# A folder that pins created keeps its upper-case name: the share refuses a
# folder rename from macOS ("Permission denied"), and it does not distinguish
# case, so the file loads under the lower-case name all the same.

release  <- "20261207"
identity <- "TEST"

arguments <- commandArgs(trailingOnly = TRUE)
stopifnot(length(arguments) >= 1L)
survey_ids <- readLines(arguments[[1L]]) |>
  trimws()
survey_ids <- survey_ids[nzchar(survey_ids)]
force_save <- identical(arguments[2L], "force")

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

if (force_save) {
  stamp::st_opts(versioning = "timestamp")
}

downloads_folder <- pipfun::get_pip_folders("dlw_data", verbose = FALSE)
downloads_alias  <- "dlw"
board            <- pins::board_folder(downloads_folder)

# Folder names as they are on disk; the share does not distinguish case.
on_disk <- list.files(downloads_folder)
pins_version_pattern <- "^[0-9]{8}T[0-9]{6}Z-[0-9a-f]{5}$"

repair_one <- function(survey_id) {
  artifact_id <- paste0(tolower(survey_id), ".qs2")
  folder_name <- on_disk[tolower(on_disk) == artifact_id]
  if (length(folder_name) != 1L) {
    return(list(status = "failed", step = "find", note = "no single folder"))
  }
  folder <- file.path(downloads_folder, folder_name)

  versions <- list.files(folder)
  versions <- versions[grepl(pins_version_pattern, versions)]
  versions <- versions[
    file.exists(file.path(folder, versions, "data.txt"))
  ]
  if (length(versions) == 0L) {
    return(list(status = "nothing to do", step = "find", note = ""))
  }
  if (length(versions) > 1L) {
    return(list(status = "failed", step = "find", note = "several pins copies"))
  }

  # 1. The table, as dlw returns it after a download.
  downloaded <- pins::pin_read(board, folder_name, version = versions) |>
    data.table::setDT()

  # 2. Saved as pipdata's download stage saves it. `verbose = TRUE` because
  #    stamp turns a failed save into a warning and a result with no version,
  #    and shows that warning only when verbose.
  saved <- pipload::pip_write(
    x       = downloaded,
    id      = artifact_id,
    alias   = downloads_alias,
    verbose = TRUE
  )
  has_version <- !is.null(saved$version_id) && nzchar(saved$version_id)
  if (!has_version && !isTRUE(saved$skipped)) {
    return(list(status = "failed", step = "save", note = "no version"))
  }

  # 3. Read back with the pipeline's own reader.
  loaded <- pipload::load_dlw_data(
    id_name = tolower(survey_id),
    verbose = FALSE
  )
  same <- identical(dim(loaded), dim(downloaded)) &&
    identical(names(loaded), names(downloaded))
  if (!same) {
    return(list(status = "failed", step = "verify", note = "differs"))
  }
  size <- sprintf("%d x %d", nrow(loaded), ncol(loaded))
  rm(loaded, downloaded)

  # 4. The pins copy is no longer needed.
  unlink(file.path(folder, versions), recursive = TRUE)

  list(
    status = "repaired",
    step   = "",
    note   = paste(size, "version", as.character(saved$version_id))
  )
}

results <- lapply(survey_ids, function(survey_id) {
  # Warnings are collected, not allowed to stop a save half way.
  warnings_seen <- character()
  result <- withCallingHandlers(
    tryCatch(
      repair_one(survey_id),
      error = function(e) {
        list(
          status = "failed",
          step   = "error",
          note   = substr(conditionMessage(e), 1L, 200L)
        )
      }
    ),
    warning = function(w) {
      warnings_seen <<- c(warnings_seen, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  if (identical(result$status, "failed") && length(warnings_seen)) {
    result$note <- paste(
      result$note,
      "| warnings:",
      substr(paste(warnings_seen, collapse = " || "), 1L, 600L)
    )
  }
  message(sprintf(
    "%-12s %-7s %s  %s",
    result$status,
    result$step,
    survey_id,
    result$note
  ))
  data.table::data.table(
    survey_id = survey_id,
    status    = result$status,
    step      = result$step,
    note      = result$note
  )
}) |>
  data.table::rbindlist()

message("\nSummary:")
print(results[, .N, keyby = status])
