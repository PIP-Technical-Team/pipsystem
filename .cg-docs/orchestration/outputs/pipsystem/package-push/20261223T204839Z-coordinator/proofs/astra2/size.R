source("init.R")
hidden_size <- function(expr) {
  info <- fs::file_info
  path1 <- as.character(.st_artifact_path("x.rds",a))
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
st_batch_start(a)
s <- hidden_size(save1(1))
cat("id",length(s$version_id),"error",s$error,"size",as.numeric(s$metadata$size_bytes),"logged",st_batch_finish(),"versions",vers(),"\n")
cat("check",attempt({.st_save_retained_pin("x.rds",a);"OK"}),"retry",save1(1)$skipped,"versions",vers(),"\n")
