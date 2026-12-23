source("init.R")
st_init(paste0(root,"-2"),alias="other",verbose=FALSE)
aliases <- c(a,"other")
aliases <- aliases[order(vapply(aliases,function(x)as.character(.st_catalog_path(x)),""))]
for(x in aliases) st_save(1,"x.rds",alias=x, verbose=FALSE)
st_batch_start(aliases)
for(x in aliases) st_save(2,"x.rds",alias=x, verbose=FALSE)
fail <- function(){
  writer <- .st_catalog_write
  k <- 0
  testthat::local_mocked_bindings(.st_catalog_write=function(...){
    k <<- k+1L
    if(k==2L) stop("drive down")
    writer(...)
  },.package="stamp")
  attempt(st_batch_finish())
}
cat(fail(),"\n")
notes <- st_batch_take()
x <- aliases[1]
cat("taken",length(notes),"published",nrow(.st_catalog_read_disk(.st_catalog_path(x))$versions),"seen",nrow(st_versions("x.rds",alias=x)),"version 0",st_load("x.rds",alias=x,version=0,verbose=FALSE),"live",st_load("x.rds",alias=x,verbose=FALSE),"finish",st_batch_finish(),"version 0 after",st_load("x.rds",alias=x,version=0,verbose=FALSE),"\n")
