# Run a PIP release on real data, one stage at a time or all of them.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/release-run/run-release.R <stage> [country ...]
#
# The whole chain, from the auxiliary data to the release record, in one
# command. It stops at the first stage that stops with an error:
#   Rscript --no-init-file tools/release-run/run-release.R all [country ...]
#
# When only some surveys, files or datasets of a stage fail, the run goes on
# with the others (SYSTEM_DESIGN.md, section 7). It then ends by naming the
# stages with failures, and with exit status 76 instead of 0.
#
# Without country codes a stage works on every country. With codes (for
# example COL, or COL PRY) the stages `download`, `validate`, `process`,
# `estimates` and `record` work only on those countries.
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
# Add --modules=<names> to `validate`, `process` or `all` to work on some
# modules only. The poverty calculator uses GPWG, BIN, GROUP and HIST; the
# large ALL files are for Table Maker and are slow on a remote connection:
#   process --modules=GPWG,BIN,GROUP,HIST
#
# Add --workers=<number> to work on fewer than 12 surveys at once, for example
# --workers=4 for the ALL files.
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
#   estimates mean, median, inequality and
#             poverty of each survey       pipdata::pd_survey_estimates()
#   record    record the exact files used  pipdata::pd_release_record()
#   all       aux, download, validate, process, estimates and record
#
# Every stage starts a fresh R session, finds the pipeline drive by its
# address, and points R at the release. `validate`, `process` and `estimates`
# read and write only our own drive. When something fails in them, or the drive
# is lost, they get one second try; work already saved is not done again. Every
# other stage, and any other error, waits for the analyst, who gives the same
# command again (SYSTEM_DESIGN.md, section 6).

release  <- "20261207"
identity <- "TEST"

drive_wait_seconds <- 300
drive_lost_status  <- 75L
some_failed_status <- 76L
own_drive_stages   <- c("validate", "process", "estimates")

stages    <- c(
  "check", "release", "aux", "download", "validate", "process", "estimates",
  "record"
)
chain     <- c("aux", "download", "validate", "process", "estimates", "record")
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

# Modules, separated by commas. NULL means all of them.
modules_flag <- grep("^--modules=", arguments, value = TRUE)
modules <- if (length(modules_flag) > 0L) {
  strsplit(sub("^--modules=", "", modules_flag), ",", fixed = TRUE)[[1L]]
}

# How many surveys to work on at once: --workers=<number>. The ALL files are
# up to 900 MB each, so fewer of them fit in memory together.
workers_flag <- grep("^--workers=", arguments, value = TRUE)
workers      <- if (length(workers_flag) > 0L) {
  as.integer(sub("^--workers=", "", workers_flag))
} else {
  12L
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
    modules_flag, workers_flag, countries_file_flag, times_flag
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

if (is.na(stage) || !stage %in% c(stages, "all")) {
  stop(
    "Give one stage: ", paste(c(stages, "all"), collapse = ", "),
    call. = FALSE
  )
}

source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")


# ---- Supervisor: start the stage, with one second try on our own drive -----

run_one_stage <- function(stage) {
  script <- "tools/release-run/run-release.R"
  # caffeinate keeps the Mac awake while the stage runs. Windows has none.
  on_windows <- .Platform$OS.type == "windows"
  program <- if (on_windows) {
    file.path(R.home("bin"), "Rscript.exe")
  } else {
    "/usr/bin/caffeinate"
  }
  command <- c(
    if (!on_windows) c("-i", "Rscript"),
    "--no-init-file", script, stage, countries,
    if (bootstrap) "--bootstrap",
    if (clean_only) "--clean-only",
    if (force) "--force",
    survey_flag,
    modules_flag,
    workers_flag,
    times_flag,
    "--worker"
  )

  status <- system2(program, command)
  can_try_again <- stage %in% own_drive_stages &&
    status %in% c(some_failed_status, drive_lost_status)
  if (!can_try_again) {
    return(status)
  }

  # The second try does only what is not saved yet. Its result is final.
  now <- format(Sys.time(), "%H:%M")
  if (status == drive_lost_status) {
    message(
      now, " The pipeline drive was lost. One second try in ",
      drive_wait_seconds, " seconds."
    )
    Sys.sleep(drive_wait_seconds)
  } else {
    message(now, " Some failed. They are tried once more.")
  }

  return(system2(program, command))
}

if (!is_worker) {
  with_failures <- character()
  for (one in if (identical(stage, "all")) chain else stage) {
    message(format(Sys.time(), "%H:%M"), " Stage '", one, "' starts.")
    status <- run_one_stage(one)
    if (status == some_failed_status) {
      with_failures <- c(with_failures, one)
    } else if (status != 0L) {
      message(
        format(Sys.time(), "%H:%M"), " Stage '", one, "' stopped",
        if (status == drive_lost_status) {
          ": the pipeline drive was lost. Give the same command again to go on."
        } else {
          ". The error is above."
        },
        " What is saved is kept."
      )
      quit(save = "no", status = status)
    }
  }
  if (length(with_failures) > 0L) {
    message(
      "Finished, with failures in: ",
      paste(with_failures, collapse = ", "),
      ". The reasons are above, under each stage."
    )
    quit(save = "no", status = some_failed_status)
  }
  quit(save = "no", status = 0L)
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
if (!nzchar(github_token) && nzchar(Sys.which("gh"))) {
  github_token <- system2("gh", c("auth", "token"), stdout = TRUE)
}
# The Mac's keychain does not always answer. Only `release`, `aux` and
# `record` read GitHub, so the other stages go on without the sign-in.
if (length(github_token) != 1L) {
  message("No GitHub sign-in in this session.")
  github_token <- ""
}
Sys.setenv(GITHUB_PAT = github_token, GH_PASS = github_token)

use_main_library()

# Most of the time is spent waiting for the network drive, so the stages work
# on several surveys at once. pipdata records what was done every 100 files:
# each record rewrites the shared lists, which takes about half a minute. If
# the run stops, at most the last 100 files are done again.
surveys_per_record <- 100L
options(
  pipdata.workers = workers,
  pipdata.manifest_checkpoint_n = surveys_per_record
)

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
    installed_here <- rownames(utils::installed.packages(main_library))
    not_installed  <- setdiff(packages, installed_here)
    if (length(not_installed) > 0L) {
      stop(
        "Not installed: ", paste(not_installed, collapse = ", "),
        ". Run tools/release-run/install-main.R first.",
        call. = FALSE
      )
    }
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

    invisible(update_log)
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
  #
  # The list of validated files is saved at the end of a call. Every country
  # is half an hour of work, so the countries go in groups of 10: an error or
  # a lost drive costs one group. What is validated already is not read again.
  validate = function() {
    set_working_release()
    selected <- countries
    if (is.null(selected)) {
      downloaded <- pipload::pip_read(
        "dlw_gmd_inv", alias = "dlw_inv", verbose = FALSE
      )
      selected <- sort(unique(toupper(downloaded$Country_code)))
    }
    groups <- split(selected, ceiling(seq_along(selected) / 10))
    validations <- list()

    for (group in groups) {
      result <- pipdata::pipdata_dlw_process(
        inv_gmd_list      = "dlw_gmd_inv",
        get_dlw_data      = FALSE,
        validate_dlw_data = TRUE,
        release           = release,
        identity          = identity,
        countries         = group,
        modules           = modules
      )
      summary <- result$validation$summary
      message(
        format(Sys.time(), "%H:%M"), " Validation ", group[[1L]], " to ",
        group[[length(group)]], ": ", result$outcome, ", ",
        length(summary$surveys_valid), " valid, ",
        length(summary$surveys_invalid), " invalid, ",
        length(summary$surveys_failed), " failed."
      )
      if (isTRUE(nrow(result$validation$failures) > 0L)) {
        print(result$validation$failures)
      }
      if (identical(result$outcome, "failed")) {
        stop("Validation was not saved for this group.", call. = FALSE)
      }
      validations <- c(validations, list(result$validation))
    }

    invisible(validations)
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
      modules    = modules,
      force_surveys = if (force) survey,
      checkpoint_size = surveys_per_record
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

  # Step 6. The estimates of each price-adjusted poverty-calculator file, one
  # saved table per estimate (estimate_mean, estimate_gini, ...) in the
  # release's inventory store. A file whose estimates were calculated from
  # its newest version, with the same method, is not calculated again.
  estimates = function() {
    set_working_release()

    result <- pipdata::pd_survey_estimates(countries = countries, verbose = TRUE)
    options(width = 200L)
    print(result$tables)
    print(result$files[, .(files = .N), by = .(estimate, status)], nrows = 100L)
    failed <- result$files[result$files$status == "failed", ]
    if (nrow(failed) > 0L) {
      message("Estimates that failed:")
      print(failed, nrows = 1000L)
    }

    invisible(result)
  },

  # Step 7. The release record: one table, in the release's inventory store,
  # that names the exact version of every file the release uses (cleaned
  # data, metadata and price-adjusted file of each processed survey in PFW,
  # the tables of estimates, plus CPI, PPP, population and PFW). Stops and saves nothing when a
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
    message("Processed files that lack an estimate:")
    print(saved$files_without_estimates, nrows = 1000L)

    invisible(saved)
  }
)

# How many parts of a stage failed, from what the stage returned: datasets in
# `aux`, surveys or files in the others. Every stage needs an entry, so a new
# stage cannot end without saying it. A survey that breaks PIP's rules is a
# result of `validate`, not a failure of it. `record` lists what is missing,
# and stops when it cannot be saved.
none_failed <- function(result) 0L

dlw_failed <- function(part) {
  if (part$outcome %in% c("success", "no_work")) {
    return(0L)
  }
  # "failed" with no failed survey means that the list was not saved.
  max(1L, part$summary$n_failed)
}

count_failed <- list(
  check     = none_failed,
  release   = none_failed,
  # pipaux writes one error for each step of a dataset that failed.
  aux       = function(result) {
    errors <- result$logmeta[result$event == "error"]
    length(unique(lapply(errors, function(error) error$measure)))
  },
  download  = function(result) dlw_failed(result$acquisition),
  validate  = function(result) sum(vapply(result, dlw_failed, integer(1))),
  process   = function(result) result$counts$failed,
  estimates = function(result) sum(result$files$status == "failed"),
  record    = none_failed
)
stopifnot(identical(names(count_failed), names(run_stage)))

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

# To see where the time goes: PIP_PROFILE=<file> keeps R's profile of the main
# session (read it with summaryRprof()).
if (nzchar(Sys.getenv("PIP_PROFILE"))) {
  Rprof(Sys.getenv("PIP_PROFILE"), interval = 0.05, event = "elapsed")
}

# The number macOS gives a drive when it attaches it. Another number later, or
# none, means that the drive was lost during the stage, even if it is back.
# Windows gives no number, so there it only says whether the folder answers.
drive_number <- function() {
  if (.Platform$OS.type == "windows") {
    return(as.character(dir.exists(pipeline_folder)))
  }
  number <- suppressWarnings(system2(
    "stat", c("-f", "%d", shQuote(pipeline_folder)),
    stdout = TRUE, stderr = FALSE
  ))
  paste(as.character(number), collapse = "")
}

drive_at_start <- drive_number()
stage_started <- Sys.time()
result <- tryCatch(
  run_stage[[stage]](),
  error = function(e) e
)
drive_was_lost <- !identical(drive_number(), drive_at_start)
write_stage_time(
  stage_started,
  Sys.time(),
  if (inherits(result, "error")) "error" else "finished"
)

if (inherits(result, "error")) {
  # Tell a lost drive from any other error: only the first can get a second
  # try. The other is a real one: show it and stop.
  if (drive_was_lost) {
    message("Stage '", stage, "' stopped: ", conditionMessage(result))
    quit(save = "no", status = drive_lost_status)
  }

  stop(result)
}

if (!is.null(result) && stage %in% c("download", "process")) {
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

# A run that stopped before its end is not a finished stage, although pipdata
# returns its result like any other. What failed because the drive went away
# is told as a lost drive, not as a failed survey.
failed      <- count_failed[[stage]](result)
was_stopped <- inherits(result, "pipdata_pipeline_result") &&
  isTRUE(result$terminal)

if (drive_was_lost && (was_stopped || failed > 0L)) {
  quit(save = "no", status = drive_lost_status)
}
if (was_stopped) {
  stop("Stage '", stage, "' stopped before its end.", call. = FALSE)
}
if (failed > 0L) {
  message("Stage '", stage, "' finished, with ", failed, " failed.")
  quit(save = "no", status = some_failed_status)
}

message("Stage '", stage, "' finished.")
