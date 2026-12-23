source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
suppressMessages(pkgload::load_all("/Users/acastanedaa/temp/stamp-review/astra9"))
st_opts_reset()
root <- tempfile()
for(a in c("a","b")) st_init(file.path(root,a),alias=a,verbose=FALSE)
st_init(file.path(root,"c"),alias="c",verbose=FALSE)
save_x <- function(x,a) invisible(st_save(x,"x.rds",alias=a,verbose=FALSE))
latest <- function(a) st_load("x.rds",alias=a,version=0,verbose=FALSE)
save_x(0,"a")
st_batch_start(c("a","b"))
job <- parallel::mcparallel({save_x(2,"a"); st_batch_take()})
notes <- parallel::mccollect(job)[[1]]
save_x(3,"b")
write <- .st_catalog_write
testthat::with_mocked_bindings({
  cat("finish",tryCatch(st_batch_finish(notes),error=conditionMessage),"\n")
}, .st_catalog_write=function(cat,path) {
  if(path==.st_catalog_path("b")) stop("B offline")
  write(cat,path=path)
},.package="stamp")
read <- .st_catalog_read_disk
testthat::with_mocked_bindings({
  withdrawn <- st_batch_take()
},.st_catalog_read_disk=function(p,...) {
  if(p==.st_catalog_path("b")) stop("B offline")
  read(p,...)
},.package="stamp")
id <- read(.st_catalog_path("a"))$artifacts$latest_version_id
cat("A recorded worker version",id==notes[[1]]$version$version_id,"\n")
save_x(latest("a"),"c")
cat("A read",latest("a"),"C saved",latest("c"),"\n")
cat("second withdrawal",length(st_batch_take()),"A read",latest("a"),"C saved",latest("c"),"\n")
cat("notes added",st_batch_finish(withdrawn),"A read",latest("a"),"C saved",latest("c"),"\n")
