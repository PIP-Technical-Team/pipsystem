st_init(tempfile(), verbose = FALSE)
p <- st_save(1, "p.rds", verbose = FALSE)
k <- st_save(10, "k.rds", parents = list(list(path = p$path,
  version_id = p$version_id)), verbose = FALSE)
st_batch_start("default")
p2 <- st_save(2, "p.rds", verbose = FALSE)
write <- .st_catalog_write
testthat::with_mocked_bindings({
  cat(tryCatch(st_batch_finish(), error = conditionMessage), "\n")
}, .st_catalog_write = function(cat, path) {
  write(cat, path = path)
  stop("lost reply")
}, .package = "stamp")
plan <- st_plan_rebuild(p$path)
cat("planned", nrow(plan), "rebuilt", tryCatch(nrow(st_rebuild(plan)), error = conditionMessage), "\n")
cat("retry added", st_batch_finish(), "needed", nrow(st_plan_rebuild(p$path)),
    "stale", st_is_stale(k$path), "child", st_load("k.rds", verbose = FALSE), "\n")
