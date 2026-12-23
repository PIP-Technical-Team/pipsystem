source("init.R")
b="review2"
st_init(file.path(getwd(),basename(tempfile("zzz"))),alias=b,verbose=FALSE)
local({
 clock="2026-12-23T00:00:02.000000Z"
 testthat::local_mocked_bindings(.st_now_utc=function() clock,.package="stamp")
 st_batch_start(c(a,b))
 save1(1)
 st_save(1,"y.rds",alias=b,verbose=FALSE)
 write=.st_catalog_write
 local({
  testthat::local_mocked_bindings(.st_catalog_write=function(cat,path) {
    if (path==.st_catalog_path(b)) stop("second unavailable")
    write(cat,path=path)
  },.package="stamp")
  cat("first finish",attempt(st_batch_finish()),"disk",file.exists(catalog),"\n")
 })
 notes=st_batch_take()
 clock="2026-12-23T00:00:01.000000Z"
 r=save1(2)
 cat("new saved",!is.null(r$version_id),"finish",st_batch_finish(),"live",load1(v=NULL),"latest",load1(),"\n")
})
