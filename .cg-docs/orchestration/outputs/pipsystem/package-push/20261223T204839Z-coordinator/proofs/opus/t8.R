source("pre.R")
# rebased default alias, as documented for st_init
r1 <- tempfile("d1-","/private/tmp/stamp-opus"); r2 <- tempfile("d2-","/private/tmp/stamp-opus")
st_init(r1, verbose=FALSE); st_init(r2, alias="two", verbose=FALSE); st_batch_start(c("default","two"))
v <- st_save(1,"f.rds",verbose=FALSE); st_init(r2, verbose=FALSE); print(st_batch_finish()); st_init(r1, verbose=FALSE); print(st_latest("f.rds")); print(st_should_save("f.rds", x=1)$save)
print(st_save(1,"f.rds",verbose=FALSE)$version_id == v$version_id)
# lost-id follow up: record again after ID loss
