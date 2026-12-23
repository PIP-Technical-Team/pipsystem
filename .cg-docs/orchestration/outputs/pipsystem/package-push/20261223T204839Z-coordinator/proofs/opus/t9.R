source("pre.R")
# prune inside a batch, plus the history of an older file
r <- new("q"); st_batch_start("q"); a <- st_save(10, "g.rds", alias="q", verbose=FALSE); b <- st_save(11, "g.rds", alias="q", verbose=FALSE)
suppressMessages(st_prune_versions(policy=1, dry_run=FALSE, alias="q")); cat("newly recorded:", st_batch_finish(), "\n")
v <- .st_catalog_read("q")$versions$version_id
print(data.table::data.table(v, folder=dir.exists(file.path(r,"g.rds","versions",v)))); print(st_latest("g.rds","q")==b$version_id)
cat(tryCatch(st_load("g.rds", version=a$version_id, alias="q", verbose=FALSE), error=conditionMessage), "\n")
