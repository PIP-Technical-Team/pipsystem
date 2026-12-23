source("init.R")
old <- save1(1,"old.rds")
run <- function() {
  exists <- fs::file_exists
  n <- 0L
  testthat::local_mocked_bindings(file_exists=function(path,...) {
    if (identical(as.character(path),as.character(catalog))) {
      n <<- n + 1L
      if (n %in% c(1L,3L)) return(FALSE)
      cat("visible at check",n,"versions on disk",nrow(.st_read_qs2(catalog)$versions),"\n")
    }
    exists(path,...)
  }, .package="fs")
  st_batch_start(a)
  save1(2)
  cat("count",st_batch_finish(),"checks",n,"\n")
}
run()
cat("old",vers("old.rds"),"new",vers(),"saved file",file.exists(file.path(.st_version_dir("old.rds",old$version_id,a),"artifact")),"\n")
