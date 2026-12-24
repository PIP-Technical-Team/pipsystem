# Does stamp accept its own records from Windows and from the Mac, by a drive
# letter and by the network address? Made-up files only.
#
# In any R window on Windows (RStudio, Positron, R):
#   source("<task folder>/records-test.R")
#   records_test()
#
# It installs the new stamp in R's own temporary folder, saves small made-up
# stores in the task folder in kilo_temp, and plans every store it finds there,
# also those saved on the other computer. It changes no installed package and
# reads nothing else. On Windows it uses a free drive letter for a minute and
# gives it back. The answer is printed and saved in the task folder.

STAMP_SHA <- "SHA_IS_FILLED_IN_WHEN_THE_PACKAGE_IS_MADE"
SERVER    <- "<temp-server>"
SHARE     <- "povcalnet"
# Short names: Windows allows about 260 characters for a full path.
INSIDE    <- "01.personal/wb384996/temp/kilo_temp/m3-records"
ON_WINDOWS <- .Platform$OS.type == "windows"
SYSTEM     <- if (ON_WINDOWS) "win" else "mac"

# ---- Addresses of the task folder --------------------------------------------

network_folder <- function() {
  if (ON_WINDOWS) {
    return(file.path(sprintf("//%s/%s", SERVER, SHARE), INSIDE))
  }

  mounted <- system2("mount", stdout = TRUE)
  row <- grep(sprintf("@%s/%s on ", SERVER, SHARE), mounted,
              value = TRUE, fixed = TRUE)
  if (length(row) != 1L) {
    stop("The share ", SERVER, "/", SHARE, " is not connected.", call. = FALSE)
  }

  return(file.path(sub("^.* on (.+) \\(smbfs.*$", "\\1", row), INSIDE))
}

connect_drive <- function() {
  # A free letter, given back at the end of the test.
  letters_free <- Filter(function(x) !dir.exists(paste0(x, ":/")),
                         rev(LETTERS[8:26]))
  drive  <- paste0(letters_free[[1L]], ":")
  target <- sprintf("\\\\%s\\%s", SERVER, SHARE)

  ways <- list(
    "net use" = list(on  = c("use", drive, target, "/persistent:no"),
                     off = c("use", drive, "/delete", "/y"), program = "net"),
    "subst"   = list(on  = c(drive, target), off = c(drive, "/D"),
                     program = "subst")
  )
  for (way in names(ways)) {
    call <- ways[[way]]
    said <- suppressWarnings(system2(call$program, call$on,
                                     stdout = TRUE, stderr = TRUE))
    if (dir.exists(file.path(drive, INSIDE))) {
      return(list(folder = file.path(drive, INSIDE), way = way,
                  give_back = function() {
                    suppressWarnings(system2(call$program, call$off,
                                             stdout = TRUE, stderr = TRUE))
                  }))
    }
  }

  stop("No drive letter could be connected:\n",
       paste(said, collapse = "\n"), call. = FALSE)
}

# ---- Work done in a separate R process ---------------------------------------

part <- function(x) {
  list(hash = secretbase::sha256(x), algorithm = "sha256", schema = "demo-v1")
}

request <- function(store, file, parents = character()) {
  pins <- lapply(parents, function(parent) {
    list(path = file.path(store, parent),
         version_id = stamp::st_latest(parent, alias = "records"))
  })

  return(list(
    schema = 1L, path = file.path(store, file), root = !length(pins),
    parents = pins, required_components = "calculation",
    components = list(calculation = part("v1")), semantic_schema = NULL,
    semantic = list(), format = "rds"
  ))
}

# Capital letters on purpose, and parents whose order changes without them.
all_requests <- function(store) {
  list(
    request(store, "b_list.rds"),
    request(store, "COL_2010.rds", c("b_list.rds", "Price_A.rds")),
    request(store, "PER_2019.rds")
  )
}

plan <- function(requests) {
  stamp::st_plan_rebuild(vapply(requests, `[[`, "", "path"),
                         include_targets = TRUE, requests = requests)
}

save_store <- function(store) {
  save <- function(x, file, parents = NULL) {
    stamp::st_save(x, file, alias = "records", verbose = FALSE,
                   parents = parents)
  }
  # Two files saved without a record; the second one names the first.
  raw <- save(1:3, "Raw_B.rds")
  save(4:6, "Price_A.rds", list(list(path = file.path(store, "Raw_B.rds"),
                                     version_id = raw$version_id)))

  build <- function(path, parents) list(x = basename(path), format = "rds")
  for (i in 1:2) {
    done <- stamp::st_rebuild(plan(all_requests(store)[i]), build)
    stopifnot(identical(done$status, "built"))
  }
  # A failure whose record must also be recognized everywhere.
  failed <- all_requests(store)[[3L]]
  stamp::st_record_outcome(failed$path, "failed", failed, alias = "records",
    failure = list(class = "deterministic", message = "made-up"))
}

save_other_store <- function(store, taken_from) {
  # Another store with the same file name and a record taken from the first.
  file <- "PER_2019.rds"
  stamp::st_save(1:3, file, alias = "records", verbose = FALSE)
  stamp::st_rebuild(plan(list(request(store, "b_list.rds"))),
    function(path, parents) list(x = basename(path), format = "rds"))
  for (item in c("executions", "current-execution.json")) {
    stopifnot(file.copy(file.path(taken_from, file, item),
                        file.path(store, file), recursive = TRUE))
  }
}

run_child <- function(arguments) {
  options(cli.default_handler = function(...) NULL)
  store <- arguments[[2L]]
  stamp::st_opts(store_file_hash = TRUE)
  stamp::st_init(store, alias = "records", verbose = FALSE)

  result <- switch(arguments[[1L]],
    save  = save_store(store),
    other = save_other_store(store, arguments[[3L]]),
    plan  = {
      requests <- all_requests(store)
      if (grepl("-other$", store)) {
        requests <- requests[3L]
      }
      out <- plan(requests)
      data.frame(file = basename(vapply(requests, `[[`, "", "path")),
                 answer = paste(out$decision, out$reason)[
                   match(tolower(basename(vapply(requests, `[[`, "", "path"))),
                         tolower(basename(out$path)))])
    }
  )

  saveRDS(list(result = result, sha = utils::packageDescription("stamp")$RemoteSha,
               address = stamp:::.st_normalize_path(store)),
          arguments[[4L]])
}

# ---- The whole test ----------------------------------------------------------

EXPECTED <- c("b_list.rds" = "skip current", "COL_2010.rds" = "skip current",
              "PER_2019.rds" = "blocked deterministic_failure")
EXPECTED_OTHER <- c("PER_2019.rds" = "blocked invalid_state")
IN_WORDS <- c("skip current" = "nothing to do",
              "blocked deterministic_failure" = "known failure, waits for review",
              "blocked invalid_state" = "refused")

records_test <- function() {
  say <- function(...) {
    message(format(Sys.time(), "%H:%M:%S "), ...)
    utils::flush.console()
  }

  task <- network_folder()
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

  # Given back or deleted at the end, also after an error.
  local <- tempfile("m3-records-")
  dir.create(local)
  old_libraries <- Sys.getenv("R_LIBS", unset = NA)
  drive <- NULL
  on.exit({
    unlink(local, recursive = TRUE, force = TRUE)
    if (!is.null(drive)) {
      drive$give_back()
    }
    if (is.na(old_libraries)) {
      Sys.unsetenv("R_LIBS")
    } else {
      Sys.setenv(R_LIBS = old_libraries)
    }
  })

  say("installing the new stamp in a throwaway folder")
  library_folder <- file.path(local, "library")
  dir.create(library_folder)
  Sys.setenv(R_LIBS = paste(c(library_folder, .libPaths()),
                            collapse = .Platform$path.sep))
  package <- sprintf("stamp-%s.tar.gz", substr(STAMP_SHA, 1L, 7L))
  for (file in c(package, "records-test.R")) {
    stopifnot(file.copy(file.path(task, file), file.path(local, file)))
  }
  log <- system2(
    file.path(R.home("bin"), "R"),
    c("CMD", "INSTALL", "--no-docs", "--no-multiarch",
      paste0("--library=", shQuote(library_folder)),
      shQuote(file.path(local, package))),
    stdout = TRUE, stderr = TRUE
  )
  # Without this check R would go on with another installed stamp.
  record <- file.path(library_folder, "stamp", "DESCRIPTION")
  if (!file.exists(record) ||
      read.dcf(record, "RemoteSha")[[1L]] != STAMP_SHA) {
    stop("stamp was not installed:\n",
         paste(utils::tail(log, 15L), collapse = "\n"), call. = FALSE)
  }

  child <- function(action, store, extra = "none") {
    out <- tempfile("result-", local, ".rds")
    log <- tempfile("log-", local, ".txt")
    system2(file.path(R.home("bin"), "Rscript"),
            c("--vanilla", shQuote(file.path(local, "records-test.R")),
              action, shQuote(store), shQuote(extra), shQuote(out)),
            stdout = log, stderr = log)
    if (!file.exists(out)) {
      stop("stamp could not ", action, " ", store, ":\n",
           paste(utils::tail(readLines(log, warn = FALSE), 15L),
                 collapse = "\n"), call. = FALSE)
    }
    answer <- readRDS(out)
    stopifnot(identical(answer$sha, STAMP_SHA))
    return(answer)
  }

  folders <- c(network = task)
  if (ON_WINDOWS) {
    drive <- connect_drive()
    folders[["drive letter"]] <- drive$folder
    say("drive letter connected with ", drive$way, ": ", drive$folder)
  }

  # Save one store by each address, unless an earlier run did it.
  for (by in names(folders)) {
    name  <- paste0(SYSTEM, if (by == "network") "-net" else "-drive")
    store <- file.path(folders[[by]], name)
    if (dir.exists(store)) {
      next
    }
    say("saving made-up files by ", by)
    dir.create(store)
    child("save", store)
    other <- paste0(store, "-other")
    dir.create(other)
    child("other", other, store)
  }

  # Plan every store by every address of this computer.
  stores <- grep("^(win|mac)-", list.dirs(task, full.names = FALSE,
                                          recursive = FALSE), value = TRUE)
  rows <- list()
  for (name in sort(stores)) for (by in names(folders)) {
    say("planning ", name, " by ", by)
    seen <- child("plan", file.path(folders[[by]], name))
    want <- if (grepl("-other$", name)) EXPECTED_OTHER else EXPECTED
    answer <- seen$result$answer
    words  <- unname(IN_WORDS[answer])
    rows[[length(rows) + 1L]] <- data.frame(
      saved_by = name, planned_by = by, file = seen$result$file,
      answer = ifelse(is.na(words), answer, words),
      as_expected = answer == unname(want[seen$result$file]),
      address = seen$address
    )
  }
  table <- do.call(rbind, rows)

  good   <- all(table$as_expected)
  report <- c(
    sprintf("RECORDS TEST | %s | R %s | stamp %s | %s UTC",
            Sys.info()[["sysname"]], getRversion(), substr(STAMP_SHA, 1L, 7L),
            format(Sys.time(), "%Y-%m-%d %H:%M", tz = "UTC")),
    sprintf("RESULT: %s (%d of %d answers as expected)",
            if (good) "PASS" else "FAIL", sum(table$as_expected), nrow(table)),
    "",
    utils::capture.output(print(table[names(table) != "address"],
                                right = FALSE, row.names = FALSE)),
    "",
    "Addresses as stamp reads them:",
    paste(" ", unique(table$address)),
    if (!is.null(drive)) paste("drive letter connected with:", drive$way)
  )
  file <- file.path(task, sprintf("result-%s-%s.txt", SYSTEM,
    format(Sys.time(), "%Y%m%dT%H%M%SZ", tz = "UTC")))
  writeLines(report, file)
  cat(report, sep = "\n")
  say("saved in ", file)

  return(invisible(table))
}

child_arguments <- commandArgs(trailingOnly = TRUE)
if (length(child_arguments) == 4L &&
    child_arguments[[1L]] %in% c("save", "other", "plan")) {
  run_child(child_arguments)
}
