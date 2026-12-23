source("init.R")
run <- function(mode, request, repeat_notes) {
  suppressMessages(st_opts(meta_format=mode,retain_versions=Inf))
  roots <- file.path(tempfile(),c("a","b"))
  stores <- paste0(c("first","second"),mode,request,repeat_notes)
  for(i in 1:2) st_init(roots[i],alias=stores[i],verbose=FALSE)
  st_batch_start(stores)
  work <- function(i) {
    f=paste0("file",i,".rds")
    idx=1L+(i%%2); alias=stores[idx]
    req=if(request) portable_request(list(root=roots[idx]),f)
    write=function(value) st_save(value,f,alias=alias,verbose=FALSE,request=req)
    s1=write(i); n1=st_batch_take(); s2=write(i+10); n2=st_batch_take()
    stopifnot(length(n1)==1L,length(n2)==1L)
    list(alias=alias,file=f,notes=c(n2,n1),id=s2$version_id)
  }
  ans=parallel::mclapply(1:4,work,mc.cores=2L)
  notes=unlist(lapply(ans,'[[','notes'),recursive=FALSE)
  err=local({
    write=.st_catalog_write
    testthat::local_mocked_bindings(.st_catalog_write=function(cat,path){
      if(path==.st_catalog_path(stores[2]))stop("second unavailable")
      write(cat,path=path)
    },.package="stamp")
    attempt(st_batch_finish(notes))
  })
  stopifnot(err=="second unavailable",nrow(.st_catalog_read_disk(.st_catalog_path(stores[1]))$versions)==4,
            !file.exists(.st_catalog_path(stores[2])))
  count=if(repeat_notes) st_batch_finish(rev(notes)) else st_batch_finish()
  stopifnot(count==4L)
  for(i in 1:4) {
    r=ans[[i]]; f=r$file; alias=r$alias; v=st_versions(f,alias)
    q=st_catalog_query(alias)
    stopifnot(nrow(v)==2L,identical(v$version_id[1],r$id),
       identical(.st_save_retained_pin(f,alias),r$id),
       identical(q$version_id[basename(q$path)==f],r$id),
       identical(st_load(f,version=0,alias=alias,verbose=FALSE),i+10),
       all(v$sidecar_format==mode))
  }
  cat(mode,"request",request,"resubmit",repeat_notes,"ok\n")
}
for(m in c("json","qs2","both")) for(req in c(FALSE,TRUE)) for(re in c(FALSE,TRUE)) run(m,req,re)
