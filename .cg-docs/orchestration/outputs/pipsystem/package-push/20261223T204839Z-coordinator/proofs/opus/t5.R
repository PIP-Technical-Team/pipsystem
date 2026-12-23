source("ph.R")
bad <- 0
for (rep in 1:25) for (lock in c(TRUE, FALSE)) {
  a <- paste0("s", rep, lock); r <- new(a); s <- list(root=stamp:::.st_normalize_path(r), alias=a)
  if (rep %% 2) st_save(0, "f1.rds", alias=a, verbose=FALSE)
  st_state_set(disks_without_lock = if (!lock) as.character(fs::file_info(r)$device_id))
  st_batch_start(a)
  o <- parallel::mclapply(1:16, function(i) { v <- st_save(rnorm(5)+i, paste0("f",i,".rds"), alias=a, verbose=FALSE)$version_id
     portable_build(portable_request(s, paste0("r",i,".rds"))); if (i==5) tools::pskill(Sys.getpid(), 9)
     list(v=v, e=st_batch_take()) }, mc.cores=8, mc.preschedule=FALSE) |> suppressWarnings()
  ok <- Filter(is.list, o); n <- st_batch_finish(unlist(lapply(ok, `[[`, "e"), recursive=FALSE))
  st <- vapply(setdiff(1:16,5), function(i) st_execution_info(paste0("r",i,".rds"), alias=a)$state, "")
  cat_ <- st_catalog_query(a); exp <- vapply(ok, `[[`, "", "v")
  if (length(ok)!=15 || n!=30 || !all(st=="success") || !all(exp %in% .st_catalog_read(a)$versions$version_id)) {bad <- bad+1; print(list(a, length(ok), n, table(st), Filter(Negate(is.list), o)[1:2]))}
  if (rep %% 2 == 0 ) { x <- st_save(1, "r5.rds", alias=a, verbose=FALSE); if (is.null(x$version_id)) {bad <- bad+1; print("r5")} }
}
cat("bad rounds of 50:", bad, "\n")
