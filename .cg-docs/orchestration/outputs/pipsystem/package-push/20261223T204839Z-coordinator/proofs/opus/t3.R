source("ph.R")
s <- {r <- new("m"); list(root=stamp:::.st_normalize_path(r), alias="m")}
st_batch_start("m")
reads <- 0L
orig <- .st_catalog_read_disk
ns <- asNamespace("stamp"); unlockBinding(".st_catalog_read_disk", ns)
assign(".st_catalog_read_disk", function(p) { reads <<- reads + 1L; orig(p) }, ns)
for (i in 1:20) portable_failure(s, portable_request(s, paste0("r",i,".rds")))
cat("20 records in one batch: disk reads of the catalog =", reads, "\n")
