# The addresses of the shared folders are private, so they live in files that
# Git ignores, one address per file, in the pipsystem folder:
#   .pip-local-root   the pipeline folder
#   .pip-kilo-temp    the folder for temporary PIP files (kilo_temp)
# On macOS an address starts with smb://. On Windows it is the network path,
# written with / and starting with //.
read_pip_main <- function(
  project_root,
  survey_folder = FALSE,
  settings_file = ".pip-local-root"
) {
  settings <- file.path(project_root, settings_file)
  if (!file.exists(settings)) {
    rlang::abort(paste("No pipeline folder configured in", settings))
  }

  path <- trimws(readLines(settings, n = 2L, warn = FALSE))
  if (length(path) != 1L || !nzchar(path)) {
    rlang::abort(paste("Expected one absolute pipeline folder in", settings))
  }

  if (startsWith(path, "smb://")) {
    parts <- strsplit(sub("^smb://", "", path), "/", fixed = TRUE)[[1L]]
    if (length(parts) < 3L || any(parts %in% c(".", "..")) ||
        !all(grepl("^[A-Za-z0-9_.-]+$", parts))) {
      rlang::abort(paste("Use an SMB address with a server, share and pipeline",
                         "folder. Do not include credentials."))
    }
    share <- paste(parts[1:2], collapse = "/")
    root <- connect_pip_share(share)
    relative <- if (survey_folder) "pipsystem" else parts[-(1:2)]
    path <- file.path(root, paste(relative, collapse = "/"))
    if (dir.exists(path) && !identical(normalizePath(path), path)) {
      rlang::abort(paste("Configured folder redirects from its expected path:",
                         path))
    }
  } else {
    if (!grepl("^(/|[A-Za-z]:[/\\\\]|\\\\\\\\)", path)) {
      rlang::abort(paste("Expected one absolute pipeline folder in", settings))
    }
    if (survey_folder) {
      if (.Platform$OS.type != "windows" || !grepl("^(//|\\\\\\\\)", path)) {
        rlang::abort(paste("The saved survey requires the configured SMB address",
                           "or a Windows network path."))
      }
      path <- file.path(dirname(path), "pipsystem")
    }
  }

  if (!dir.exists(path) || file.access(path, 4L) != 0L) {
    rlang::abort(paste("Configured pipeline folder is unavailable:", path))
  }

  return(normalizePath(path, winslash = "/", mustWork = TRUE))
}

connect_pip_share <- function(share) {
  if (Sys.info()[["sysname"]] != "Darwin") {
    rlang::abort("Use a Windows network path in .pip-local-root on Windows.")
  }
  url <- paste0("smb://", share)
  connected_roots <- function() {
    lines <- system2("/sbin/mount", c("-t", "smbfs"), stdout = TRUE)
    if (!is.null(attr(lines, "status"))) {
      rlang::abort("Cannot check macOS SMB connections.")
    }
    lines <- grep("^//.* on .* \\(smbfs[,)]", lines, value = TRUE)
    sources <- sub("^//", "", sub(" on .*", "", lines))
    sources <- sub("^[^/]*@", "", sources)
    matches <- lines[tolower(sources) == tolower(share)]
    sub("^//.*? on (.*) \\(smbfs[,)].*$", "\\1", matches, perl = TRUE)
  }

  roots <- connected_roots()
  if (!length(roots)) {
    # Let macOS handle sign-in. Never pass credentials on the command line.
    args <- c("-e", shQuote("on run argv"),
              "-e", shQuote("mount volume (item 1 of argv)"),
              "-e", shQuote("end run"), shQuote(url))
    status <- suppressWarnings(system2("/usr/bin/osascript", args,
                                       stdout = FALSE, stderr = FALSE,
                                       timeout = 60L))
    if (status != 0L) {
      rlang::abort(paste("macOS could not connect to", url))
    }
    roots <- connected_roots()
  }
  if (length(roots) != 1L || !dir.exists(roots) ||
      file.access(roots, 4L) != 0L) {
    rlang::abort(paste("Expected one accessible macOS connection to", url))
  }
  return(normalizePath(roots, mustWork = TRUE))
}
