source("init.R")
cat("unknown",attempt(st_batch_start("no_such_store")),"\n")
st_batch_start(a)
save1(1)
n <- st_batch_take()
cat("nested",attempt(st_batch_finish(list(n))),"\n")
cat("next save",length(save1(2,"y.rds")$version_id),"finish",st_batch_finish(n),"\n")
st_batch_start(a)
save1(3)
fail <- function(){
  testthat::local_mocked_bindings(.st_catalog_write=function(...)stop("offline"),.package="stamp")
  attempt(st_batch_finish())
}
cat("fail",fail(),"next",attempt(save1(4)),"retry",st_batch_finish(),"versions",vers(),"\n")
st_batch_start(a)
mv <- fs::file_move
fail_move <- function(){
  testthat::local_mocked_bindings(file_move=function(path,new_path,...){
    if (endsWith(new_path,"/artifact")) stop("rename refused")
    mv(path,new_path,...)
  },.package="fs")
  save1(5)
}
cat("rename",fail_move()$error,"notes",length(st_batch_take()),"retry",length(save1(5)$version_id),"finish",st_batch_finish(),"value",load1(),"\n")
