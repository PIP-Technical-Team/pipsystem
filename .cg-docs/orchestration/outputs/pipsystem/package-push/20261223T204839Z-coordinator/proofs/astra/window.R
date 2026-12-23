source("init.R")
old <- save1(1,"old.rds")
run <- function() {
  exists <- fs::file_exists
  n <- 0L
  testthat::local_mocked_bindings(file_exists=function(path,...) {
    if (identical(as.character(path),as.character(catalog))) {
      n <<- n + 1L
      if (n <= 2L) return(FALSE)
    }
    exists(path,...)
  },.package="fs")
  st_batch_start(a)
  portable_failure(store)
  cat("checks",n,"disk after record",nrow(.st_read_qs2(catalog)$versions),"\n")
}
run()
cat("count",st_batch_finish(),"old versions",vers("old.rds"),"old file",st_load_version("old.rds",old$version_id,alias=a,verbose=FALSE),"\n")
