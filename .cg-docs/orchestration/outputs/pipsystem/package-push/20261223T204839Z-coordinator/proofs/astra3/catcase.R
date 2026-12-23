source("init.R")
save1(1)
newname <- file.path(dirname(catalog),"Catalog.qs2")
stopifnot(file.rename(catalog,newname),file.exists(catalog))
miss <- function() {
  info <- fs::file_info
  hidden <- FALSE
  testthat::local_mocked_bindings(file_info=function(path,...) {
    if(!hidden && identical(as.character(path),as.character(catalog))) {
      hidden <<- TRUE
      return(info(tempfile()))
    }
    info(path,...)
  },.package="fs")
  s <- save1(2,"y.rds")
  cat("miss",hidden,"id",length(s$version_id),"error",s$error,"\n")
}
cat("before",vers(),"listed",basename(newname) %in% list.files(dirname(catalog)),"\n")
miss()
cat("after",vers(),"new",vers("y.rds"),"\n")
cat("live y",load1("y.rds",NULL),"\n")
