source("common.R")
save_x <- function(i, alias="a") invisible(st_save(i,"x.rds",alias=alias,verbose=FALSE))
read_x <- function() st_load_version("x.rds",st_catalog_query("a")$version_id,alias="a",verbose=FALSE)
save_x(0)
st_batch_start(c("a","b"))
save_x(1); early <- st_batch_take(); save_x(2); save_x(3, "b")
mv <- fs::file_move
testthat::with_mocked_bindings({
  cat("first:",sub(": .*","",tryCatch(st_batch_finish(),error=conditionMessage)),"\n")
}, file_move=function(path,new_path,...){
   mv(path,new_path,...)
   if(new_path==.st_catalog_path("a")) stop("lost acknowledgement")
},.package="fs")
disk <- .st_catalog_read_disk(.st_catalog_path("a"))
cat("disk",st_load_version("x.rds",disk$artifacts$latest_version_id,alias="a",verbose=FALSE),"\n")
if(length(commandArgs(TRUE))) {
  wr <- .st_catalog_write
  testthat::with_mocked_bindings({
    cat("retry:",tryCatch(st_batch_finish(),error=conditionMessage),"\n")
  },.st_catalog_write=function(cat,path) {
     if(path==.st_catalog_path("b")) stop("b offline")
     wr(cat,path=path)
  },.package="stamp")
}
withdrawn <- st_batch_take()
cat("after take",read_x(),"\n")
invisible(st_save(read_x(),"copy.rds",alias="b",verbose=FALSE))
cat("finish",st_batch_finish(c(early,withdrawn[2])),"\n")
cat("live",st_load("x.rds",alias="a",verbose=FALSE),"query",read_x(),"copy",st_load("copy.rds",alias="b",verbose=FALSE),"versions",nrow(st_versions("x.rds","a")),"\n")
