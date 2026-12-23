source("common.R")
st_init(file.path(getwd(),"restart"),verbose=FALSE)
if (commandArgs(TRUE)[1]=="open"){
  old <- st_save(0,"x.rds",verbose=FALSE)
  st_batch_start("default")
  first <- st_save(1,"x.rds",verbose=FALSE)
  second <- st_save(2,"x.rds",verbose=FALSE)
  saveRDS(first$version_id,"first-id.rds")
  testthat::with_mocked_bindings({
    cat(tryCatch(st_batch_finish(),error=conditionMessage),"\n")
  },.st_catalog_write=function(...)stop("offline"),.package="stamp")
} else {
  f <- "x.rds"
  read <- function(version=NULL) st_load(f,version=version,verbose=FALSE)
  cat("notes",length(st_batch_take()),"live",read(),"recorded",read(0),"earlier snapshot",st_load_version(f,readRDS("first-id.rds"),verbose=FALSE),"\n")
  save <- st_save(read(),f,verbose=FALSE)
  cat("newly recorded",read(0),"count",nrow(st_versions(f)),"\n")
}
