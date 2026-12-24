# A deletion fails half way: folder of save 2 keeps no artifact. Saves 1, 2 numbered, 3 by an older stamp, clock back.
source("/Users/acastanedaa/temp/pip-runs/version-order/review/setup.R")
root <- fresh(); ids <- setNames(c(sv(1L, 9), sv(2L, 5), sv(3L, 3)), 1:3)
ct <- .st_catalog_read("s")
if ("save_number" %in% names(ct$versions)) { ct$versions$save_number[3] <- NA_integer_; .st_catalog_write(ct, "s") }
show("before", ids)
real <- .st_delete_version_dir_safe
assignInNamespace(".st_delete_version_dir_safe", function(v) if (basename(v) == ids[2]) { file.remove(file.path(v, "artifact")); stop("EBUSY") } else real(v), ns = "stamp")
quiet(st_prune_versions(policy = 1, dry_run = FALSE, alias = "s")); show("after keep 1", ids)
r <- tryCatch(quiet(st_restore("x.rds", version = 0, alias = "s", verbose = FALSE)), error = function(e) paste("ERROR", conditionMessage(e)))
cat("restore latest gives:", r, "\n")
