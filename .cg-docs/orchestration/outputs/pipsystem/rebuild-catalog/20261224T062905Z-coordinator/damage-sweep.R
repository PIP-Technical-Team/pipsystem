# Damage every file and folder of a made-up store, one at a time, and rebuild its catalog.
# Four damages: delete, halve, empty, flip one bit; and, in JSON files, change one field name.
# Each rebuild must be the same as before the damage, or report something, or stop. Prints the others.
# Usage: Rscript damage-sweep.R <part> <parts>   (from pipsystem)
arguments <- as.integer(commandArgs(TRUE))
source("tools/release-run/main-library.R"); use_main_library()
pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp", quiet = TRUE)
suppressMessages(library(data.table))
make <- function(mode) {
  root <- as.character(fs::path_real(fs::dir_create(tempfile("sweep-"))))
  st_init(root, alias = mode, state_dir = "meta", verbose = FALSE)
  st_opts(meta_format = mode, versioning = "content", retain_versions = Inf, store_file_hash = TRUE)
  save <- function(x, file, ...) st_save(x, file, alias = mode, verbose = FALSE, ...)
  a <- save(1L, "a.rds"); a2 <- save(2L, "a.rds"); b <- save("b", "sub/b.rds")
  parents <- list(a2[c("path", "version_id")], b[c("path", "version_id")])
  calculation <- list(hash = "0123456789abcdef", algorithm = "siphash13", schema = "v1")
  request <- list(schema = 1L, path = file.path(root, "out.rds"), root = FALSE, parents = parents,
    required_components = "calculation", components = list(calculation = calculation),
    semantic_schema = NULL, semantic = list(), format = "rds")
  save(3L, "out.rds", request = request, parents = parents)
  save(4L, "child.rds", parents = parents)
  # modifyList() would keep the parents: an empty list changes nothing.
  failed <- request
  failed$path <- file.path(root, "fail.rds"); failed$root <- TRUE; failed$parents <- list()
  st_record_outcome("fail.rds", "failed", failed, alias = mode, failure = list(class = "deterministic", message = "x"))
  save(5L, "meta/inner.rds")
  root
}
facts <- function(r) list(v = r$catalog$versions[order(artifact_id, version_id), !"save_number"],
  p = r$catalog$parents_index[order(child_artifact_id, child_version_id, parent_artifact_id)],
  a = r$catalog$artifacts[order(artifact_id)], s = r$catalog$store_id)
reports <- function(r) lapply(r[c("left_out", "uncertain", "parents_differ", "notes_differ")], function(x) x[])
field <- '"[A-Za-z_]+" *:'
total <- c(same = 0L, reported = 0L, stopped = 0L, SILENT = 0L)
for (mode in c("json", "qs2", "both")) {
  root <- make(mode)
  before <- .st_catalog_from_folders(mode)
  paths <- as.character(fs::dir_ls(root, all = TRUE, recurse = TRUE))
  jobs <- CJ(path = paths, how = c("delete", "half", "empty", "byte"), sorted = FALSE)
  jobs <- jobs[how == "delete" | !dir.exists(path)]
  # Also the name of every field of every JSON file: "key 1" is the first one.
  keys <- rbindlist(lapply(grep("[.]json$", paths, value = TRUE), function(path) {
    if (dir.exists(path)) return(NULL)
    n <- lengths(regmatches(x <- paste(readLines(path, warn = FALSE), collapse = "\n"), gregexpr(field, x)))
    if (n) data.table(path = path, how = paste("key", seq_len(n)))
  }))
  jobs <- rbind(jobs, keys)
  jobs <- jobs[seq_len(.N) %% arguments[2L] == arguments[1L] - 1L]
  copy <- paste0(root, "-copy"); fs::dir_copy(root, copy)
  for (i in seq_len(nrow(jobs))) {
    path <- jobs$path[i]; how <- jobs$how[i]
    if (how == "delete") {
      if (dir.exists(path)) fs::dir_delete(path) else fs::file_delete(path)
    } else if (startsWith(how, "key")) {
      text <- paste(readLines(path, warn = FALSE), collapse = "\n")
      at <- gregexpr(field, text)[[1L]][as.integer(sub("key ", "", how))]
      name <- sub('".*', "", substring(text, at + 1L))
      substr(text, at + 1L, at + 1L) <- "~"; how <- paste("key", name)
      writeLines(text, path)
    } else {
      bytes <- readBin(path, "raw", file.size(path)); n <- length(bytes)
      if (!n) next
      if (how == "byte") bytes[ceiling(n / 2)] <- xor(bytes[ceiling(n / 2)], as.raw(1L))
      writeBin(switch(how, half = bytes[seq_len(n %/% 2L)], empty = raw(), byte = bytes), path)
    }
    r <- tryCatch(.st_catalog_from_folders(mode), error = function(e) NULL)
    kind <- if (is.null(r)) "stopped" else if (!isTRUE(all.equal(reports(r), reports(before)))) "reported" else
      if (isTRUE(all.equal(facts(r), facts(before)))) "same" else "SILENT"
    total[kind] <- total[kind] + 1L
    if (kind == "SILENT") cat("SILENT", mode, how, sub(root, "", path, fixed = TRUE), "|",
      toString(names(which(!mapply(function(x, y) isTRUE(all.equal(x, y)), facts(r), facts(before))))), "\n")
    fs::dir_delete(root); fs::dir_copy(copy, root)
  }
}
cat("TOTAL", paste(names(total), total), "\n")
