source("common.R")
st_batch_start("a")
invisible(st_save(1,"x.rds",alias="a",verbose=FALSE))
note <- st_batch_take()[[1]]
for (n in c(1000L,3000L,6000L)) {
  notes <- lapply(seq_len(n),function(i) {
    v <- note
    v$save <- i
    v$artifact_id <- v$version$artifact_id <- paste0("x",n,"-",i)
    v$version$version_id <- paste0("v",n,"-",i)
    v$path <- paste0("p",n,"-",i)
    v
  })
  if (n>1000L) st_batch_start("b")
  if (n>1000L) notes <- lapply(notes,function(v){v$catalog_path<-as.character(.st_catalog_path("b"));v$alias<-"b";v})
  cat(n, "sort",system.time(.st_batch_sort(rev(notes)))[3], "finish", system.time(num <- st_batch_finish(rev(notes)))[3],"inserted",num,"\n")
}
