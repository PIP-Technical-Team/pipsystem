source("init.R")
st_batch_start(a)
run <- function() {
  copy <- .st_copy_file
  testthat::local_mocked_bindings(.st_copy_file=function(from,to) {
    if (basename(to)=="artifact") {
      writeLines(c("x","1","2"),to)
      id <- basename(dirname(to))
      cat("during: versions",vers("x.csv"),"live",nrow(load1("x.csv",NULL)),"by id",attempt(nrow(load1("x.csv",id))),"direct",attempt(nrow(st_load_version("x.csv",id,alias=a,verbose=FALSE))),"\n")
    }
    copy(from,to)
  },.package="stamp")
  save1(data.frame(x=1:5),"x.csv")
}
s <- run()
cat("recorded",st_batch_finish(),"after",nrow(load1("x.csv",s$version_id)),"\n")
