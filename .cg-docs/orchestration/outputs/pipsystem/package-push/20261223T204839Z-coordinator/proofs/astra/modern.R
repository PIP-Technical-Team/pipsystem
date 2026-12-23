source("init.R")
st_batch_start(a)
miss <- function() {
  exists <- fs::file_exists
  hidden <- FALSE
  side <- as.character(.st_sidecar_path("x.rds","json",a))
  testthat::local_mocked_bindings(file_exists=function(path,...) {
    if (!hidden && identical(as.character(path),side) && file.exists(side) &&
        any(grepl("^\\.st_version_commit_files", vapply(sys.calls(), function(call) deparse(call)[1], "")))) {
      hidden <<- TRUE
      return(FALSE)
    }
    exists(path,...)
  }, .package="fs")
  result <- tryCatch(save1(1,request=portable_request(store,"x.rds")),error=function(e) list(error=conditionMessage(e)))
  cat("hidden",hidden,"success",!is.null(result$version_id),"error",result$error,"\n")
  result
}
x <- miss()
cat("count",st_batch_finish(),"versions",vers(),"\n")
cat("read",attempt(st_read_sidecar("x.rds",alias=a,version_id=st_latest("x.rds",a))$tag),"\n")
