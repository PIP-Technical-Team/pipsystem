source("init.R")
run=function(m,req,batch){
  suppressMessages(st_opts(meta_format=m))
  f=paste0(m,req,batch,".rds"); r=if(req)portable_request(store,f)
  init=save1(1,f,request=r)
  if(batch)st_batch_start(a)
  target=as.character(.st_artifact_path(f,a)); fi=fs::file_info;hit=FALSE
  out=local({
    testthat::local_mocked_bindings(file_info=function(path,...){
       v=fi(path,...)
       if(!hit && identical(as.character(path),target) && isTRUE(v$size!=init$metadata$size_bytes)){
         hit<<-TRUE;v$size=init$metadata$size_bytes
       }
       v
    },.package="fs")
    attempt(save1(letters,f,request=r))
  })
  msg=if(req)out else out$error
  stopifnot(hit,grepl("not complete",msg),vers(f)==1, load1(f)==1,load1(f,NULL)[1]=="a")
  if(batch)stopifnot(st_batch_finish()==0L)
  if(req) stopifnot(st_restore(f,0,verbose=FALSE,alias=a)==1)
  good=save1(letters,f,request=r)
  stopifnot(identical(good$version_id,.st_save_retained_pin(f,a)),
            identical(load1(f),letters),st_versions(f,a)$size_bytes[1]==file.size(target))
  cat(m,"request",req,"batch",batch,"rejected then recovered\n")
}
for(m in c("json","qs2","both"))for(req in c(FALSE,TRUE))for(batch in c(FALSE,TRUE))run(m,req,batch)
