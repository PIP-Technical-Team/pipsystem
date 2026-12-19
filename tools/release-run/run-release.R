# Run a PIP release on real data, one stage at a time.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/release-run/run-release.R <stage> [country ...]
#
# Without country codes a stage works on every country. With codes (for
# example COL, or COL PRY) the stages `download`, `validate`, `process`,
# `means` and `record` work only on those countries.
#
# Add --bootstrap to `process` the first time a release is processed. pipdata
# keeps a record of what it built from which inputs. A new release has no
# such record yet, and without the flag pipdata stops instead of rebuilding.
#
# Add --survey=<file> to `process` to work on one survey only. <file> is the
# name of the validated file, for example
#   process COL --bootstrap --survey=COL_2023_GEIH_V01_M_V02_A_GMD_GPWG
# The plan then holds that survey's clean, metadata and price adjustment
# steps and nothing else; every other survey is left as it is.
#
# Add --force to `process` together with --survey=<file> to rebuild those
# surveys even when their saved files look current (pipdata's
# force_surveys). Use it to rewrite a survey's row in the shared list, for
# example to record a source that an earlier run left empty. Without
# --survey= it stops.
#
# Add --clean-only to `process` to format and save the surveys and stop:
# no CPI, PPP or other price table is read, and the price-adjustment steps
# are not run. Other stages ignore it. Each cleaned file is saved in the
# store of its purpose: ALL in pip_tm, the other modules in pip_pc.
#
# Add --countries-file=<file> to take the country codes from a file, one per
# line (for example tools/release-run/m3-test-countries.txt), instead of the
# command line.
#
# Add --times=<file> to append each stage's start and end time to a CSV
# file. A path that starts with m3- (a task folder) is under kilo_temp, found
# by its address. With --times, `process` also writes the conditions it
# reports (one row per survey or file) to process-conditions.csv, and the
# cleaned files it saved (ID, module, store, version) to process-saves.csv,
# in the same folder; tools/release-run/survey-status.R reads the conditions
# as reasons.
#
# Stages, in order:
#   check     read only: drive, package versions, is the release registered
#   release   create the release           pipfun::new_pip_release()
#   aux       auxiliary data               pipaux::update_aux_measures()
#   download  download what is missing     pipdata::pipdata_dlw_process()
#   validate  check the downloaded files   pipdata::pipdata_dlw_process()
#   process   clean, deflate and save      pipdata::pd_run_pipeline()
#   means     save each survey's mean      pipdata::pd_survey_means()
#   record    record the exact files used  pipdata::pd_release_record()
#
# Every stage starts a fresh R session, finds the pipeline drive by its
# address, and points R at the release. If the drive is lost, the stage waits
# and starts again; work already saved is not redone.

release  <- "20261207"
identity <- "TEST"

retry_wait_seconds <- 300
drive_lost_status  <- 75L

stages    <- c(
  "check", "release", "aux", "download", "validate", "process", "means",
  "record"
)
arguments <- commandArgs(trailingOnly = TRUE)
stage     <- arguments[1L]
is_worker <- "--worker" %in% arguments
bootstrap <- "--bootstrap" %in% arguments
clean_only <- "--clean-only" %in% arguments
force      <- "--force" %in% arguments

# One survey, by the name of its validated file. Empty means no choice.
survey_flag <- grep("^--survey=", arguments, value = TRUE)
survey      <- sub("^--survey=", "", survey_flag)
if (force && length(survey) == 0L) {
  stop("--force needs at least one --survey=<file>.", call. = FALSE)
}

# Countries file and stage times file, by path. Empty means no choice.
countries_file_flag <- grep("^--countries-file=", arguments, value = TRUE)
times_flag          <- grep("^--times=", arguments, value = TRUE)
times_file          <- sub("^--times=", "", times_flag)

# Country codes after the stage, or from the countries file; NULL means
# every country.
countries <- setdiff(
  arguments[-1L],
  c(
    "--worker", "--bootstrap", "--clean-only", "--force", survey_flag,
    countries_file_flag, times_flag
  )
)
if (length(countries_file_flag) > 0L) {
  if (length(countries) > 0L) {
    stop("Give country codes or --countries-file, not both.", call. = FALSE)
  }
  countries <- trimws(readLines(
    sub("^--countries-file=", "", countries_file_flag),
    warn = FALSE
  ))
  countries <- toupper(countries[nzchar(countries)])
}
if (length(countries) == 0L) {
  countries <- NULL
}

if (is.na(stage) || !stage %in% stages) {
  stop("Give one stage: ", paste(stages, collapse = ", "), call. = FALSE)
}

source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")


# ---- Supervisor: start the stage, and start it again if the drive is lost --

if (!is_worker) {
  script <- "tools/release-run/run-release.R"
  # caffeinate keeps the Mac awake while the stage runs.
  command <- c(
    "-i", "Rscript", "--no-init-file", script, stage, countries,
    if (bootstrap) "--bootstrap",
    if (clean_only) "--clean-only",
    if (force) "--force",
    survey_flag,
    times_flag,
    "--worker"
  )

  repeat {
    status <- system2("/usr/bin/caffeinate", command)

    if (status != drive_lost_status) {
      quit(save = "no", status = status)
    }

    message(
      format(Sys.time(), "%H:%M"),
      " Pipeline drive not reachable. Trying again in ",
      retry_wait_seconds / 60,
      " minutes."
    )
    Sys.sleep(retry_wait_seconds)
  }
}


# ---- Worker: one attempt at one stage -------------------------------------

# Step 0. Find the pipeline folder by address, whatever name macOS gave the
# drive. Connects the share when it is not attached.
find_pipeline_folder <- function() {
  tryCatch(
    read_pip_main("."),
    error = function(e) {
      message("Drive: ", conditionMessage(e))
      quit(save = "no", status = drive_lost_status)
    }
  )
}

pipeline_folder <- find_pipeline_folder()

Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)

# GitHub sign-in for this session, taken from the gh command-line sign-in.
# pipfun does not accept a token that comes without a user name and falls
# back to GH_PASS, so both are set. It still prints "Git credentials are
# missing"; that message is harmless here.
github_token <- Sys.getenv("GITHUB_PAT")
if (!nzchar(github_token)) {
  github_token <- system2("gh", c("auth", "token"), stdout = TRUE)
}
Sys.setenv(GITHUB_PAT = github_token, GH_PASS = github_token)

use_main_library()

release_is_registered <- function() {
  registered <- pipfun::get_pip_releases()

  any(
    as.character(registered$release) == release &
      registered$identity == identity
  )
}

# Step 2. Point this R session at the release. This must happen before
# pipaux or pipdata are loaded, because they read it when they load.
set_working_release <- function() {
  pipfun::setup_working_release(
    release  = release,
    identity = identity,
    main_dir = pipeline_folder,
    verbose  = FALSE
  )
}

# PFW against what is available, for the chosen countries. It prints a short
# notice and the list of differences. A problem in the report itself must
# never stop a stage, so it is caught and shown.
report_completeness <- function(...) {
  tryCatch(
    {
      report <- pipdata::pd_completeness_report(countries = countries, ...)
      if (nrow(report) > 0L) {
        print(report)
      }
    },
    error = function(e) {
      message("Completeness report not available: ", conditionMessage(e))
    }
  )

  invisible(NULL)
}

run_stage <- list(

  check = function() {
    message("Pipeline folder: ", pipeline_folder)

    packages <- c(
      "pipfun", "pipaux", "pipload", "stamp", "dlw", "pipster", "pipdata"
    )
    for (package in packages) {
      installed <- utils::packageDescription(package, lib.loc = main_library)
      message(sprintf(
        "%-8s %-8s %s",
        package,
        installed$Version,
        substr(installed$RemoteSha, 1L, 10L)
      ))
    }

    message(
      "Release ", release, "_", identity, " registered: ",
      release_is_registered()
    )
  },

  # Step 1. Adds the release to the team list on GitHub. Its folders are
  # created by setup_working_release() in the next stages.
  release = function() {
    if (release_is_registered()) {
      message("Release ", release, "_", identity, " already exists. Nothing done.")
      return(invisible(NULL))
    }

    pipfun::new_pip_release(
      release  = release,
      identity = identity
    )
  },

  # Step 3. One file per auxiliary dataset in the release folder.
  aux = function() {
    set_working_release()

    # pipaux does not stop when a dataset fails; it writes the error in its
    # log and goes on. It keeps that log only when called from the console,
    # unless a log name is given, so give one. Show warnings as they happen.
    options(warn = 1)
    pipfun::log_init("pipaux_update_log", overwrite = TRUE)
    pipaux::update_aux_measures(verbose = TRUE, log_name = "pipaux_update_log")

    update_log <- pipfun::log_get("pipaux_update_log")
    message("What pipaux recorded for each dataset:")
    for (i in seq_len(nrow(update_log))) {
      message("  [", update_log$event[[i]], "] ", update_log$message[[i]])
    }

    # One entry per dataset in the release folder.
    aux_folder <- pipfun::get_pip_folders("aux_data", verbose = FALSE)
    saved      <- fs::dir_info(aux_folder, regexp = "[.]qs2$")
    print(data.frame(
      dataset  = sub("[.]qs2$", "", basename(saved$path)),
      modified = format(saved$modification_time, "%Y-%m-%d %H:%M")
    ))
  },

  # Step 4a. Uses what is already downloaded; downloads what is missing or
  # changed. No validation.
  download = function() {
    set_working_release()
    pipdata::pipdata_dlw_process(
      inv_gmd_list      = "dlw_gmd_inv",
      get_dlw_data      = TRUE,
      validate_dlw_data = FALSE,
      release           = release,
      identity          = identity,
      countries         = countries
    )
  },

  # Step 4b. Checks the downloaded files against PIP's rules. No download.
  validate = function() {
    set_working_release()
    pipdata::pipdata_dlw_process(
      inv_gmd_list      = "dlw_gmd_inv",
      get_dlw_data      = FALSE,
      validate_dlw_data = TRUE,
      release           = release,
      identity          = identity,
      countries         = countries
    )
  },

  # Step 5. Clean, deflate with this release's CPI and PPP, and save. Works
  # with the surveys that are validated now; the others are left as they are.
  process = function() {
    set_working_release()

    # Before: which surveys PFW lists are validated, and which validated
    # surveys PFW does not list. The notice informs; the stage goes on.
    report_completeness(available_label = "validated")

    # One survey: give pipdata a validation list that holds that file only.
    # The shared survey list is not cut. NULL means pipdata reads the whole
    # validation list itself.
    validated <- NULL
    if (length(survey) > 0L) {
      validated <- pipload::load_gmd_valid_inv(verbose = FALSE)
      validated <- validated[validated$survey_id %in% survey, ]

      if (nrow(validated) != length(survey)) {
        stop(
          "Not in the validation list: ",
          paste(setdiff(survey, validated$survey_id), collapse = ", "),
          call. = FALSE
        )
      }
      message("One survey only: ", paste(survey, collapse = ", "))
    }

    result <- pipdata::pd_run_pipeline(
      inv        = validated,
      verbose    = TRUE,
      bootstrap  = bootstrap,
      countries  = countries,
      clean_only = clean_only,
      force_surveys = if (force) survey
    )

    # After: the same comparison with the surveys that came out of the last
    # step (price adjustment), in this run or in an earlier one.
    deflated <- result$stage_results$deflate$units
    if (!is.null(deflated)) {
      report_completeness(
        available       = deflated[deflated$status %in% c("success", "cached"), ],
        available_label = "processed"
      )
    }

    result
  },

  # Step 6. The mean of each price-adjusted file, saved in the store
  # pip_means. stamp decides what is current: a file whose mean is saved and
  # whose price-adjusted file has no newer version is not computed again.
  means = function() {
    set_working_release()

    result <- pipdata::pd_survey_means(countries = countries, verbose = TRUE)
    options(width = 200L)
    print(result, nrows = 1000L)

    invisible(result)
  },

  # Step 7. The release record: one table, in the release's inventory store,
  # that names the exact version of every file the release uses (cleaned
  # data, metadata, price-adjusted file and mean of each processed survey in
  # PFW, plus CPI, PPP, population and PFW). Stops and saves nothing when a
  # file has no version, or when the saved PFW is not the file on the
  # release branch on GitHub (then run `aux` again first). Read a file of the release through it with
  # pipdata::pd_release_read().
  record = function() {
    set_working_release()

    saved <- pipdata::pd_release_record(countries = countries, verbose = TRUE)
    options(width = 200L)
    message("Record version: ", saved$version_id, if (saved$skipped) {
      " (unchanged, kept)"
    })
    print(saved$record, nrows = 1000L)
    # Reported, not recorded: the surveys PFW lists without a processed file.
    message("PFW surveys without a processed file:")
    print(saved$pfw_without_files, nrows = 1000L)

    invisible(saved)
  }
)

# Where the stage times and the process conditions go, when asked for. A
# path that starts with "m3-" (a task folder, such as m3-step1/ or
# m3-save-by-purpose/) goes to kilo_temp.
kilo_temp_path <- function(path) {
  if (!startsWith(path, "m3-")) {
    return(path)
  }
  root <- connect_pip_share("wbgmsddg001.wb.ad.worldbank.org/povcalnet")
  file.path(root, "01.personal/wb384996/temp/kilo_temp", path)
}

# One row per stage run: its start and end time and how it ended.
write_stage_time <- function(started, ended, status) {
  if (length(times_file) == 0L) {
    return(invisible(NULL))
  }
  path <- kilo_temp_path(times_file)
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  row <- data.frame(
    stage     = stage,
    countries = paste(countries, collapse = " "),
    start     = format(started, "%Y-%m-%d %H:%M:%S"),
    end       = format(ended, "%Y-%m-%d %H:%M:%S"),
    status    = status
  )
  utils::write.table(
    row, path,
    sep = ",", row.names = FALSE, qmethod = "double",
    append = file.exists(path), col.names = !file.exists(path)
  )
  invisible(NULL)
}

stage_started <- Sys.time()
result <- tryCatch(
  run_stage[[stage]](),
  error = function(e) e
)
write_stage_time(
  stage_started,
  Sys.time(),
  if (inherits(result, "error")) "error" else "finished"
)

if (inherits(result, "error")) {
  # A stage that failed because the drive went away is tried again later.
  # Any other error is a real one: show it and stop.
  if (!dir.exists(pipeline_folder)) {
    message("Stage '", stage, "' stopped: ", conditionMessage(result))
    quit(save = "no", status = drive_lost_status)
  }

  stop(result)
}

if (!is.null(result) && stage %in% c("download", "validate", "process")) {
  print(result)
}

# The printed result is a one-line summary. The reasons are inside it: show
# every error and warning of the run, so the log says which survey failed and
# why. Without this the reasons are lost when the R session ends.
show_conditions <- function(records, label) {
  for (record in records) {
    if (!is.list(record)) {
      next
    }
    where <- record$entity_id
    if (is.null(where) || is.na(where)) {
      where <- "(run)"
    }
    message(
      "  [", label, "] ", record$stage, " ", where, ": ",
      record$code, ": ", record$message
    )
  }
}
if (identical(stage, "process") && is.list(result)) {
  # Conditions of the whole run, then those of each step (clean, metadata,
  # price adjustment).
  show_conditions(result$warnings, "warning")
  show_conditions(result$errors, "error")
  for (step in result$stage_results) {
    show_conditions(step$warnings, "warning")
    show_conditions(step$errors, "error")
  }
}

# The same conditions as a table, one row per survey or file, for the status
# tool. An entity is a survey ID (COL_2018_GEIH_V01_M_V01_A_GMD_GPWG: no
# welfare type) or a file ID (COL_2018_GEIH_INC_GPWG). Conditions of the
# whole run have no entity and are left out.
condition_rows <- function(records, severity) {
  rows <- lapply(records, function(record) {
    if (!is.list(record)) {
      return(NULL)
    }
    entity <- record$entity_id
    if (is.null(entity) || is.na(entity)) {
      return(NULL)
    }
    parts   <- strsplit(entity, "_", fixed = TRUE)[[1L]]
    is_file <- length(parts) == 5L
    data.frame(
      entity_id      = entity,
      country_code   = parts[[1L]],
      surveyid_year  = parts[[2L]],
      survey_acronym = parts[[3L]],
      welfare_type   = if (is_file) {
        unname(c(INC = "income", CON = "consumption")[parts[[4L]]])
      } else {
        NA_character_
      },
      module         = parts[[length(parts)]],
      severity       = severity,
      stage          = record$stage %||% NA_character_,
      code           = record$code %||% NA_character_,
      message        = record$message %||% NA_character_
    )
  })
  do.call(rbind, rows)
}

if (identical(stage, "process") && is.list(result) &&
    length(times_file) > 0L) {
  steps <- c(list(result), result$stage_results)
  conditions <- do.call(rbind, c(
    lapply(steps, function(step) condition_rows(step$warnings, "warning")),
    lapply(steps, function(step) condition_rows(step$errors, "error"))
  ))
  conditions_file <- file.path(
    dirname(kilo_temp_path(times_file)),
    "process-conditions.csv"
  )
  if (is.null(conditions)) {
    conditions <- data.frame(
      entity_id = character(), country_code = character(),
      surveyid_year = character(), survey_acronym = character(),
      welfare_type = character(), module = character(),
      severity = character(), stage = character(), code = character(),
      message = character()
    )
  }
  utils::write.csv(conditions, conditions_file, row.names = FALSE)
  message("Conditions: ", nrow(conditions), " rows in ", conditions_file)

  # One row per cleaned file saved in this run, from pipdata's log: ID,
  # module, store and version. With no log, the file is written empty.
  pipdata_log <- tryCatch(
    pipfun::log_get("pipdata_log"),
    error = function(e) {
      message("No pipdata log: ", conditionMessage(e))
      NULL
    }
  )
  save_rows <- lapply(pipdata_log$logmeta, function(meta) {
    if (!is.list(meta) || !identical(meta$info, "clean_save")) {
      return(NULL)
    }
    data.frame(
      pip_id     = meta$pip_id,
      module     = meta$module,
      store      = meta$store,
      version_id = meta$version_id
    )
  })
  saves <- do.call(rbind, save_rows)
  if (is.null(saves)) {
    saves <- data.frame(
      pip_id = character(), module = character(), store = character(),
      version_id = character()
    )
  }
  saves_file <- file.path(dirname(conditions_file), "process-saves.csv")
  utils::write.csv(saves, saves_file, row.names = FALSE)
  message("Saves: ", nrow(saves), " rows in ", saves_file)
}

message("Stage '", stage, "' finished.")
