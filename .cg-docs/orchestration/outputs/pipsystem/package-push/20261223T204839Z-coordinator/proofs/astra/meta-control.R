source("init.R")
st_batch_start(a)
miss <- function() {
  exists <- fs::file_exists
  hidden <- FALSE
  side <- as.character(.st_sidecar_path("x.rds","json",a))
  testthat::local_mocked_bindings(file_exists=function(path,...) {
    if (FALSE && !hidden && identical(as.character(path),side) && file.exists(side) &&
        any(grepl("^\\.st_version_commit_files", vapply(sys.calls(), function(call) deparse(call)[1], "")))) {
      hidden <<- TRUE
      return(FALSE)
    }
    exists(path,...)
  }, .package="fs")
  result <- save1(1,metadata=list(tag="v1"))
  cat("hidden",hidden,"success",!is.null(result$version_id),"error",result$error,"\n")
  result
}
x <- miss()
cat("count",st_batch_finish(),"catalog",st_versions("x.rds",alias=a)$sidecar_format,"files",list.files(.st_version_dir("x.rds",x$version_id,a)),"\n")
cat("read",attempt(st_read_sidecar("x.rds",alias=a,version_id=x$version_id)$tag),"\n")
retry <- save1(1,metadata=list(tag="v1"))
cat("retry skipped",retry$skipped,"versions",vers(),"\n")
