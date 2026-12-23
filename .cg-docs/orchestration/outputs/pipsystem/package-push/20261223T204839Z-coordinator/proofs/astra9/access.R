source("common.R")
st_init(file.path(root,"a"),verbose=FALSE)
f <- "x.rds"
before <- st_save(data.frame(id=1L),f,verbose=FALSE)
plan <- st_plan_rebuild(before$path, include_targets=TRUE)
st_batch_start("a")
worker <- parallel::mcparallel({
  st_save(data.frame(id=2L),f,alias="a",verbose=FALSE)
  st_batch_take()
})
notes <- parallel::mccollect(worker)[[1L]]
testthat::with_mocked_bindings({
  cat(tryCatch(st_batch_finish(notes),error=conditionMessage),"\n")
},.st_catalog_write=function(...)stop("offline"),.package="stamp")
err <- function(x) tryCatch(force(x),error=function(e) substr(conditionMessage(e),1,34))
probe <- function() {
  list(live=err(st_load(f,verbose=FALSE)$id), direct=err(st_load_version(f,before$version_id,verbose=FALSE)$id),
       version=err(st_load(f,version=0,verbose=FALSE)$id),
       explicit=err(st_load(f,version=before$version_id,verbose=FALSE)$id),
       save=err(st_save(3L,f,alias="a",verbose=FALSE)$version_id),
       aliasSave=err(st_save(3L,f,verbose=FALSE)$version_id),
       old=err(st_latest(f)), lineage=err(nrow(st_lineage(f))),children=err(nrow(st_children(f))),
       restore=err(st_restore(f,0)), prune=err(nrow(st_prune_versions(f,1,dry_run=TRUE))),
       rebuild=err(nrow(st_rebuild(plan,dry_run=TRUE))), changed=err(st_changed(f,x=data.frame(id=2L))$changed),
       should=err(st_should_save(f,x=data.frame(id=2L))$save), pk=st_inspect_pk(f))
}
now <- probe()
print(now)
cat("same in fork",identical(now,parallel::mccollect(parallel::mcparallel(probe()))[[1L]]),"\n")
cat("wrote",st_add_pk(f, "id"),"read",st_inspect_pk(f),"\n")
cat("retry",st_batch_finish(),"live pk",st_inspect_pk(f),"saved pk",length(st_read_sidecar(f,version_id=st_latest(f))$pk$keys),"\n")
