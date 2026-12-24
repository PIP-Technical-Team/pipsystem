# Random stores with corrupt rows in two files: what is kept, deleted, counted and pointed to (v6 rule).
source("/Users/acastanedaa/temp/pip-runs/version-order/review/setup.R"); set.seed(31)
bad <- 0L; n_all <- 0L; seen <- c(protected = 0L, auto = 0L, path = 0L, allbad = 0L)
real_prot <- .st_execution_protected
ls1 <- function(f) quiet(st_versions(f, "s"))$version_id
for (h in 1:300) {
  root <- fresh(); F <- c("x.rds", "y.rds"); ids <- lapply(F, function(f) vapply(seq_len(sample(5, 1)), function(i) sv(i, sample(28, 1), f), "")); names(ids) <- F
  ct <- .st_catalog_read("s"); N <- nrow(ct$versions)
  k <- if (h %% 10 == 0) seq_len(N) else if (h %% 10 == 1) seq_along(ids$x.rds) else which(runif(N) < .35)
  ct$versions$created_at[k] <- sample(c(NA, ""), length(k), TRUE); ct$versions$save_number[runif(N) < .3] <- NA_integer_
  if (h %% 7 == 0) ct$versions$save_number <- NULL
  .st_catalog_write(ct, "s"); corrupt <- ct$versions$version_id[k]
  if (h %% 10 %in% 0:1) seen["allbad"] <- seen["allbad"] + 1L
  before <- lapply(F, ls1); names(before) <- F; keep <- sample(0:3, 1); path <- if (runif(1) < .4) sample(F, 1)
  mode <- sample(c("n", "auto", "protected"), 1); ptr0 <- ct$artifacts$latest_version_id
  if (mode == "auto") { # the save itself prunes its own file
    path <- "x.rds"; st_opts(retain_versions = keep); new <- sv(99L, 1); st_opts(retain_versions = Inf); before$x.rds <- c(new, before$x.rds); ids$x.rds <- c(ids$x.rds, new); seen["auto"] <- seen["auto"] + 1L }
  scope <- if (is.null(path)) F else path; if (!is.null(path)) seen["path"] <- seen["path"] + 1L
  want <- lapply(F, function(f) if (f %in% scope) head(before[[f]], max(1, keep)) else before[[f]]); names(want) <- F
  drop <- setdiff(unlist(before), unlist(want))
  if (mode != "auto") {
    dry <- quiet(st_prune_versions(path, policy = keep, dry_run = TRUE, alias = "s"))$version_id
    if (mode == "protected") {
      pin <- sample(ct$versions$version_id, 1); assignInNamespace(".st_execution_protected", function(...) pin, ns = "stamp")
      if (pin %in% drop) { drop <- character(); want <- before; seen["protected"] <- seen["protected"] + 1L }
    } else pin <- NULL
    e <- tryCatch({ quiet(st_prune_versions(path, policy = keep, dry_run = FALSE, alias = "s")); "" }, error = conditionMessage)
    assignInNamespace(".st_execution_protected", real_prot, ns = "stamp")
  } else { e <- ""; dry <- drop }
  ct <- .st_catalog_read("s"); v <- ct$versions; a <- ct$artifacts
  exists <- function(f, id) dir.exists(as.character(.st_version_dir(f, id, "s")))
  ok <- c(listed = all(mapply(identical, lapply(F, ls1), unname(want))), rows = setequal(v$version_id, c(unlist(want), corrupt)),
    folders = all(unlist(lapply(F, function(f) mapply(function(i) exists(f, i) == (i %in% v$version_id), ids[[f]])))),
    dry = mode == "protected" || setequal(dry, drop), error = (nzchar(e) && grepl("protected", e)) || e == "",
    count = all(a$n_versions == vapply(a$artifact_id, function(i) sum(v$artifact_id == i), 1L)),
    dangling = all(a$latest_version_id %in% v$version_id),
    pointer = all(vapply(F, function(f) { p <- a$latest_version_id[basename(a$path) == f]; touched <- any(ids[[f]] %in% drop)
      if (touched || (mode == "auto" && f == "x.rds")) p == want[[f]][1] else p %in% ptr0 }, NA)))
  new <- sv(77L, 1, "y.rds"); num <- .st_catalog_read("s")$versions[artifact_id == a$artifact_id[basename(a$path) == "y.rds"]]$save_number; num <- num[!is.na(num)]
  ok <- c(ok, nextsave = quiet(st_latest("y.rds", "s")) == new, unique = !anyDuplicated(num))
  n_all <- n_all + 1L; if (!all(ok)) { bad <- bad + 1L; cat("BAD", h, mode, keep, path, names(ok)[!ok], e, "\n") }
  unlink(root, recursive = TRUE)
}
cat("stores", n_all, "wrong", bad, "\n"); print(seen)
