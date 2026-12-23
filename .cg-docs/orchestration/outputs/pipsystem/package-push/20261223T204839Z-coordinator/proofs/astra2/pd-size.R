source("init.R")
hidden_size <- function(expr) {
  info <- fs::file_info
  path1 <- as.character(.st_artifact_path("x.qs2",a))
  hit <- FALSE
  testthat::local_mocked_bindings(file_info=function(path,...) {
    if (!hit && identical(as.character(path),path1) && file.exists(path1) &&
       any(grepl("unname|size_bytes = unname",vapply(sys.calls(), function(call) deparse(call)[1],"")))) {
      hit <<- TRUE
      return(info(paste0(path,".missing"),...))
    }
    info(path,...)
  },.package="fs")
  value <- force(expr)
  cat("missed",hit,"\n")
  value
}
source("/Users/acastanedaa/Developer/pip-backend-v2/pipdata/R/save_pip.R")
st_batch_start(a)
s <- hidden_size(pd_save_receipt(1,"x",a))
cat("success",s$success,"size",s$size_bytes,"recorded",st_batch_finish(),"\n")
cat("revalidated",pd_revalidate_receipt(s)$success,"check",attempt({.st_save_retained_pin("x.qs2",a);"OK"}),"\n")
cat("retry", pd_save_receipt(1,"x",a)$success,"versions",vers("x.qs2"),"\n")
cat("pipload SHA",utils::packageDescription("pipload")$RemoteSha,"\n")
