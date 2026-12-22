# How long does stamp's planner take when every file is current? Small
# made-up files in a subfolder of <root>. Corrects the December 22 script: the
# first save sets the time limit, and no empty folder is left on the share.
# The same saved files can be planned with two versions of stamp.
#
# Usage, from pipsystem (Rscript --vanilla planner-timing.R ...):
#   build  <folder> <files> <limit in seconds>   save files, installed stamp
#   plan   <folder> <files> <label> [library]    time two plans
#   calls  <folder> <files> <label> [library]    time each kind of disk call
#   delete <folder>
# [library] is a folder with another stamp; the release library stays as it is.
source("tools/release-run/main-library.R"); use_main_library()
arguments <- commandArgs(trailingOnly = TRUE)
action <- arguments[[1L]]
base   <- arguments[[2L]]
stopifnot(grepl("^m3-planner-timing-", basename(base)))
if (length(arguments) > 4L) .libPaths(c(arguments[[5L]], .libPaths()))

sha <- function(x) digest::digest(x, algo = "sha256")
request <- function(i) {
  # Six named inputs, as the price adjustment stage has.
  parts <- c(calculation = "v1", clean_data = i, metadata = i, aux_cpi = i,
             aux_ppp = i, aux_pop = i)
  list(
    schema = 1L, path = file.path(base, sprintf("f%05d.rds", i)),
    root = TRUE, parents = list(), required_components = names(parts),
    components = lapply(as.list(parts), function(v) list(
      hash = sha(v), algorithm = "sha256", schema = "demo-v1")),
    semantic_schema = NULL, semantic = list(), format = "rds"
  )
}
plan <- function(requests) stamp::st_plan_rebuild(
  vapply(requests, `[[`, "", "path"), include_targets = TRUE,
  requests = requests)
seconds <- function(code) system.time(code)[["elapsed"]]
start <- function() {
  options(cli.default_handler = function(...) NULL)
  stamp::st_init(base, alias = "timing", verbose = FALSE)
  sha_full <- utils::packageDescription("stamp")$RemoteSha
  if (is.null(sha_full)) "local build" else substr(sha_full, 1L, 7L)
}

if (action == "build") {
  files <- as.integer(arguments[[3L]]); limit <- as.numeric(arguments[[4L]])
  stopifnot(dir.exists(dirname(base)), !dir.exists(base))
  dir.create(base)
  sha_used <- start()
  spent <- 0
  for (i in seq_len(files)) {
    # The time already used per file, first file included, sets the limit.
    if (i > 1L && spent * i / (i - 1) > limit) {
      cat("stopped before file", i, ": time limit\n"); break
    }
    spent <- spent + seconds(stamp::st_rebuild(
      plan(list(request(i))), rebuild_fun = function(path, parents)
        list(x = basename(path), format = "rds")))
    saved <- i
  }
  cat(sprintf("stamp %s | saved %d files | %.2f s each\n",
              sha_used, saved, spent / saved))
}

if (action %in% c("plan", "calls")) {
  # <files> is a number, or a range such as 6:10 for one of several processes.
  range <- as.integer(strsplit(arguments[[3L]], ":", fixed = TRUE)[[1L]])
  range <- if (length(range) == 1L) seq_len(range) else range[1L]:range[2L]
  files <- length(range); label <- arguments[[4L]]
  sha_used <- start()
  all <- lapply(range, request)
}

if (action == "plan") {
  time <- vapply(1:2, function(k) seconds(p <<- plan(all)), 0)
  cat(sprintf(
    "%s | stamp %s | files %d | plan %.2f and %.2f s, %.0f ms per file | current %d\n",
    label, sha_used, files, time[[1L]], time[[2L]], 1000 * min(time) / files,
    sum(p$decision == "skip")))
}

if (action == "calls") {
  # Only the outermost call counts, so no second is counted twice.
  seen <- new.env(); seen$depth <- 0L; seen$rows <- list()
  watch <- list(
    fs = c("file_exists", "dir_exists", "dir_ls", "file_info", "path_real",
           "link_exists"),
    base = c("file.exists", "dir.exists", "file.info", "readRDS",
             "normalizePath", "list.files", "readLines"),
    qs2 = "qs_read", jsonlite = "read_json", secretbase = "siphash13")
  for (package in names(watch)) for (name in watch[[package]]) local({
    space <- asNamespace(package)
    real <- get(name, envir = space)
    key <- paste(package, name, sep = "::")
    hash <- name == "siphash13"
    wrapped <- function(...) {
      if (seen$depth > 0L) return(real(...))
      # In-memory hashes are not disk calls.
      if (hash && !"file" %in% names(list(...))) {
        return(real(...))
      }
      seen$depth <- 1L
      on.exit(seen$depth <- 0L)
      begin <- proc.time()[["elapsed"]]
      value <- real(...)
      seen$rows[[length(seen$rows) + 1L]] <- data.frame(
        call = key, seconds = proc.time()[["elapsed"]] - begin)
      value
    }
    where <- if (package == "base") baseenv() else space
    unlockBinding(name, where); assign(name, wrapped, envir = where)
  })
  total <- seconds(p <- plan(all))
  rows <- do.call(rbind, seen$rows)
  out <- data.frame(
    calls = tapply(rows$seconds, rows$call, length) / files,
    ms_per_call = 1000 * tapply(rows$seconds, rows$call, mean),
    ms_per_file = 1000 * tapply(rows$seconds, rows$call, sum) / files)
  out <- out[order(-out$ms_per_file), ]
  cat(sprintf("%s | stamp %s | files %d | %.0f ms per file | %.1f disk calls per file, %.0f ms\n",
              label, sha_used, files, 1000 * total / files, sum(out$calls),
              sum(out$ms_per_file)))
  print(round(out, 1))
}

if (action == "delete") {
  # On the share a folder can stay for a moment after its files are gone.
  for (attempt in 1:10) {
    unlink(base, recursive = TRUE, force = TRUE)
    if (!dir.exists(base)) break
    Sys.sleep(3)
  }
  cat("test folder deleted:", !dir.exists(base), "\n")
}
