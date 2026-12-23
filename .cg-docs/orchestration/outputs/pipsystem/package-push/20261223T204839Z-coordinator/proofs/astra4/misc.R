source("init.R")
for(mode in c("json","qs2","both")){
  suppressMessages(st_opts(meta_format=mode,retain_versions=Inf))
  f=paste0(mode,".rds")
  orig=save1(1,f)
  # Retain a legacy ID for this file and load a legacy catalog.
  c1=.st_catalog_read(a)
  id=c1$artifacts$artifact_id[basename(c1$artifacts$path)==f]
  old=secretbase::siphash13(.st_norm_path(file.path(root,f)))
  for(tbl in c("artifacts","versions")){
    c1[[tbl]]=as.data.frame(c1[[tbl]])
    c1[[tbl]]$artifact_id[c1[[tbl]]$artifact_id==id]=old
  }
  c1$parents_index=NULL
  .st_write_qs2(c1,catalog)
  stopifnot(load1(f)==1)
  st_batch_start(a)
  s=save1(2,f); n=st_batch_take(); t=save1(3,f)
  stopifnot(st_batch_finish(c(st_batch_take(),n))==2,vers(f)==3,
    load1(f)==3, load1(f,orig$version_id)==1,load1(f,s$version_id)==2,
    .st_artifact_id(file.path(root,f),a)==old)
  suppressMessages(st_opts(retain_versions=2))
  stopifnot(st_restore(f,version=orig$version_id,alias=a,verbose=FALSE)==1,
            vers(f)==2,load1(f)==1,load1(f,NULL)==1)
  stopifnot(!is.null(save1(4,f)$version_id),vers(f)==2, load1(f)==4,save1(4,f)$skipped)
  cat(mode,"legacy, restore, retention, skip ok\n")
}
