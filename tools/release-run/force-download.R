# One-off repair: download named surveys again and check each new version.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/release-run/force-download.R <list>
#
# <list> is a text file with one survey file ID per line (no extension), for
# example COL_2021_GEIH_V01_M_V04_A_GMD_GPWG.
#
# The release stage skips existing files. Call only its single-file worker
# so the inventory, validation list and master stay as they were.

download_ids <- function(lines) {
  ids <- trimws(lines)
  ids <- ids[nzchar(ids)]
  if (!length(ids)) {
    stop("Empty survey list.")
  }
  return(ids)
}

download_listing <- function() {
  # Match before normalization, which removes identical duplicate rows.
  pipload::pip_read(id = "dlw_gmd_inv", alias = "dlw_inv", verbose = FALSE) |>
    data.table::as.data.table()
}

read_version <- function(file, version) {
  folder <- stamp:::.st_version_dir(file, version, alias = "dlw")
  return(qs2::qs_read(file.path(folder, "artifact"), validate_checksum = TRUE))
}

# Strict check of the new version, and whether its table equals the version
# saved before this run (column by column; no values are printed). A
# same-session strict check only proves the file round-trips, so `same`
# shows whether DLW sent the same data as before.
check_download <- function(file, version, before) {
  object <- read_version(file, version)
  meta <- stamp::st_read_sidecar(file, alias = "dlw", version_id = version)
  same <- NA
  if (!is.na(before) && nzchar(before)) {
    previous <- read_version(file, before)
    same <- identical(names(previous), names(object)) &&
      nrow(previous) == nrow(object) &&
      all(vapply(names(object), function(name) {
        identical(previous[[name]], object[[name]])
      }, logical(1L)))
  }
  return(list(
    strict = identical(stamp::st_hash_obj(object), meta$content_hash),
    size = sprintf("%d x %d", nrow(object), ncol(object)),
    same = same
  ))
}

force_download_one <- function(
    id,
    listing = download_listing(),
    normalize = pipdata:::.normalize_dlw_acquisition_catalog,
    acquire = pipdata:::.acquire_one_gmd,
    latest = stamp::st_latest,
    read_back = check_download
) {
  step <- "listing"
  version <- NA_character_
  result <- function(label, strict = FALSE, size = "NA x NA", same = NA) {
    data.table::data.table(
      status = if (isTRUE(strict)) "done" else "failed",
      step = label, id = id, version = version, strict = strict, size = size,
      same_as_before = same
    )
  }

  # Report only the failed step. A package error may contain survey values.
  tryCatch({
    names_only <- trimws(as.character(listing$FileName)) |>
      basename() |>
      tools::file_path_sans_ext()
    matches <- which(tolower(names_only) == tolower(id) &
                       listing$data_available == "Yes")
    if (!length(matches)) {
      return(result("not listed"))
    }
    if (length(matches) > 1L) {
      return(result("ambiguous"))
    }

    step <- "normalize"
    row <- normalize(listing[matches, ], source = "local")
    file <- paste0(tolower(id), ".qs2")
    step <- "previous version"
    before <- latest(file, alias = "dlw")

    step <- "download"
    saved <- acquire(row, verbose = TRUE)
    if (!isTRUE(saved$success)) {
      return(result(saved$failure$phase[[1L]]))
    }

    # The worker also returns success when stamp skips an unchanged table.
    step <- "new version"
    after <- latest(file, alias = "dlw")
    if (is.na(after) || !nzchar(after) || identical(before, after)) {
      return(result("save skipped"))
    }

    version <- after
    step <- "strict check"
    checked <- read_back(file, version, before)
    result(step, checked$strict, checked$size, checked$same)
  }, error = function(e) result(step))
}

force_downloads <- function(ids, listing = download_listing(), ...) {
  ids <- download_ids(ids)
  results <- lapply(ids, function(id) {
    # Keep verbose worker output and warnings out of the survey report.
    invisible(capture.output(
      row <- suppressMessages(suppressWarnings(
        force_download_one(id, listing = listing, ...)
      ))
    ))
    cat(sprintf("%s | %s | %s | new=%s | strict=%s | %s | same_as_before=%s\n",
                row$status, row$step, row$id, row$version, row$strict,
                row$size, row$same_as_before))
    return(row)
  }) |> data.table::rbindlist()

  print(results[, .N, by = status])
  return(as.integer(any(results$status == "failed" | !results$strict)))
}

if (sys.nframe() == 0L) {
  arguments <- commandArgs(trailingOnly = TRUE)
  if (length(arguments) != 1L) {
    stop("Usage: Rscript --no-init-file tools/release-run/force-download.R <list>")
  }
  ids <- readLines(arguments[[1L]], warn = FALSE) |> download_ids()

  source("tools/release-run/main-library.R")
  source("experiments/one-survey/local-root.R")
  pipeline_folder <- read_pip_main(".")
  Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
  options(pipfun.main_dir = pipeline_folder)
  use_main_library()
  invisible(pipfun::setup_working_release(
    release = "20261207",
    identity = "TEST",
    main_dir = pipeline_folder,
    verbose = FALSE
  ))

  # Record a new version even if DLW sends exactly the same table.
  stamp::st_opts(versioning = "timestamp")
  quit(status = force_downloads(ids))
}
