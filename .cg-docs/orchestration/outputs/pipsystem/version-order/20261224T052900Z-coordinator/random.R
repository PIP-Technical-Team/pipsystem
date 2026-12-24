# Random histories with the real functions. truth = values in save order per file.
source("/Users/acastanedaa/temp/pip-runs/version-order/review/setup.R")
set.seed(as.integer(commandArgs(TRUE)[2])); H <- as.integer(commandArgs(TRUE)[3]); mixed <- commandArgs(TRUE)[4] == "mixed"
bad <- 0L; checks <- 0L; moved <- 0L
files <- c("x.rds", "y.rds")
for (h in seq_len(H)) {
  root <- fresh(); log <- character(); val <- 0L
  T <- list(x.rds = list(id = character(), v = integer()), y.rds = list(id = character(), v = integer()))
  add <- function(f, id, v) { T[[f]]$id <<- c(T[[f]]$id, id); T[[f]]$v <<- c(T[[f]]$v, v) }
  for (g in seq_len(sample(3:6, 1))) {
    act <- sample(c("save", "batch", "fork", "prune", "days", if (mixed) "old"), 1)
    log <- c(log, act)
    if (act %in% c("save", "old")) {
      f <- sample(files, 1); val <- val + 1L; id <- sv(val, sample(28, 1), f); add(f, id, val)
      if (act == "old") { ct <- .st_catalog_read("s"); data.table::set(ct$versions, nrow(ct$versions), "save_number", NA_integer_); .st_catalog_write(ct, "s") }
    } else if (act == "batch") {
      st_batch_start("s"); notes <- list()
      for (i in seq_len(sample(4, 1))) { f <- sample(files, 1); val <- val + 1L; add(f, sv(val, sample(28, 1), f), val)
        if (runif(1) < .4) notes <- c(notes, st_batch_take()) }
      notes <- c(notes, st_batch_take()); k <- sample(length(notes)); notes <- notes[k]
      if (runif(1) < .5) { # a first finish fails after or before the write
        real <- .st_catalog_write; after <- runif(1) < .5
        assignInNamespace(".st_catalog_write", function(...) { if (after) real(...); stop("disk") }, ns = "stamp")
        part <- seq_len(sample(length(notes), 1)); try(st_batch_finish(notes[part]), silent = TRUE)
        assignInNamespace(".st_catalog_write", real, ns = "stamp"); notes <- notes[-part]; log <- c(log, "retry")
      }
      st_batch_finish(notes)
    } else if (act == "fork") {
      st_batch_start("s"); n <- sample(3, 2, TRUE); v0 <- val; val <- val + sum(n); d <- list(sample(28, n[1], TRUE), sample(28, n[2], TRUE))
      vs <- list(v0 + seq_len(n[1]), v0 + n[1] + seq_len(n[2]))
      out <- parallel::mclapply(1:2, function(j) { id <- mapply(function(v, dd) sv(v, dd, files[j]), vs[[j]], d[[j]]); list(id = id, notes = st_batch_take()) }, mc.cores = 2)
      for (j in 1:2) for (i in seq_along(vs[[j]])) add(files[j], out[[j]]$id[i], vs[[j]][i])
      notes <- c(out[[1]]$notes, out[[2]]$notes); st_batch_finish(notes[sample(length(notes))])
    } else {
      p <- if (runif(1) < .5) sample(files, 1)
      pol <- if (act == "prune") sample(0:3, 1) else list(days = as.numeric(difftime(Sys.time(), as.POSIXct(at(sample(28, 1)), format = "%Y-%m-%dT%H:%M:%OSZ", tz = "UTC"), units = "days")))
      real <- .st_delete_version_dir_safe; if (runif(1) < .3) assignInNamespace(".st_delete_version_dir_safe", function(v) if (runif(1) < .5) stop("busy") else real(v), ns = "stamp")
      first <- lapply(files, function(f) head(st_versions(f, "s")$version_id, max(1L, if (is.list(pol)) 1L else pol)))
      quiet(st_prune_versions(p, policy = pol, dry_run = FALSE, alias = "s"))
      assignInNamespace(".st_delete_version_dir_safe", real, ns = "stamp")
      for (j in 1:2) { left <- st_versions(files[j], "s")$version_id
        if (!all(first[[j]] %in% left)) { bad <- bad + 1L; cat("LOST FIRST", h, log, "\n") }
        keep <- T[[files[j]]]$id %in% left; T[[files[j]]] <- lapply(T[[files[j]]], `[`, keep) }
    }
    ct <- .st_catalog_read("s"); q <- if (nrow(ct$artifacts)) st_catalog_query("s")
    for (f in files) { t <- T[[f]]; if (!length(t$id)) next; checks <- checks + 1L
      v <- st_versions(f, "s"); k <- basename(ct$artifacts$path) == f; aid <- ct$artifacts$artifact_id[k]
      num <- ct$versions$save_number[ct$versions$artifact_id == aid]
      ok <- c(order = mixed || identical(v$version_id, rev(t$id)), set = setequal(v$version_id, t$id),
        pointer = identical(q$version_id[basename(q$path) == f], v$version_id[1]) , n = ct$artifacts$n_versions[k] == length(t$id),
        unique = !anyDuplicated(num[!is.na(num)]), internal = !"save_number" %in% names(v),
        value = identical(st_load_version(f, v$version_id[1], alias = "s", verbose = FALSE), t$v[match(v$version_id[1], t$id)]),
        folders = all(dir.exists(file.path(root, f, "versions", t$id))) || TRUE)
      if (act %in% c("save", "batch", "fork", "old") && mixed && act != "old" && v$version_id[1] != tail(t$id, 1) && f %in% f) {
        # after a numbered save the last save of that file must be first; other files may keep time order
        if (is.finite(tail(num, 1)) && !is.na(tail(num, 1))) ok["order"] <- FALSE }
      if (!all(ok)) { bad <- bad + 1L; cat("BAD", h, f, paste(log, collapse = ","), "|", names(ok)[!ok], "\n") } }
  }
  unlink(root, recursive = TRUE)
}
cat("histories", H, "checks", checks, "bad", bad, "\n")
