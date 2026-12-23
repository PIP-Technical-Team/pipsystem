source("common.R")
invisible(st_save(0L,"seed.rds",alias="a",verbose=FALSE))
path <- as.character(.st_catalog_path("a"))
catalog <- .st_catalog_read_disk(path)
n <- 30000L
catalog$versions <- catalog$versions[rep(1L,n)]
catalog$versions$version_id <- paste0("old",seq_len(n))
catalog$artifacts <- catalog$artifacts[rep(1L,n)]
catalog$versions$artifact_id <- catalog$artifacts$artifact_id <- paste0("aid",seq_len(n))
catalog$artifacts$latest_version_id <- catalog$versions$version_id
catalog$artifacts$path <- paste0("item",seq_len(n))
.st_catalog_write(catalog,path=path)
st_batch_start("a")
invisible(st_save(1L,"x.rds",alias="a",verbose=FALSE))
note <- st_batch_take()[[1L]]
notes <- lapply(seq_len(3000L), function(i) {
  v <- note
  v$save <- i
  v$artifact_id <- v$version$artifact_id <- paste0("aid",i)
  v$version$version_id <- paste0("v",i)
  v$path <- paste0("item",i)
  v
})
point <- .st_batch_point
testthat::with_mocked_bindings({
  elapsed <- system.time(nr <- st_batch_finish(rev(notes)))
},.st_batch_point=function(catalog,path,notes) {
  tm <- system.time(result <- point(catalog,path,notes))
  cat("point",tm[3],"s\n")
  result
},.package="stamp")
d <- .st_catalog_read_disk(path)
cat("total",elapsed[3],"s added",nr,"on disk",nrow(d$versions),"correct pointers",sum(d$artifacts$latest_version_id == c(paste0("v",1:3000),paste0("old",3001:30000))),"\n")
