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

# One survey, by the name of its validated file. Empty means no choice.
survey_flag <- grep("^--survey=", arguments, value = TRUE)
survey      <- sub("^--survey=", "", survey_flag)

# Country codes after the stage; NULL means every country.
countries <- setdiff(
  arguments[-1L],
  c("--worker", "--bootstrap", survey_flag)
)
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
    survey_flag,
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
      inv       = validated,
      verbose   = TRUE,
      bootstrap = bootstrap,
      countries = countries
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

result <- tryCatch(
  run_stage[[stage]](),
  error = function(e) {
    # A stage that failed because the drive went away is tried again later.
    # Any other error is a real one: show it and stop.
    if (!dir.exists(pipeline_folder)) {
      message("Stage '", stage, "' stopped: ", conditionMessage(e))
      quit(save = "no", status = drive_lost_status)
    }

    stop(e)
  }
)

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

message("Stage '", stage, "' finished.")
