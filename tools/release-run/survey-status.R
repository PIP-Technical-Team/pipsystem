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
# Use --public-pip in place of --published FILE to read the September 22
# public reference in memory and record the version and date in the summary.
#
# A path that starts with m3- (a task folder) is under kilo_temp, found by
# its address.
# Each run also writes a summary beside the table (<out>-summary.csv).
# With --published the primary output and shares count distinct surveys.
# The companion <out>-modules.csv retains the file-by-file evidence.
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
# survey_coverage) and reporting year (PFW reporting_year). PASS within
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
  # Preserve distinct saved versions until survey_results checks whether
  # there is a single choice. Input row order must never select a version.
  fields <- c(LINE_KEYS, "module", "pip_id", "store", "version_id")
  versions <- unique(saved[, fields, with = FALSE])
  lines <- versions[lines, on = c(LINE_KEYS, "module")]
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
#               reporting_level, mean, and surveyid_year when supplied
status_means_lines <- function(lines, record_means, means, published) {
  lines <- copy(lines)
  lines[, line := .I]

  recorded <- means[ppp_column == PPP_COLUMN][
    record_means, on = c("pip_id", "version_id"), nomatch = NULL
  ]
  if (anyDuplicated(record_means$pip_id) || anyDuplicated(recorded$pip_id)) {
    rlang::abort("Found multiple recorded means for one file.")
  }
  lines[, mean := recorded[lines, on = "pip_id", mult = "first", x.mean]]
  # An older release may have the same file name and different clean data.
  wrong_version <- rep(FALSE, nrow(lines))
  if ("clean_version" %in% names(record_means)) {
    expected <- record_means[lines, on = "pip_id", x.clean_version]
    wrong_version <- lines$has_file & !is.na(lines$mean) &
      (is.na(expected) | is.na(lines$version_id) | expected != lines$version_id)
    lines[which(wrong_version), mean := NA_real_]
  }

  match_keys <- c(
    "country_code", "survey_acronym", "welfare_type", "reporting_level",
    "reporting_year"
  )
  # Some public extracts lack the survey year. A reporting year can
  # identify several surveys, even if only one has a saved mean.
  if ("surveyid_year" %in% names(published)) {
    match_keys <- c(match_keys, "surveyid_year")
  }
  lines[, shared_reference := uniqueN(surveyid_year) > 1L, by = match_keys]
  published <- copy(published)
  published[, published_row := .I]
  matched <- published[
    lines, on = match_keys, allow.cartesian = TRUE,
    .(line = i.line, published_row = x.published_row, published = x.mean)
  ][!is.na(published_row)]
  lines[, n_published := matched[, .N, by = line][lines, on = "line", x.N]]
  lines[is.na(n_published), n_published := 0L]
  lines[, published := matched[lines, on = "line", mult = "first", x.published]]
  lines[n_published > 1L | shared_reference, published := NA_real_]

  # Keep an unusable reference in the denominator. A relative difference
  # cannot be calculated from a missing, infinite or zero reference.
  lines[, relative_gap := NA_real_]
  lines[has_file & is.na(mean), `:=`(
    status = "NOT RUN",
    reason = "no mean in the release record"
  )]
  lines[which(wrong_version), reason := "clean version differs from record"]
  lines[has_file & (is.infinite(mean) | is.nan(mean)), `:=`(
    status = "NOT RUN",
    reason = "nonfinite mean in the release record"
  )]
  lines[has_file & is.finite(mean) & n_published == 0L, `:=`(
    status = "FAIL",
    reason = "no published mean"
  )]
  lines[has_file & is.finite(mean) & n_published == 1L &
          (!is.finite(published) | published == 0), `:=`(
    status = "FAIL",
    reason = "published mean is missing, nonfinite or zero"
  )]
  lines[has_file & is.finite(mean) & n_published > 0L &
          (n_published > 1L | shared_reference), `:=`(
    status = "FAIL",
    reason = "ambiguous published mean"
  )]
  lines[, shared_reference := NULL]
  lines[has_file & is.finite(mean) & n_published == 1L &
          is.finite(published) & published != 0,
        relative_gap := abs(mean / published - 1)]
  lines[!is.na(relative_gap), `:=`(
    status = fifelse(relative_gap <= TOLERANCE, "PASS", "FAIL"),
    reason = fifelse(
      relative_gap <= TOLERANCE,
      NA_character_,
      sprintf("differs from the published mean by %.4f%%", 100 * relative_gap)
    )
  )]
  lines[has_file & stage == "saved" & is.finite(mean), stage := "compared"]
  return(lines[])
}

# Keep every survey in the denominator. A Table Maker file is never a
# poverty estimate. No general HIST versus BIN choice has been approved.
survey_results <- function(scope, lines) {
  scope <- unique(scope)
  if (anyDuplicated(scope, by = LINE_KEYS)) {
    rlang::abort("Found conflicting PFW settings for a survey.")
  }
  eligible <- scope[lines, on = LINE_KEYS, nomatch = NULL]
  candidates <- eligible[
    (is_group & module == "GROUP") |
      (!is_group & module %in% c("GPWG", "HIST", "BIN"))
  ]
  candidates[, preferred := !any(module == "GPWG") | module == "GPWG",
             by = LINE_KEYS]
  choices <- candidates[preferred == TRUE]
  choices[, preferred := NULL]
  ambiguous <- choices[, .N, by = LINE_KEYS][N > 1L]
  # An ambiguous file must not supply the ID, version or mean in the result.
  selected <- choices[!ambiguous, on = LINE_KEYS]
  detail <- setdiff(names(lines), names(scope))
  result <- selected[, c(LINE_KEYS, detail), with = FALSE][scope, on = LINE_KEYS]
  result[is.na(module), `:=`(
    status = "NOT RUN", stage = "listed", has_file = FALSE, n_published = 0L,
    reason = "no eligible calculator module"
  )]
  result[ambiguous, on = LINE_KEYS, reason := "ambiguous calculator modules"]
  return(result[])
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

status_summary <- function(lines, times = NULL, surveys = FALSE,
                           file_count = nrow(lines)) {
  counts <- lines[, .N, by = status]
  if (surveys) {
    counts <- counts[.(c("PASS", "FAIL", "NOT RUN")), on = "status"]
    counts[is.na(N), N := 0L]
  }
  shares <- if (surveys) {
    counts[, .(
      metric = paste(status, "share"),
      value = if (nrow(lines)) round(N / nrow(lines), 4L) else NA_real_
    )]
  } else {
    data.table(metric = "FAIL share",
               value = round(sum(lines$status == "FAIL") / nrow(lines), 4L))
  }
  summary <- rbindlist(list(
    data.table(metric = "lines", value = nrow(lines)),
    counts[, .(metric = paste0("status: ", status), value = N)],
    shares,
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
        value = round(minutes / file_count, 2L)
      )]
    ))
  }
  return(summary[])
}


# ---- Reading the release ---------------------------------------------------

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

load_scope <- function(countries, version = NULL) {
  pfw <- as.data.table(pipload::load_aux_data(
    "pfw", version = version, verbose = FALSE
  ))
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
    unique()
  if (anyDuplicated(scope, by = LINE_KEYS)) {
    rlang::abort("Found conflicting PFW settings for a survey.")
  }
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
  pfw_version <- record[kind == "aux" & tolower(pip_id) == "pfw", version_id]
  if (length(pfw_version) != 1L || is.na(pfw_version) || !nzchar(pfw_version)) {
    rlang::abort("Expected one PFW version in the release record.")
  }
  # All means are in one saved table (stage `estimates`): the version the
  # record names, and the rows of the price-adjusted files it names.
  mean_version <- record[kind == "estimate" & pip_id == "mean", version_id]
  if (length(mean_version) != 1L || is.na(mean_version)) {
    return(list(
      record_version = record_version, pfw_version = pfw_version,
      record_means = data.table(pip_id = character(), version_id = character()),
      means = data.table(
        pip_id = character(), version_id = character(),
        ppp_column = character(), mean = numeric()
      )
    ))
  }
  means <- as.data.table(pipload::pip_read(
    "estimate_mean", version = mean_version, alias = "pip_inv",
    verbose = FALSE
  ))
  deflated <- record[kind == "deflated", .(
    pip_id, version_id_deflated = version_id
  )]
  means <- means[deflated, on = .(pip_id, version_id_deflated), nomatch = NULL]
  # A file with rural and urban rows also has one for the whole country.
  means <- means[
    order(reporting_level != "national"),
    .SD[1L],
    by = .(pip_id, ppp_column)
  ][, .(pip_id, version_id = mean_version, ppp_column, mean)]
  clean <- record[kind == "data", .(pip_id, clean_version = version_id)]
  record_means <- clean[
    unique(means[, .(pip_id, version_id)]), on = "pip_id"
  ]
  return(list(
    record_version = record_version,
    pfw_version = pfw_version,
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

reference_summary <- function(record_version, pfw_version, published) {
  details <- data.table(
    metric = c("release record version", "PFW version"),
    value = c(record_version, pfw_version)
  )
  if (all(c("public_version", "read_date") %in% names(published))) {
    source <- unique(published[, .(public_version, read_date)])
    if (nrow(source) != 1L || anyNA(source)) {
      stop("Expected one dated public reference.", call. = FALSE)
    }
    details <- rbind(details, data.table(
      metric = c("public PIP version", "public PIP read date"),
      value = c(source$public_version, as.character(source$read_date))
    ))
  }
  return(details)
}

main <- function(arguments) {
  countries_file <- option_value(arguments, "--countries-file")
  out_file       <- option_value(arguments, "--out")
  times_file     <- option_value(arguments, "--times")
  published_file <- option_value(arguments, "--published")
  if (is.na(countries_file) || is.na(out_file)) {
    stop("Give --countries-file and --out.", call. = FALSE)
  }
  use_public <- "--public-pip" %in% arguments
  if (use_public && "--published" %in% arguments) {
    stop("Choose --public-pip or --published FILE.", call. = FALSE)
  }
  means_mode <- use_public || !is.na(published_file)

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

  out_file   <- kilo_temp_path(out_file)
  countries  <- read_countries(countries_file)
  saved <- if (means_mode) load_record_means() else NULL
  scope <- load_scope(countries, saved$pfw_version)
  conditions <- load_conditions(
    file.path(dirname(out_file), "process-conditions.csv")
  )

  lines <- status_processing_lines(
    scope, load_valid(countries), load_saved(countries), conditions
  )

  problems <- character()
  times    <- NULL
  if (!is.na(times_file)) {
    times <- fread(kilo_temp_path(times_file))
    times[, `:=`(start = as.POSIXct(start), end = as.POSIXct(end))]
    problems <- c(problems, times_problems(times))
  }

  record_version <- NA_character_
  if (means_mode) {
    record_version <- saved$record_version
    if (use_public) {
      source("tools/release-run/get-published.R")
      published <- public_survey_means()
    } else {
      published <- fread(kilo_temp_path(published_file))
    }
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

  results <- if (means_mode) survey_results(scope, lines) else lines
  summary <- status_summary(
    results, times, surveys = means_mode, file_count = nrow(lines)
  )
  if (means_mode) {
    problems <- c(problems, status_problems(scope, results, TRUE))
    if (nrow(results) != nrow(scope)) {
      problems <- c(problems, "results do not add up to eligible surveys")
    }
    fwrite(lines, sub("[.]csv$", "-modules.csv", out_file))
  }
  summary[, value := as.character(value)]
  if (means_mode) {
    summary <- rbindlist(list(
      summary,
      reference_summary(record_version, saved$pfw_version, published)
    ))
  }

  fwrite(results, out_file)
  summary_file <- sub("[.]csv$", "-summary.csv", out_file)
  fwrite(summary, summary_file)
  message("Wrote ", out_file, " and ", summary_file)
  print(summary)

  if (length(problems) > 0L) {
    stop(paste(c("Status check failed:", problems), collapse = "\n  "),
         call. = FALSE)
  }
  invisible(results)
}

if (sys.nframe() == 0L) {
  main(commandArgs(trailingOnly = TRUE))
}
