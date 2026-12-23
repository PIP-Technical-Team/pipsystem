source("init.R")
local({
 clock="2026-12-23T23:59:59.999999Z"
 testthat::local_mocked_bindings(.st_now_utc=function() clock,.package="stamp")
 st_batch_start(a)
 ans=parallel::mclapply(1:4,function(i) {
  f=paste0("file",i,".rds")
  req=if(i%%2) portable_request(store,f)
  for(j in seq_len(if(i==2) 201 else 5)) {
    r=save1(j,f,request=req)
    stopifnot(is.null(r$error))
  }
  rev(st_batch_take())
 },mc.cores=2L)
 stopifnot(st_batch_finish(do.call(c,ans))==216L)
 for(i in 1:4) {
  f=paste0("file",i,".rds")
  times=st_versions(f,a)$created_at
  n=length(times)
  stopifnot(all(diff(as.numeric(.st_parse_utc_times(times)))<0),load1(f)==n,load1(f,-1)==n-1,load1(f,1-n)==1,.st_save_retained_pin(f,a)==st_latest(f,a))
  cat(f,n,"ordered, offsets OK\n")
 }
 p=save1(1,"p.rds")
 save1(9,"child.rds",parents=list(list(path=p$path,version_id=p$version_id)))
 clock="2026-12-21T20:00:00.000000Z"
 save1(2,"p.rds")
 cat("stale",st_is_stale("child.rds",a),"plan",st_plan_rebuild(p$path,mode="strict")$reason,"\n")
 req=portable_request(store)
 for(i in 1:2) {
   req$components$calculation$hash=paste0("0123456789abcde",i)
   b=st_rebuild(portable_plan(req),rebuild_fun=function(path,parents) list(x=i,format="rds"))
   cat("rebuild",b$status,"execution",st_execution_info(req$path,alias=a)$state,"stale",st_is_stale(req$path,a,req),"plan",portable_plan(req)$decision,"\n")
 }
})
