# x: numbered, clock back. y: later row by an older stamp. Prune the whole store, keep 1. x must stay at 2.
source("/Users/acastanedaa/temp/pip-runs/version-order/review/setup.R")
invisible(fresh()); ids <- setNames(c(sv(1L, 9), sv(2L, 5)), 1:2); y <- c(sv(1L, 1, "y.rds"), sv(2L, 2, "y.rds"))
ct <- .st_catalog_read("s"); ct$versions$save_number[4] <- NA_integer_; .st_catalog_write(ct, "s")
v <- function() names(ids)[match(st_versions("x.rds", "s")$version_id, ids)]
cat("before:", v()); quiet(st_prune_versions(policy = 1, dry_run = FALSE, alias = "s")); cat("  after:", v(), "\n")
