source("init.R")
run=function(batch) {
 f=paste0("x",batch,".rds")
 clock="2026-12-23T00:00:00.000000Z"
 testthat::local_mocked_bindings(.st_now_utc=function() clock,.package="stamp")
 save1(0,f)
 older=.st_catalog_read(a)
 clock="2026-12-23T00:00:02.000000Z"
 save1(1,f)
 clock="2026-12-23T00:00:01.000000Z"
 read=.st_read_qs2
 seen=FALSE
 testthat::local_mocked_bindings(.st_read_qs2=function(path,...) {
   if(!seen && basename(path)=="catalog.qs2") {
     seen<<-TRUE
     cat("one old read",if(any(grepl("st_version_time",vapply(sys.calls(),function(z) deparse(z)[1], "")))) "at version time" else "elsewhere","\n")
     return(older)
   }
   read(path,...)
 },.package="stamp")
 if(batch) st_batch_start(a)
 r=save1(2,f)
 if(batch) st_batch_finish()
 cat("batch",batch,"error",!is.null(r$error),"live",load1(f,NULL),"latest",load1(f),"times",st_versions(f,a)$created_at,"\n")
}
run(FALSE);run(TRUE)
