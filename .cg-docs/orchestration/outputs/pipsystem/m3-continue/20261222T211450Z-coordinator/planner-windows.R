# How long does stamp's planner take on this computer when every file is
# current? Based on planner-timing.R (December 22, 2026). Made-up files only.
#
# In any R window (RStudio, Positron, R):
#   source("<task folder>/planner-windows.R")
#   planner_timing()
#
# It installs two versions of stamp in R's own temporary folder, saves 20
# made-up files in the task folder in kilo_temp, times the plan with each
# version, reads small auxiliary files on the release share (read only, no
# survey), deletes what it made, and prints one table. The table is also saved
# in the task folder, so nothing has to be copied by hand.
#
# planner_timing(release_share = TRUE) also saves the made-up files in a new
# folder on the release share, and deletes it. It needs Andres's approval.

VERSIONS <- c(
  df67ba4 = "df67ba4b5a8ce37990a14acd008fbdbad62e1c97",
  b975f9a = "b975f9a52c7a1bea179fd7384183f3dc4f16bce6"
)
# Short names: Windows allows about 260 characters for a full path.
TASK <- "m3-planner-win"
TEMP_SERVER    <- "wbgmsddg001.wb.ad.worldbank.org"
RELEASE_SERVER <- "w1wbgencifs01.wb.ad.worldbank.org"
ON_WINDOWS <- .Platform$OS.type == "windows"

# ---- Addresses ---------------------------------------------------------------

share_folder <- function(server, share) {
  if (ON_WINDOWS) {
    return(sprintf("//%s/%s", server, share))
  }

  mounted <- system2("mount", stdout = TRUE)
  row <- grep(sprintf("@%s/%s on ", server, share), mounted,
              value = TRUE, fixed = TRUE)
  if (length(row) != 1L) {
    stop("The share ", server, "/", share, " is not connected.", call. = FALSE)
  }

  return(sub("^.* on (.+) \\(smbfs.*$", "\\1", row))
}

task_folder <- function() {
  return(file.path(share_folder(TEMP_SERVER, "povcalnet"),
                   "01.personal/wb384996/temp/kilo_temp", TASK))
}

release_folder <- function() {
  return(file.path(share_folder(RELEASE_SERVER, "pip"),
                   "PIP_ingestion_pipeline_v2"))
}

seconds <- function(code) {
  return(system.time(code)[["elapsed"]])
}

# ---- Work done in a separate R process, with one version of stamp ------------

made_up_request <- function(store, i) {
  # Six named inputs, as the price adjustment stage has.
  parts <- list(calculation = "v1", clean_data = i, metadata = i,
                aux_cpi = i, aux_ppp = i, aux_pop = i)
  components <- lapply(parts, function(value) {
    list(hash = secretbase::sha256(as.character(value)),
         algorithm = "sha256", schema = "demo-v1")
  })

  return(list(
    schema = 1L, path = file.path(store, sprintf("f%05d.rds", i)),
    root = TRUE, parents = list(), required_components = names(parts),
    components = components, semantic_schema = NULL, semantic = list(),
    format = "rds"
  ))
}

make_plan <- function(requests) {
  return(stamp::st_plan_rebuild(
    vapply(requests, `[[`, "", "path"),
    include_targets = TRUE, requests = requests
  ))
}

save_files <- function(store, files, limit) {
  spent <- 0
  for (i in seq_len(files)) {
    # The time already used per file sets the limit.
    if (i > 1L && spent * i / (i - 1) > limit) {
      break
    }
    spent <- spent + seconds(stamp::st_rebuild(
      make_plan(list(made_up_request(store, i))),
      rebuild_fun = function(path, parents) {
        list(x = basename(path), format = "rds")
      }
    ))
    saved <- i
  }

  return(list(saved = saved, seconds_each = spent / saved))
}

count_disk_calls <- function(requests) {
  # Only the outermost call counts, so no second is counted twice.
  seen <- new.env()
  seen$depth <- 0L
  seen$rows  <- list()
  watch <- list(
    fs = c("file_exists", "dir_exists", "dir_ls", "file_info", "path_real",
           "link_exists"),
    base = c("file.exists", "dir.exists", "file.info", "readRDS",
             "normalizePath", "list.files", "readLines"),
    qs2 = "qs_read", jsonlite = "read_json", secretbase = "siphash13"
  )

  for (package in names(watch)) for (name in watch[[package]]) local({
    space <- asNamespace(package)
    real  <- get(name, envir = space)
    key   <- paste(package, name, sep = "::")
    is_hash <- name == "siphash13"
    wrapped <- function(...) {
      in_memory <- is_hash && !"file" %in% ...names()
      if (seen$depth > 0L || in_memory) {
        return(real(...))
      }
      seen$depth <- 1L
      on.exit(seen$depth <- 0L)
      begin <- proc.time()[["elapsed"]]
      value <- real(...)
      seen$rows[[length(seen$rows) + 1L]] <- data.frame(
        call = key, seconds = proc.time()[["elapsed"]] - begin
      )
      value
    }
    where <- if (package == "base") baseenv() else space
    unlockBinding(name, where)
    assign(name, wrapped, envir = where)
  })

  make_plan(requests)

  rows  <- do.call(rbind, seen$rows)
  files <- length(requests)
  calls <- data.frame(
    calls_per_file = c(tapply(rows$seconds, rows$call, length)) / files,
    ms_per_call    = 1000 * c(tapply(rows$seconds, rows$call, mean)),
    ms_per_file    = 1000 * c(tapply(rows$seconds, rows$call, sum)) / files
  )

  return(calls[order(-calls$ms_per_file), ])
}

time_plans <- function(store, files) {
  requests <- lapply(seq_len(files), function(i) made_up_request(store, i))
  times <- vapply(1:2, function(k) seconds(p <<- make_plan(requests)), 0)
  if (!all(p$decision == "skip")) {
    stop("Not every file was current: ",
         paste(unique(p$decision), collapse = ", "))
  }

  return(list(ms_per_file = 1000 * times / files,
              calls = count_disk_calls(requests)))
}

run_child <- function(arguments) {
  options(cli.default_handler = function(...) NULL)
  store <- arguments[[2L]]
  files <- as.integer(arguments[[3L]])
  stamp::st_init(store, alias = "timing", verbose = FALSE)

  result <- if (arguments[[1L]] == "save") {
    save_files(store, files, limit = as.numeric(arguments[[4L]]))
  } else {
    time_plans(store, files)
  }
  result$sha <- utils::packageDescription("stamp")$RemoteSha

  saveRDS(result, arguments[[5L]])
}

# ---- Round trip --------------------------------------------------------------

ping_line <- function(server) {
  count <- if (ON_WINDOWS) "-n" else "-c"
  lines <- tryCatch(
    suppressWarnings(system2("ping", c(count, "10", server), stdout = TRUE)),
    error = function(e) "no answer"
  )

  return(trimws(utils::tail(lines[nzchar(lines)], 1L)))
}

time_small_calls <- function(files) {
  # <files> are saved objects: a folder with the object and its record.
  objects <- file.path(files, basename(files))
  records <- file.path(files, "stmeta",
                       paste0(basename(files), ".stmeta.json"))
  ms <- function(code) 1000 * seconds(code) / length(files)

  exists <- ms(for (f in objects) stopifnot(fs::file_exists(f)))
  list   <- ms(for (f in files) fs::dir_ls(f))
  read   <- ms(for (f in records) secretbase::siphash13(file = f))

  return(c(exists = exists, list = list, read = read))
}

auxiliary_files <- function() {
  tables <- c("censoring", "countries", "country_list", "cp", "cpi",
              "dictionary", "gdm", "gdp", "income_groups", "indicators",
              "metadata", "metaregion", "missing_data", "nan", "npl", "pce",
              "pfw", "pop", "ppp", "ppp_vintage", "regions", "sna", "wdi",
              "weo")
  releases <- c("20260401_TEST", "20261207_TEST")
  folders  <- file.path(release_folder(), "aux_repository/aux_data", releases)

  return(as.vector(outer(folders, paste0(tables, ".qs2"), file.path)))
}

# ---- The whole test ----------------------------------------------------------

delete_folder <- function(folder) {
  # On a share a folder can stay for a moment after its files are gone.
  stopifnot(grepl("^m3-planner-timing-", basename(folder)))
  for (attempt in 1:10) {
    unlink(folder, recursive = TRUE, force = TRUE)
    if (!dir.exists(folder)) {
      break
    }
    Sys.sleep(3)
  }

  return(!dir.exists(folder))
}

planner_timing <- function(files = 20L, limit = 900, release_share = FALSE) {
  say <- function(...) {
    message(format(Sys.time(), "%H:%M:%S "), ...)
    utils::flush.console()
  }

  task <- task_folder()
  if (!dir.exists(task)) {
    stop("This folder cannot be reached: ", task, call. = FALSE)
  }
  needed <- c("cli", "fs", "rlang", "secretbase", "jsonlite", "data.table",
              "nanoparquet", "qs2")
  absent <- needed[!nzchar(vapply(needed, function(p) {
    system.file(package = p)
  }, ""))]
  if (length(absent)) {
    stop("Install these packages first: ", paste(absent, collapse = ", "),
         call. = FALSE)
  }

  # Everything below is deleted at the end, also after an error.
  name   <- paste0("m3-planner-timing-", if (ON_WINDOWS) "win" else "mac")
  stores <- c(kilo_temp = file.path(task, name))
  if (release_share) {
    stores[["release_share"]] <- file.path(release_folder(),
                                            "testing_folder", name)
  }
  if (any(dir.exists(stores))) {
    stop("A folder of an earlier test is still there: ",
         paste(stores[dir.exists(stores)], collapse = ", "), call. = FALSE)
  }
  local <- tempfile("m3-planner-timing-")
  dir.create(local)
  old_libraries <- Sys.getenv("R_LIBS", unset = NA)
  libraries <- .libPaths()
  on.exit({
    gone <- vapply(c(stores, local), delete_folder, NA)
    say("test folders deleted: ", all(gone))
    if (is.na(old_libraries)) {
      Sys.unsetenv("R_LIBS")
    } else {
      Sys.setenv(R_LIBS = old_libraries)
    }
  })
  use_version <- function(version) {
    Sys.setenv(R_LIBS = paste(c(file.path(local, version), libraries),
                              collapse = .Platform$path.sep))
  }

  script <- file.path(local, "planner-windows.R")
  file.copy(file.path(task, "planner-windows.R"), script)
  child <- function(action, version, store, files) {
    use_version(version)
    out <- tempfile("result-", local, ".rds")
    log <- tempfile("log-", local, ".txt")
    system2(file.path(R.home("bin"), "Rscript"),
            c("--vanilla", shQuote(script), action, shQuote(store), files,
              limit, shQuote(out)),
            stdout = log, stderr = log)
    if (!file.exists(out)) {
      stop("stamp ", version, " could not ", action, " in ", store, ":\n",
           paste(utils::tail(readLines(log, warn = FALSE), 15L),
                 collapse = "\n"), call. = FALSE)
    }
    result <- readRDS(out)
    stopifnot(identical(result$sha, VERSIONS[[version]]))
    return(result)
  }

  for (version in names(VERSIONS)) {
    say("installing stamp ", version, " in a throwaway folder")
    package <- sprintf("stamp-%s.tar.gz", version)
    file.copy(file.path(task, package), file.path(local, package))
    dir.create(file.path(local, version))
    use_version(version)
    log <- system2(
      file.path(R.home("bin"), "R"),
      c("CMD", "INSTALL", "--no-docs", "--no-multiarch",
        paste0("--library=", shQuote(file.path(local, version))),
        shQuote(file.path(local, package))),
      stdout = TRUE, stderr = TRUE
    )
    # Without this check R would go on with another installed stamp.
    record <- file.path(local, version, "stamp", "DESCRIPTION")
    if (!file.exists(record) ||
        read.dcf(record, "RemoteSha")[[1L]] != VERSIONS[[version]]) {
      stop("stamp ", version, " was not installed:\n",
           paste(utils::tail(log, 15L), collapse = "\n"), call. = FALSE)
    }
  }

  say("measuring the round trip to both servers (reads only)")
  temp_ping    <- ping_line(TEMP_SERVER)
  release_ping <- ping_line(RELEASE_SERVER)
  small <- list(release_share = time_small_calls(auxiliary_files()))

  results <- list()
  for (place in names(stores)) {
    store <- stores[[place]]
    dir.create(store)
    say("saving ", files, " made-up files in ", place)
    saved <- child("save", "df67ba4", store, files)
    count <- saved$saved
    made_up <- file.path(store, sprintf("f%05d.rds", seq_len(count)))
    if (place == "kilo_temp") {
      small[[place]] <- time_small_calls(made_up)
    }
    plans <- lapply(names(VERSIONS), function(version) {
      say("timing the plan with stamp ", version, " in ", place)
      child("plan", version, store, count)
    })
    names(plans) <- names(VERSIONS)
    results[[place]] <- list(saved = saved, plans = plans)
  }

  # ---- One short table -------------------------------------------------------
  column <- function(place) {
    r <- results[[place]]
    s <- small[[place]]
    plan <- function(version) {
      if (is.null(r)) NA else min(r$plans[[version]]$ms_per_file)
    }
    calls <- function(version) {
      if (is.null(r)) NA else sum(r$plans[[version]]$calls$calls_per_file)
    }
    c("does a file exist, ms"            = s[["exists"]],
      "list a folder, ms"                = s[["list"]],
      "read a small file, ms"            = s[["read"]],
      "files saved"                      = if (is.null(r)) NA else r$saved$saved,
      "save one file, ms" =
        if (is.null(r)) NA else 1000 * r$saved$seconds_each,
      "plan one file, stamp df67ba4, ms" = plan("df67ba4"),
      "plan one file, stamp b975f9a, ms" = plan("b975f9a"),
      "disk calls per file, df67ba4"     = calls("df67ba4"),
      "disk calls per file, b975f9a"     = calls("b975f9a"))
  }
  table <- vapply(c(kilo_temp = "kilo_temp", release_share = "release_share"),
                  column, numeric(9L))

  this_computer <- tolower(Sys.info()[["nodename"]])
  same <- sub("\\..*$", "", this_computer) == sub("\\..*$", "", TEMP_SERVER)
  report <- c(
    sprintf("PLANNER TIMING | %s | R %s | %s UTC", Sys.info()[["sysname"]],
            getRversion(), format(Sys.time(), "%Y-%m-%d %H:%M", tz = "UTC")),
    paste("kilo_temp is on this same computer:", if (same) "YES" else "no"),
    paste("ping kilo_temp server:    ", temp_ping),
    paste("ping release share server:", release_ping),
    "",
    utils::capture.output(print(round(table, 1))),
    "",
    "Details for Claude: both plan times, and the disk calls per file",
    unlist(lapply(names(results), function(place) {
      lapply(names(VERSIONS), function(version) {
        plan <- results[[place]]$plans[[version]]
        c(sprintf("%s, %s: %s ms per file", place, version,
                  paste(round(plan$ms_per_file, 1), collapse = " and ")),
          utils::capture.output(print(round(plan$calls, 2))))
      })
    }))
  )
  result_file <- file.path(task, sprintf(
    "result-%s-%s.txt", if (ON_WINDOWS) "windows" else "mac",
    format(Sys.time(), "%Y%m%dT%H%M%SZ", tz = "UTC")
  ))
  writeLines(report, result_file)
  cat(report[seq_len(6L + nrow(table))], sep = "\n")
  say("saved in ", result_file)

  return(invisible(results))
}

child_arguments <- commandArgs(trailingOnly = TRUE)
if (length(child_arguments) == 5L &&
    child_arguments[[1L]] %in% c("save", "plan")) {
  run_child(child_arguments)
}
