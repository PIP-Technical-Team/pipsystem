source("pre.R")
# pipdata-like: stop of the main session during a group, then a rerun of the same and of changed surveys
r <- new("p"); for (i in 1:12) st_save(i, sprintf("k%d.qs2",i), alias="p", verbose=FALSE)
grp <- function(vals, die=FALSE) { st_batch_start("p"); e <- list(); on.exit(st_batch_finish(e), add=TRUE)
  o <- parallel::mclapply(1:12, function(i) { s <- st_save(vals[i], sprintf("k%d.qs2",i), alias="p", verbose=FALSE); list(s=s, e=st_batch_take()) }, mc.cores=4, mc.preschedule=FALSE)
  if (die) rlang::interrupt(); e <- unlist(lapply(o, `[[`, "e"), recursive=FALSE); o }
tryCatch(grp(101:112, TRUE), interrupt=function(c) cat("stopped\n"))
cat("latest known", nrow(.st_catalog_read_disk(.st_catalog_path("p"))$versions), "live k1", st_load("k1.qs2", alias="p", verbose=FALSE), "\n")
o <- grp(c(101:106, 7:12))   # half same as the lost ones, half back to the first values
ok <- vapply(1:12, function(i) { f <- sprintf("k%d.qs2",i); x <- c(101:106,7:12)[i]; identical(st_load(f,alias="p",verbose=FALSE), x) && identical(st_load(f,version=0,alias="p",verbose=FALSE), x) && nrow(st_versions(f,alias="p"))==2L }, NA)
cat("rerun ok", sum(ok), "of 12; status:", sapply(o, function(z) isTRUE(z$s$skipped)), "\n")
