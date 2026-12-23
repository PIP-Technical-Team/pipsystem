source("init.R")
local({
  testthat::local_mocked_bindings(.st_now_utc=function() "2026-12-23T00:00:00.000000Z", .package="stamp")
  for (k in 4:9) {
    f=paste0("x",k,".rds")
    st_batch_start(a)
    first=save1(1,f); old=st_batch_take()
    last=save1(2,f); new=st_batch_take()
    n=st_batch_finish(c(new,old))
    q=st_catalog_query(a)
    cat(f,first$version_id,last$version_id,"live",load1(f,NULL),"latest",load1(f),"catalog",load1(f,q$version_id[basename(q$path)==f]),"pin",attempt(.st_save_retained_pin(f,a)),"\n")
  }
})
