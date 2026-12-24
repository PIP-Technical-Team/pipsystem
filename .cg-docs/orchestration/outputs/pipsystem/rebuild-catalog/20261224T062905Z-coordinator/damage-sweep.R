# Damage every file and folder of a made-up store, one at a time, and rebuild its catalog.
# Four damages: delete, halve, empty, flip one bit; and, in JSON files, change one field name.
# Each rebuild must be the same as before the damage, or report something, or stop. Prints the others.
# Usage: Rscript damage-sweep.R <part> <parts>   (from pipsystem)
arguments <- as.integer(commandArgs(TRUE))
source("tools/release-run/main-library.R"); use_main_library()
pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp", quiet = TRUE)
suppressMessages(library(data.table))
make <- function(mode) {
  root <- as.character(fs::path_real(fs::dir_create(file.path(tempdir(), paste0("sweep-", mode)))))
  st_init(root, alias = mode, state_dir = "meta", verbose = FALSE)
  st_opts(meta_format = if (mode == "moved") "json" else mode, versioning = "content", retain_versions = Inf, store_file_hash = TRUE)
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
  if (mode == "moved") {
    # A child of a version that was pruned: only the address in its note places that parent.
    gone <- save(6L, "p.rds"); save(7L, "q.rds", parents = list(gone[c("path", "version_id")])); save(8L, "p.rds")
    suppressMessages(st_prune_versions("p.rds", 1L, dry_run = FALSE, alias = mode))
  }
  root
}
# A store that moved after two of its children were saved. Only the notes of each child record the old address, the
# version of each parent was pruned, and the addresses are typed as a user may (`//`, and a short name).
make_lonely <- function() {
  root <- as.character(fs::path_real(fs::dir_create(file.path(tempdir(), "sweep-lonely"))))
  st_init(root, alias = "lonely", state_dir = "meta", verbose = FALSE)
  st_opts(meta_format = "json", versioning = "content", retain_versions = Inf, store_file_hash = TRUE)
  save <- function(x, file, ...) st_save(x, file, alias = "lonely", verbose = FALSE, ...)[c("path", "version_id")]
  p <- save(1L, "p.rds"); s <- save(2L, "sub/s.rds"); save(3L, "p.rds"); save(4L, "sub/s.rds")
  for (file in c("p.rds", "sub/s.rds")) suppressMessages(st_prune_versions(file, 1L, dry_run = FALSE, alias = "lonely"))
  p$path <- sub("/p.rds", "//p.rds", p$path); s$path <- "sub/s.rds"
  withr::with_dir(root, { save(5L, "q.rds", parents = list(p)); save(6L, "r.rds", parents = list(s)) })
  # The files that stay record the old address too: take them away and save them again after the move.
  fs::dir_delete(file.path(root, c("p.rds", "sub")))
  root
}
facts <- function(r) list(v = r$catalog$versions[order(artifact_id, version_id), !"save_number"],
  p = r$catalog$parents_index[order(child_artifact_id, child_version_id, parent_artifact_id)],
  a = r$catalog$artifacts[order(artifact_id)], s = r$catalog$store_id)
reports <- function(r) lapply(r[c("left_out", "uncertain", "parents_differ", "notes_differ")], function(x) x[])
field <- '"[A-Za-z_]+" *:'
total <- c(same = 0L, reported = 0L, stopped = 0L, SILENT = 0L)
for (mode in c("json", "qs2", "both", "moved", "lonely")) {
  root <- if (mode == "lonely") make_lonely() else make(mode)
  if (mode %in% c("moved", "lonely")) {
    lonely <- mode == "lonely"
    # The same store at another address: the notes still record the old one.
    there <- paste0(root, "-there"); fs::file_move(root, there); root <- there
    mode <- if (lonely) "alone" else "there"
    st_init(root, alias = mode, state_dir = "meta", verbose = FALSE)
    if (lonely) for (file in c("p.rds", "sub/s.rds")) st_save(7L, file, alias = mode, verbose = FALSE)
  }
  before <- .st_catalog_from_folders(mode)
  if (arguments[1L] == 1L) {
    real <- .st_catalog_read(mode)$parents_index
    cat("LINKS", mode, nrow(real), "as in the undamaged list:", setequal(do.call(paste, real), do.call(paste, before$catalog$parents_index)),
      "named:", toString(before$parents_differ$file), "\n")
  }
  paths <- as.character(fs::dir_ls(root, all = TRUE, recurse = TRUE))
  # Every part makes its own store, with other version IDs. Name each version by its place in time,
  # so that all parts see the same list of damages and share it without gaps.
  ids <- before$catalog$versions[order(created_at), version_id]
  ids <- c(ids, setdiff(basename(paths[grepl("/versions/[^/]+$", paths)]), ids))
  label <- function(path) {
    for (i in seq_along(ids)) path <- sub(ids[i], paste0("v", i), path, fixed = TRUE)
    sub("[0-9a-f]{16}", "<id>", sub(root, "", path, fixed = TRUE))
  }
  paths <- paths[order(label(paths), method = "radix")]
  jobs <- CJ(path = paths, how = c("delete", "half", "empty", "byte"), sorted = FALSE)
  jobs <- jobs[how == "delete" | !dir.exists(path)]
  # Also the name of every field of every JSON file: "key 1" is the first one.
  keys <- rbindlist(lapply(grep("[.]json$", paths, value = TRUE), function(path) {
    if (dir.exists(path)) return(NULL)
    n <- lengths(regmatches(x <- paste(readLines(path, warn = FALSE), collapse = "\n"), gregexpr(field, x)))
    if (n) data.table(path = path, how = paste("key", seq_len(n)))
  }))
  jobs <- rbind(jobs, keys)
  # And one bit at every place of the JSON note of an old version, and of the note and parent list of a child.
  if (mode %in% c("json", "there", "alone")) {
    old <- paths[grepl("/a.rds/versions/v1/sidecar.json", label(paths), fixed = TRUE)]
    list <- paths[grepl("/child.rds/versions/.*parents.json$", paths)][1L]
    child <- paths[grepl("/child.rds/versions/.*sidecar.json$", paths)][1L]
    if (mode == "alone") {
      old <- NULL; list <- NULL
      child <- paths[grepl("/[qr].rds/versions/.*(sidecar|parents).json$", paths)]
    }
    if (mode == "there") child <- c(child, paths[grepl("/q.rds/versions/.*sidecar.json$", paths)][1L])
    jobs <- rbind(jobs, rbindlist(lapply(c(old, list, child), function(path)
      data.table(path = path, how = paste("bit", seq_len(file.size(path)))))))
  }
  # In a moved store: a note that names the present address of the store instead of the old one.
  if (mode %in% c("there", "alone")) {
    notes <- grep("(sidecar|stmeta)[.]json$", paths, value = TRUE)
    jobs <- rbind(jobs, data.table(path = notes, how = "swap"))
  }
  if (arguments[1L] == 1L) cat("JOBS", mode, nrow(jobs), "\n")
  jobs <- jobs[seq_len(.N) %% arguments[2L] == arguments[1L] - 1L]
  copy <- paste0(root, "-copy"); fs::dir_copy(root, copy)
  for (i in seq_len(nrow(jobs))) {
    path <- jobs$path[i]; how <- jobs$how[i]
    if (how == "delete") {
      if (dir.exists(path)) fs::dir_delete(path) else fs::file_delete(path)
    } else if (how == "swap") {
      text <- readLines(path); at <- grep('^  "path"', text)[1L]
      if (is.na(at)) next
      text[at] <- sub(sub("-there$", "", root), root, text[at], fixed = TRUE)
      writeLines(text, path)
    } else if (startsWith(how, "key")) {
      text <- paste(readLines(path, warn = FALSE), collapse = "\n")
      at <- gregexpr(field, text)[[1L]][as.integer(sub("key ", "", how))]
      name <- sub('".*', "", substring(text, at + 1L))
      substr(text, at + 1L, at + 1L) <- "~"; how <- paste("key", name)
      writeLines(text, path)
    } else {
      bytes <- readBin(path, "raw", file.size(path)); n <- length(bytes)
      if (!n) next
      if (startsWith(how, "bit")) {
        at <- as.integer(sub("bit ", "", how))
        bytes[at] <- xor(bytes[at], as.raw(2^(at %% 7L)))
        from <- max(1L, at - 45L); shown <- bytes[from:min(n, at + 5L)]
        shown[shown < 32L | shown > 126L] <- charToRaw("?"); shown <- rawToChar(shown)
        how <- paste0("bit <", gsub("\n", " ", shown), ">")
        writeBin(bytes, path)
      } else {
      if (how == "byte") bytes[ceiling(n / 2)] <- xor(bytes[ceiling(n / 2)], as.raw(1L))
      writeBin(switch(how, half = bytes[seq_len(n %/% 2L)], empty = raw(), byte = bytes), path)
      }
    }
    r <- tryCatch(.st_catalog_from_folders(mode), error = function(e) NULL)
    kind <- if (is.null(r)) "stopped" else if (!isTRUE(all.equal(reports(r), reports(before)))) "reported" else
      if (isTRUE(all.equal(facts(r), facts(before)))) "same" else "SILENT"
    if (kind == "SILENT") {
      # A version that was already named before the damage gives the same report: its links may differ.
      now <- facts(r); was <- facts(before)
      links <- function(x) do.call(paste, x$p[, .(child_version_id, parent_artifact_id, parent_version_id)])
      changed <- sub(" .*", "", c(setdiff(links(now), links(was)), setdiff(links(was), links(now))))
      now$p <- was$p <- NULL
      if (length(changed) && all(changed %in% r$parents_differ$version_id) && isTRUE(all.equal(now, was))) kind <- "reported"
    }
    total[kind] <- total[kind] + 1L
    if (kind == "SILENT") cat("SILENT", mode, how, label(path), "|",
      toString(names(which(!mapply(function(x, y) isTRUE(all.equal(x, y)), facts(r), facts(before))))), "\n")
    # The rebuild only reads, so put back the damaged path alone.
    good <- sub(root, copy, path, fixed = TRUE)
    if (dir.exists(good)) fs::dir_copy(good, path) else fs::file_copy(good, path, overwrite = TRUE)
  }
}
stopifnot(isTRUE(all.equal(facts(.st_catalog_from_folders(mode)), facts(before))))
cat("TOTAL", paste(names(total), total), "\n")
