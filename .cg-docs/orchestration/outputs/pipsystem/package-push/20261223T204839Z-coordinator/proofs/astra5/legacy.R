source("init.R")
check=function(f,oldtime,batch=FALSE,req=FALSE){
  clock=oldtime
  testthat::local_mocked_bindings(.st_now_utc=function() clock,.package="stamp")
  request=if(req)portable_request(store,f)
  old=save1(1,f,request=request)
  child=paste0("child-",f)
  save1(10,child,parents=list(list(path=old$path,version_id=old$version_id)))
  clock="2026-12-23T00:00:01.500000Z"
  if(batch)st_batch_start(a)
  new=attempt(save1(2,f,request=request))
  if(batch)st_batch_finish()
  cat(f,"live",load1(f,NULL),"latest",load1(f),"previous",load1(f,-1),"stale",st_is_stale(child,a),"strict plan rows",nrow(st_plan_rebuild(old$path,mode="strict")),"error",if(is.character(new))new else !is.null(new$error),"\n")
}
check("ordinary.rds","2026-12-23T00:00:01Z")
check("batch.rds","2026-12-23T00:00:01Z",TRUE)
check("request.rds","2026-12-23T00:00:01Z",FALSE,TRUE)
check("bad.rds","unreadable")
