source("persist.R")
source("/Users/acastanedaa/Developer/pip-backend-v2/pipdata/R/parallel.R")
pd_log_count <- function() 0L
pd_log_since <- function(...) NULL
pd_log_replay <- function(...) NULL
req <- portable_request(store,"x.rds")
build <- function(r,x) st_rebuild(portable_plan(r),function(path,parents) list(x=x,format="rds"))
state <- function() st_execution_info("x.rds",alias=a)$state
cat("initial",build(req,1)$status,state(),"\n")
req$components$calculation$hash <- "aaaaaaaaaaaaaaaa"
parent <- Sys.getpid()
jobs <- pd_prepare_group(1:2, function(i) {
  if (i==1) {
    result <- build(req,2)
    writeLines(result$status,file.path(root,"worker"))
    stopifnot(Sys.getpid()!=parent)
    tools::pskill(Sys.getpid(),signal=9L)
  }
  save1(3,"other.rds")
},workers=2L,stores=a)
cat("worker",readLines(file.path(root,"worker")),"lost",is.null(jobs[[1]]),"other",load1("other.rds"),"\n")
cat("live",load1(v=NULL),"latest",load1(),"state",state(),"\n")
cat("restored",attempt(st_restore("x.rds",version=0,alias=a,verbose=FALSE)),"live",load1(v=NULL),"state",state(),"\n")
retry <- build(req,2)
cat("retry",retry$status,retry$reason,"\n")
