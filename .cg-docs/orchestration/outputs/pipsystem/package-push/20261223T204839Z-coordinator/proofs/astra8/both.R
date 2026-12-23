source("common.R")
st_init(file.path(root,"a"),alias="aa",verbose=FALSE)
s <- function(i,a="a",format="rds") invisible(st_save(i,"x",format=format,alias=a,verbose=FALSE))
disk <- function(a) .st_catalog_read_disk(.st_catalog_path(a))
q <- function(a) {
   id <- st_catalog_query(a)$version_id
   if (!length(id)) return(NA)
   st_load_version("x",id,alias=a,verbose=FALSE)
}
if ("seed" %in% commandArgs(TRUE)) s(0)
s(0,"b")
original <- disk("b")
original$store_id <- "b"
.st_catalog_write(original,alias="b")
st_batch_start(c("a","aa","b"))
worker <- function(i) {
  s(1)
  early <- st_batch_take()
  s(2,"aa","qs2")
  list(early=early,new=st_batch_take())
}
notes <- parallel::mccollect(parallel::mcparallel(worker(1)))[[1L]]
s(3,"b")
move <- fs::file_move
testthat::with_mocked_bindings({
  print(tryCatch(st_batch_finish(c(notes$new,st_batch_take())),error=conditionMessage))
},file_move=function(...) {move(...);stop("lost reply")},.package="fs")
cat("A disk latest",st_load_version("x",disk("a")$artifacts$latest_version_id,alias="a",verbose=FALSE),"B disk latest",st_load_version("x",disk("b")$artifacts$latest_version_id,alias="b",verbose=FALSE),"\n")
read <- .st_catalog_read_disk
if ("changed" %in% commandArgs(TRUE)) {
  other <- original
  other$store_id <- "elsewhere"
  .st_catalog_write(other,alias="b")
}
testthat::with_mocked_bindings({
   out <- st_batch_take()
   cat("taken",length(out),"A query",q("a"),"B query",q("b"),"save refused",tryCatch({s(4,"b");FALSE},error=function(e) TRUE),"\n")
},.st_catalog_read_disk=function(p,...) {
   if (p==.st_catalog_path("b") && !"changed" %in% commandArgs(TRUE)) stop("offline")
   read(p,...)
},.package="stamp")
.st_catalog_write(original,alias="b")
cat("taken again",length(st_batch_take()),"A",q("a"),"B",q("b"),"\n")
cat("finish",st_batch_finish(c(notes$early,out,out)),"A",q("a"),"format",disk("a")$artifacts$format,"B",q("b"),"\n")
