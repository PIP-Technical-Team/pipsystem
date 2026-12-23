source("init.R")
st_state_set(disks_without_lock=as.character(fs::file_info(dirname(catalog))$device_id))
st_batch_start(a)
workers <- parallel::mclapply(c("x.rds","y.rds"), function(f) {
  request <- portable_request(store, f)
  result <- st_rebuild(portable_plan(request),function(path,parents) list(x=1,format="rds"))
  list(status=result$status, msg=result$msg, notes=st_batch_take())
},mc.cores=2L,mc.preschedule=FALSE)
notes <- do.call(c,lapply(workers, "[[", "notes"))
states <- function() vapply(c("x.rds","y.rds"),function(f) st_execution_info(f,alias=a)$state,"")
cat("workers",sapply(workers,"[[","status"),"notes",length(notes),"ID present",!is.null(.st_read_qs2(catalog)$store_id),"\n")
finish <- function() {
  exists <- fs::file_exists
  n <- 0L
  testthat::local_mocked_bindings(file_exists=function(path,...) {
    if (identical(as.character(path),as.character(catalog))) {
      n <<- n + 1L
      if (n <= 2L) return(FALSE)
    }
    exists(path,...)
  }, .package="fs")
  cat("finish",st_batch_finish(notes),"checks",n,"\n")
}
cat("count",st_batch_finish(),"\n")
cat("ID present",!is.null(.st_read_qs2(catalog)$store_id),"states",states(),"\n")
cat("rebuild plan",portable_plan(portable_request(store,"x.rds"))$reason,"\n")
req <- portable_request(store,"x.rds")
cat("retry",attempt(st_rebuild(portable_plan(req),function(path,parents) list(x=1,format="rds"))$status),"\n")
