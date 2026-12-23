source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
pkg <- commandArgs(TRUE)[1]
suppressMessages(pkgload::load_all(pkg))
run <- function(mode, times) {
  st_opts_reset()
  rm(list=ls(.stamp_aliases,all.names=TRUE),envir=.stamp_aliases)
  root <- tempfile()
  for(a in c("a","b")) st_init(file.path(root,a),alias=a,verbose=FALSE)
  s <- function(i,f="x.rds",alias="a"){
    now <<- sprintf("2026-12-23T00:00:%02d.000000Z",times[i])
    st_save(i,f,alias=alias,verbose=FALSE)
  }
  now <- ""
  testthat::local_mocked_bindings(.st_now_utc=function() now,.package="stamp")
  read <- function(v) st_load_version("x.rds",v,alias="a",verbose=FALSE)
  q <- function() read(st_catalog_query("a")[basename(path)=="x.rds"]$version_id[1])
  if(mode!="ordinary") st_batch_start(c("a","b"))
  if(mode=="fork") {
    notes <- parallel::mclapply(c("x.rds","y.rds"),function(f) {
      s(1,f); old <- st_batch_take(); s(2,f); c(st_batch_take(),old)
    },mc.cores=2)
    st_batch_finish(do.call(c,rev(notes)))
  } else {
    s(1); if(mode!="withdraw") s(2)
    if(mode=="batch") st_batch_finish()
    if(mode=="reverse") st_batch_finish(rev(st_batch_take()))
    if(mode %in% c("retry","withdraw")) {
      s(1,"y.rds","b")
      write <- .st_catalog_write
      testthat::with_mocked_bindings({
        e <- tryCatch(st_batch_finish(),error=conditionMessage)
        stopifnot(e=="offline",file.exists(.st_catalog_path("a")),!file.exists(.st_catalog_path("b")))
      },.st_catalog_write=function(cat,path) {
        if(path==.st_catalog_path("b")) stop("offline")
        write(cat,path=path)
      },.package="stamp")
      if(mode=="withdraw") {notes <- st_batch_take(); s(2)}
      st_batch_finish()
    }
  }
  cat(basename(pkg),mode,paste(times,collapse=","),"live",st_load("x.rds",alias="a",verbose=FALSE),"latest",read(st_latest("x.rds","a")),"query",q())
  suppressMessages(st_prune_versions(policy=1L,dry_run=FALSE,alias="a"))
  cat(" retained",read(st_latest("x.rds","a")),"\n")
}
for(times in list(2:1,1:2,c(1,1))) for(mode in c("ordinary",if(exists("st_batch_start")) c("batch","reverse","fork","retry","withdraw"))) run(mode,times)
