source("init.R")
st_batch_start(a)
jobs <- suppressWarnings(parallel::mclapply(1:2,function(i) {
  if (i==1) {
    actual <- base::writeBin
    testthat::local_mocked_bindings(writeBin=function(object,con,...) {
      if (inherits(con,"connection") && endsWith(summary(con)$description,"/artifact.tmp")) {
        actual(object[1:6],con,...)
        flush(con)
        tools::pskill(Sys.getpid(),signal=9L)
      }
      actual(object,con,...)
    },.package="base")
    save1(data.frame(x=1:5),"x.csv")
  } else save1(2,"y.rds")
  st_batch_take()
},mc.cores=2L,mc.preschedule=FALSE))
st_batch_finish(unlist(jobs,recursive=FALSE))
dir <- dirname(.st_version_dir("x.csv","id",a))
id <- list.files(dir)[1]
cat("worker lost",is.null(jobs[[1]]),"versions",vers("x.csv"),"live",nrow(load1("x.csv",NULL)),"direct",attempt(nrow(st_load_version("x.csv",id,alias=a,verbose=FALSE))),"\n")
retry <- save1(data.frame(x=1:5),"x.csv")
cat("retry",nrow(load1("x.csv")),"interrupted version",attempt(nrow(st_load_version("x.csv",id,alias=a,verbose=FALSE))),"\n")
