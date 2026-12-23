source("init.R")
probe=function(f,t1,t2,batch=FALSE) {
  clock=t1
  testthat::local_mocked_bindings(.st_now_utc=function() clock,.package="stamp")
  if(batch) st_batch_start(a)
  first=save1(1,f);clock=t2;last=save1(2,f)
  if(batch) st_batch_finish(rev(st_batch_take()))
  q=st_catalog_query(a)
  cat(f,"live",load1(f,NULL),"latest",load1(f),"catalog",load1(f,q$version_id[basename(q$path)==f]),"times",paste(st_versions(f,a)$created_at,collapse=" "), "error",last$error,"\n")
}
for(b in c(FALSE,TRUE)) {
 probe(paste0("whole",b,".rds"),"2026-12-23T00:00:01Z","2026-12-23T00:00:00.000000Z",b)
 probe(paste0("bad",b,".rds"),"unreadable","2026-12-23T00:00:00.000000Z",b)
 probe(paste0("round",b,".rds"),"2026-12-23T23:59:59.999999Z","2026-12-23T00:00:00.000000Z",b)
}
