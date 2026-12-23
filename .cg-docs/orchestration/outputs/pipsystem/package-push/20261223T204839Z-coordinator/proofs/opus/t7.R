source("pre.R")
go <- function(batch) { r <- tempfile("n-", "/private/tmp/stamp-opus"); k <- basename(r); o <- paste0(k,"o"); i <- paste0(k,"i")
  st_init(r, alias=o, verbose=FALSE); st_init(file.path(r,"inner"), alias=i, verbose=FALSE)
  if (batch) st_batch_start(o)
  v <- parallel::mclapply(1:40, function(j) st_save(j, paste0("f",j,".rds"), alias=i, verbose=FALSE)$version_id, mc.cores=8, mc.preschedule=FALSE)
  if (batch) st_batch_finish()
  c(saves_with_version_id=sum(lengths(v)), versions_in_catalog=nrow(.st_catalog_read(i)$versions)) }
cat("outer batch open:\n"); print(go(TRUE)); cat("no batch:\n"); print(go(FALSE))
