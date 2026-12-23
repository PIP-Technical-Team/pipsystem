if(commandArgs(TRUE)[1]=="base") source("base-init.R") else source("init.R")
old <- save1(1)
target <- as.character(.st_artifact_path("x.rds",a))
fi <- fs::file_info
one <- function(){
  hit <- 0L
  testthat::local_mocked_bindings(file_info=function(path,...) {
    out <- fi(path,...)
    if(!hit && identical(as.character(path),target) && isTRUE(out$size != old$metadata$size_bytes)) {
      hit <<- hit+1L; out$size <- old$metadata$size_bytes
    }
    out
  },.package="fs")
  s <- save1(letters)
  cat("stale replies",hit,"version",length(s$version_id),"recorded",st_versions("x.rds",alias=a)$size_bytes[1],"file",file.size(target),"pin",attempt({.st_save_retained_pin("x.rds",a);"OK"}),"\n")
}
one()
