source("init.R")
save1(1)
s <- save1(2)
eval(parse(file="/Users/acastanedaa/temp/stamp-review/astra3/tests/testthat/test-portable-identity.R")[[3L]])
as_saved_by_earlier_stamp(a,"/other/mount")
target <- .st_version_dir("x.rds",s$version_id,a)
cat("before",vers(),"\n")
st_batch_start(a)
miss <- function() {
  shown <- fs::file_info
  hidden <- FALSE
  testthat::local_mocked_bindings(file_info=function(path,...) {
    if(!hidden && identical(as.character(path),as.character(target))) {
      hidden <<- TRUE
      return(shown(tempfile()))
    }
    shown(path,...)
  },.package="fs")
  out <- tryCatch(save1(3),error=function(e)list(error=conditionMessage(e)))
  cat("miss",hidden,"id",length(out$version_id),"error",out$error,"\n")
}
miss()
cat("finish",st_batch_finish(),"\n")
cat("versions",vers(),"catalog rows",nrow(st_catalog_query(a)),"old st_load found",is.numeric(attempt(load1(v=s$version_id))),"direct",st_load_version("x.rds",s$version_id,alias=a,verbose=FALSE),"\n")
cat("again skipped",save1(3)$skipped,"versions",vers(),"\n")
