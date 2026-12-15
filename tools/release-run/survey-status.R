# Status table: one line for each survey in scope and module, with the last
# stage it reached: saved (with the store and version of its cleaned file)
# or, when it stopped early, the reason. Plan 2026-12-15-m3-save-by-purpose,
# R5: every module has its own line, and a line counts as saved when its
# cleaned (formatted) file has a version, whatever happened to prices.
#
# From the pipsystem root, after `process` (plan check C5):
#   Rscript --no-init-file tools/release-run/survey-status.R \
#     --countries-file tools/release-run/m3-test-countries.txt \
#     --times m3-step1/stage-times.csv \
#     --out m3-step1/status-processing.csv
#
# After `record`, with the published means (plan check C7):
#   Rscript --no-init-file tools/release-run/survey-status.R \
#     --published m3-step1/published-pip.csv \
#     --countries-file tools/release-run/m3-test-countries.txt \
#     --out m3-step1/status-means.csv
#
# A path that starts with m3- (a task folder) is under kilo_temp, found by
# its address.
# Each run also writes a summary beside the table (<out>-summary.csv).
#
# Surveys in scope: the PFW rows with inpovcal == 1 of the countries in the
# countries file, one per country, survey year, survey acronym and welfare
# type. Every module with a valid or saved file gets its own line.
#
# Store of a cleaned file, by purpose: pip_tm for ALL (Table Maker), pip_pc
# for every other module (poverty calculator), as pipdata saves them.
#
# Reasons come from two places: a survey with no valid file, and the
# conditions the `process` stage saved (`process-conditions.csv`, written by
# run-release.R beside the stage times).
#
# Means: the mean in 2021 PPP (column welfare_ppp_2021_01_02) at the version
# the release record names, matched to the published row with the same
# country, survey acronym, welfare type, reporting level (PFW
# reporting_coverage) and reporting year (PFW reporting_year). PASS within
# 0.01%; a line with no published row is FAIL, "no published mean".
#
# The script exits with an error when a survey in scope has no line, a line
# with no saved file (or a FAIL or NOT RUN) has no reason, a saved line has
# no store or version, a PASS is
# beyond 0.01%, a line matches more than one published row, or the statuses
# do not add up to the lines. With --times, also when the validate or
# process stage has no start or end time.

TOLERANCE      <- 1e-4
PPP_COLUMN     <- "welfare_ppp_2021_01_02"
NO_FILE_REASON <- "no valid file in the validation list"
TIMED_STAGES   <- c("validate", "process")
SURVEY_KEYS    <- c("country_code", "surveyid_year", "survey_acronym")
LINE_KEYS      <- c(SURVEY_KEYS, "welfare_type")
KILO_SHARE     <- "wbgmsddg001.wb.ad.worldbank.org/povcalnet"
KILO_FOLDER    <- "01.personal/wb384996/temp/kilo_temp"

suppressPackageStartupMessages(library(data.table))


# ---- Modules ---------------------------------------------------------------

# Store of a cleaned file, from its module.
clean_store <- function(module) {
  return(fifelse(toupper(module) == "ALL", "pip_tm", "pip_pc"))
}


# ---- Processing lines ------------------------------------------------------

# scope:      LINE_KEYS, reporting_year, reporting_level, is_group
# valid:      SURVEY_KEYS, module (one row per valid file)
# saved:      LINE_KEYS, module, pip_id, store, version_id (a cleaned
#             version exists)
# conditions: SURVEY_KEYS, welfare_type, module, severity, message; an NA
#             welfare type or module matches every one
status_processing_lines <- function(scope, valid, saved, conditions) {
  present <- rbindlist(list(
    scope[valid, on = SURVEY_KEYS, nomatch = NULL,
          c(LINE_KEYS, "module"), with = FALSE],
    saved[, c(LINE_KEYS, "module"), with = FALSE]
  )) |>
    unique()

  lines <- present[scope, on = LINE_KEYS]
  lines[, has_valid_file := valid[
    lines, on = c(SURVEY_KEYS, "module"), mult = "first", !is.na(x.module)
  ]]
  lines[, c("pip_id", "store", "version_id") := saved[
    lines, on = c(LINE_KEYS, "module"), mult = "first",
    .(x.pip_id, x.store, x.version_id)
  ]]
  lines[, has_file := !is.na(pip_id)]

  lines[, stage := fcase(
    has_file, "saved",
    has_valid_file, "validated",
    default = "listed"
  )]

  lines[, `:=`(reason = NA_character_, note = NA_character_)]
  for (i in which(!lines$has_file)) {
    line <- lines[i]
    found <- line_conditions(line, conditions)
    reason <- if (is.na(line$module)) {
      NO_FILE_REASON
    } else if (nrow(found) > 0L) {
      found$message[[1L]]
    } else {
      NA_character_
    }
    set(lines, i, "reason", reason)
  }
  for (i in which(lines$has_file)) {
    found <- line_conditions(lines[i], conditions)
    if (nrow(found) > 0L) {
      set(lines, i, "note", paste(unique(found$message), collapse = "; "))
    }
  }

  lines[, status := fifelse(has_file, "saved", "NOT RUN")]
  setorderv(lines, c(LINE_KEYS, "module"))
  return(lines[])
}

# The conditions of one line, errors first.
line_conditions <- function(line, conditions) {
  if (nrow(conditions) == 0L) {
    return(conditions)
  }
  found <- conditions[
    country_code == line$country_code &
      surveyid_year == line$surveyid_year &
      survey_acronym == line$survey_acronym &
      (is.na(welfare_type) | welfare_type == line$welfare_type) &
      (is.na(module) | module %in% line$module)
  ]
  setorderv(found, "severity")
  return(found)
}


# ---- Means against published ----------------------------------------------

# record_means: pip_id, version_id (the mean the release record names)
# means:        pip_id, version_id, ppp_column, mean (every saved version)
# published:    country_code, reporting_year, survey_acronym, welfare_type,
#               reporting_level, mean
status_means_lines <- function(lines, record_means, means, published) {
  lines <- copy(lines)
  lines[, line := .I]

  recorded <- means[ppp_column == PPP_COLUMN][
    record_means, on = c("pip_id", "version_id"), nomatch = NULL
  ]
  lines[, mean := recorded[lines, on = "pip_id", mult = "first", x.mean]]

  match_keys <- c(
    "country_code", "survey_acronym", "welfare_type", "reporting_level",
    "reporting_year"
  )
  published <- copy(published)
  published[, published_row := .I]
  matched <- published[
    lines, on = match_keys, allow.cartesian = TRUE,
    .(line = i.line, published_row = x.published_row, published = x.mean)
  ][!is.na(published_row)]
  lines[, n_published := matched[, .N, by = line][lines, on = "line", x.N]]
  lines[is.na(n_published), n_published := 0L]
  lines[, published := matched[lines, on = "line", mult = "first", x.published]]

  lines[, relative_gap := abs(mean / published - 1)]
  lines[has_file & is.na(mean), `:=`(
    status = "NOT RUN",
    reason = "no mean in the release record"
  )]
  lines[has_file & !is.na(mean) & n_published == 0L, `:=`(
    status = "FAIL",
    reason = "no published mean"
  )]
  lines[has_file & !is.na(mean) & n_published == 1L, `:=`(
    status = fifelse(relative_gap <= TOLERANCE, "PASS", "FAIL"),
    reason = fifelse(
      relative_gap <= TOLERANCE,
      NA_character_,
      sprintf("differs from the published mean by %.4f%%", 100 * relative_gap)
    )
  )]
  lines[has_file & stage == "saved" & !is.na(mean), stage := "compared"]
  return(lines[])
}


# ---- Checks ----------------------------------------------------------------

# Problems that make the tool fail; an empty vector when there is none.
status_problems <- function(scope, lines, means_mode) {
  problems <- character()

  no_line <- scope[!lines, on = LINE_KEYS]
  if (nrow(no_line) > 0L) {
    problems <- c(problems, sprintf(
      "%d survey(s) in scope have no line", nrow(no_line)
    ))
  }

  needs_reason <- lines$status %in% c("NOT RUN", "FAIL")
  if (any(needs_reason & is.na(lines$reason))) {
    problems <- c(problems, sprintf(
      "%d line(s) %s with no reason",
      sum(needs_reason & is.na(lines$reason)),
      if (means_mode) "FAIL or NOT RUN" else "with no saved file"
    ))
  }

  no_place <- lines$has_file & (is.na(lines$store) | is.na(lines$version_id))
  if (any(no_place)) {
    problems <- c(problems, sprintf(
      "%d saved line(s) with no store or version", sum(no_place)
    ))
  }

  if (means_mode) {
    beyond <- lines$status == "PASS" &
      !(lines$relative_gap <= TOLERANCE)
    if (any(beyond, na.rm = TRUE)) {
      problems <- c(problems, "a PASS is beyond 0.01%")
    }
    if (any(lines$n_published > 1L)) {
      problems <- c(problems, sprintf(
        "%d line(s) match more than one published row",
        sum(lines$n_published > 1L)
      ))
    }
    allowed <- c("PASS", "FAIL", "NOT RUN")
  } else {
    allowed <- c("saved", "NOT RUN")
  }
  if (sum(lines$status %in% allowed) != nrow(lines)) {
    problems <- c(problems, "the statuses do not add up to the lines")
  }

  return(problems)
}

# Problems with the stage times: each timed stage needs a start and an end.
times_problems <- function(times) {
  problems <- character()
  for (wanted in TIMED_STAGES) {
    rows <- times[stage == wanted]
    if (nrow(rows) == 0L || anyNA(rows$start) || anyNA(rows$end)) {
      problems <- c(problems, sprintf(
        "stage %s has no start or end time", wanted
      ))
    }
  }
  return(problems)
}


# ---- Summary ---------------------------------------------------------------

status_summary <- function(lines, times = NULL) {
  counts <- lines[, .N, by = status]
  summary <- rbindlist(list(
    data.table(metric = "lines", value = nrow(lines)),
    counts[, .(metric = paste0("status: ", status), value = N)],
    data.table(
      metric = "FAIL share",
      value = round(sum(lines$status == "FAIL") / nrow(lines), 4L)
    ),
    lines[!is.na(reason), .N, by = reason][
      order(reason), .(metric = paste0("reason: ", reason), value = N)
    ]
  ))

  if (!is.null(times) && nrow(times) > 0L) {
    minutes <- times[, .(
      minutes = sum(as.numeric(difftime(end, start, units = "mins")))
    ), by = stage]
    summary <- rbindlist(list(
      summary,
      minutes[, .(
        metric = paste0("minutes per survey-module group: ", stage),
        value = round(minutes / nrow(lines), 2L)
      )]
    ))
  }
  return(summary[])
}


# ---- Reading the release ---------------------------------------------------

resolve_path <- function(path) {
  if (!startsWith(path, "m3-")) {
    return(path)
  }
  root <- connect_pip_share(KILO_SHARE)
  return(file.path(root, KILO_FOLDER, path))
}

read_countries <- function(path) {
  countries <- trimws(readLines(path, warn = FALSE))
  return(toupper(countries[nzchar(countries)]))
}

key_columns <- function(dt) {
  dt[, `:=`(
    country_code   = toupper(as.character(country_code)),
    surveyid_year  = as.integer(surveyid_year),
    survey_acronym = toupper(as.character(survey_acronym))
  )]
  return(dt)
}

load_scope <- function(countries) {
  pfw <- as.data.table(pipload::load_aux_data("pfw", verbose = FALSE))
  scope <- pfw[
    inpovcal == 1 & toupper(country_code) %in% countries,
    .(
      country_code, surveyid_year, survey_acronym,
      welfare_type    = tolower(as.character(welfare_type)),
      reporting_year  = as.numeric(reporting_year),
      # PFW names the survey's coverage survey_coverage (release 20261207).
      reporting_level = tolower(as.character(survey_coverage)),
      is_group        = use_groupdata %in% 1
    )
  ] |>
    key_columns() |>
    unique(by = LINE_KEYS)
  return(scope)
}

load_valid <- function(countries) {
  valid <- as.data.table(pipload::load_gmd_valid_inv(verbose = FALSE))
  valid <- valid[status == "valid" & data_available == "Yes"]
  valid <- valid[, .(country_code, surveyid_year, survey_acronym,
                     module = toupper(module))] |>
    key_columns()
  return(unique(valid[country_code %in% countries]))
}

# The shared survey list writes the welfare type as INC or CON; PFW writes
# income or consumption.
welfare_type_name <- function(welfare_type) {
  welfare_type <- tolower(welfare_type)
  return(fcase(
    welfare_type %in% c("inc", "income"), "income",
    welfare_type %in% c("con", "consumption"), "consumption",
    default = welfare_type
  ))
}

# Saved files: rows of the shared survey list whose version is the latest
# one in the store of their module. A row left from before the stores by
# purpose (or from a failed save) points to a version that store does not
# hold, so it does not count as saved.
saved_from_master <- function(master, store_rows, countries) {
  saved <- master[
    !is.na(version_id_data) & nzchar(version_id_data),
    .(country_code, surveyid_year, survey_acronym,
      welfare_type = welfare_type_name(welfare_type),
      module = toupper(module), pip_id = toupper(pip_id),
      store = clean_store(module), version_id = version_id_data)
  ]
  saved <- saved[store_rows, on = .(pip_id, store, version_id), nomatch = NULL]
  saved <- key_columns(saved)
  return(unique(saved[country_code %in% countries]))
}

# Latest version of each file in the two clean stores.
load_store_rows <- function() {
  pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
  rows <- lapply(c("pip_pc", "pip_tm"), function(store) {
    catalog <- as.data.table(stamp::st_catalog_query(alias = store))
    data.table(
      pip_id = toupper(fs::path_ext_remove(fs::path_file(catalog$path))),
      store = rep(store, nrow(catalog)),
      version_id = catalog$version_id
    )
  })
  return(rbindlist(rows))
}

load_saved <- function(countries) {
  master <- as.data.table(pipload::load_pip_master_inventory(verbose = FALSE))
  return(saved_from_master(master, load_store_rows(), countries))
}

load_conditions <- function(path) {
  if (!file.exists(path)) {
    return(data.table(
      country_code = character(), surveyid_year = integer(),
      survey_acronym = character(), welfare_type = character(),
      module = character(), severity = character(), message = character()
    ))
  }
  conditions <- fread(path, colClasses = "character")
  conditions[, surveyid_year := as.integer(surveyid_year)]
  conditions[welfare_type == "", welfare_type := NA_character_]
  conditions[module == "", module := NA_character_]
  return(conditions[])
}

load_record_means <- function() {
  pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
  record_version <- stamp::st_latest("pip_release_record.qs2",
                                     alias = "pip_inv")
  record <- as.data.table(pipload::pip_read(
    "pip_release_record", version = record_version, alias = "pip_inv",
    verbose = FALSE
  ))
  record_means <- record[kind == "mean" & !is.na(version_id),
                         .(pip_id, version_id)]
  means <- rbindlist(lapply(seq_len(nrow(record_means)), function(i) {
    saved <- as.data.table(pipload::pip_read(
      record_means$pip_id[[i]], version = record_means$version_id[[i]],
      alias = "pip_means", verbose = FALSE
    ))
    saved[, .(pip_id, version_id = record_means$version_id[[i]],
              ppp_column, mean)]
  }))
  return(list(
    record_version = record_version,
    record_means = record_means,
    means = means
  ))
}


# ---- Main ------------------------------------------------------------------

option_value <- function(arguments, name) {
  at <- match(name, arguments)
  if (is.na(at)) {
    return(NA_character_)
  }
  return(arguments[at + 1L])
}

main <- function(arguments) {
  countries_file <- option_value(arguments, "--countries-file")
  out_file       <- option_value(arguments, "--out")
  times_file     <- option_value(arguments, "--times")
  published_file <- option_value(arguments, "--published")
  if (is.na(countries_file) || is.na(out_file)) {
    stop("Give --countries-file and --out.", call. = FALSE)
  }
  means_mode <- !is.na(published_file)

  source("tools/release-run/main-library.R")
  source("experiments/one-survey/local-root.R")
  pipeline_folder <- read_pip_main(".")
  Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
  options(pipfun.main_dir = pipeline_folder)
  use_main_library()
  pipfun::setup_working_release(
    release = "20261207", identity = "TEST",
    main_dir = pipeline_folder, verbose = FALSE
  )

  out_file   <- resolve_path(out_file)
  countries  <- read_countries(countries_file)
  scope      <- load_scope(countries)
  conditions <- load_conditions(
    file.path(dirname(out_file), "process-conditions.csv")
  )

  lines <- status_processing_lines(
    scope, load_valid(countries), load_saved(countries), conditions
  )

  problems <- character()
  times    <- NULL
  if (!is.na(times_file)) {
    times <- fread(resolve_path(times_file))
    times[, `:=`(start = as.POSIXct(start), end = as.POSIXct(end))]
    problems <- c(problems, times_problems(times))
  }

  record_version <- NA_character_
  if (means_mode) {
    saved <- load_record_means()
    record_version <- saved$record_version
    published <- fread(resolve_path(published_file))
    published[, `:=`(
      welfare_type    = tolower(welfare_type),
      reporting_level = tolower(reporting_level),
      reporting_year  = as.numeric(reporting_year)
    )]
    lines <- status_means_lines(
      lines, saved$record_means, saved$means, published
    )
  }

  problems <- c(problems, status_problems(scope, lines, means_mode))

  summary <- status_summary(lines, times)
  summary[, value := as.character(value)]
  if (means_mode) {
    summary <- rbindlist(list(
      summary,
      data.table(metric = "release record version", value = record_version)
    ))
  }

  fwrite(lines, out_file)
  summary_file <- sub("[.]csv$", "-summary.csv", out_file)
  fwrite(summary, summary_file)
  message("Wrote ", out_file, " and ", summary_file)
  print(summary)

  if (length(problems) > 0L) {
    stop(paste(c("Status check failed:", problems), collapse = "\n  "),
         call. = FALSE)
  }
  invisible(lines)
}

if (sys.nframe() == 0L) {
  main(commandArgs(trailingOnly = TRUE))
}
