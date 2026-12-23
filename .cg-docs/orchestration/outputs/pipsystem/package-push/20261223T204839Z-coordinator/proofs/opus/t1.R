source("pre.R")
# 1 default alias switched between saves
ra <- new("a"); rb <- new("b")
st_batch_start(c("a","b"))
st_switch("a"); s1 <- st_save(1, "f.rds", verbose=FALSE)
st_switch("b"); s2 <- st_save(2, "g.rds", verbose=FALSE)
cat("recorded:", st_batch_finish(), "\n")
cat("a catalog:", basename(st_catalog_query("a")$path), " | latest f in a:", st_latest("f.rds", alias="a"), "(saved", s1$version_id, ")\n")
print(.st_catalog_read("b")$artifacts[, .(path, n_versions)])
# same calls without a batch
ra <- new("a2"); rb <- new("b2")
st_switch("a2"); s1 <- st_save(1, "f.rds", verbose=FALSE); st_switch("b2"); st_save(2, "g.rds", verbose=FALSE)
cat("no batch: latest f in a2:", st_latest("f.rds", alias="a2"), "\n")
# only a in batch, switch before finish
new("c"); new("d"); st_switch("c"); st_batch_start("default"); st_save(1,"f.rds",verbose=FALSE); st_switch("d")
print(tryCatch(st_batch_finish(), error=function(e) cat(conditionMessage(e), "\n")))
