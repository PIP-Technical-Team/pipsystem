source("pre.R"); options(warn=-1)
r <- new("w"); set.seed(as.integer(commandArgs(TRUE)[1]))
N <- 40; truth <- list()
for (i in 1:N) st_save(i, sprintf("k%d.qs2",i), alias="w", verbose=FALSE)
for (round in 1:4) {
  st_batch_start("w")
  out <- parallel::mclapply(1:N, function(i) {
    v <- list(); for (j in 1:3) { x <- round*1000+i*10+j; s <- st_save(x, sprintf("k%d.qs2",i), alias="w", verbose=FALSE)
      v[[j]] <- list(f=sprintf("k%d.qs2",i), x=x, v=s$version_id)
      if (runif(1)<.08) tools::pskill(Sys.getpid(), 9) }
    list(v=v, e=st_batch_take()) }, mc.cores=8, mc.preschedule=FALSE)
  ok <- Filter(is.list, out); n <- st_batch_finish(unlist(lapply(ok, `[[`, "e"), recursive=FALSE))
  truth <- c(truth, unlist(lapply(ok, `[[`, "v"), recursive=FALSE))
  cat("round", round, "ended", length(ok), "recorded", n, "expected", 3*length(ok), "\n")
}
cat0 <- .st_catalog_read_disk(.st_catalog_path("w"))
bad <- sum(!vapply(truth, function(s) s$v %in% cat0$versions$version_id && identical(st_load_version(s$f,s$v,alias="w",verbose=FALSE), s$x), NA))
cn <- cat0$versions[, .N, by=artifact_id][cat0$artifacts, on="artifact_id"]
cat("lost or wrong", bad, "of", length(truth), "| counts ok", identical(cn$N, cn$n_versions), "| artifacts", nrow(cat0$artifacts), "\n")
