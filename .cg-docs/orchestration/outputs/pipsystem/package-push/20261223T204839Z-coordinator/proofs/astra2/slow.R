source("init.R")
source("/Users/acastanedaa/Developer/pip-backend-v2/pipdata/R/parallel.R")
source("/Users/acastanedaa/Developer/pip-backend-v2/pipdata/R/save_pip.R")
pd_log_count <- function() 0L
pd_log_since <- function(...) NULL
pd_log_replay <- function(...) NULL
st_init(root,state_dir=".STAMP",alias="other",verbose=FALSE)
st_state_set(disks_without_lock=as.character(fs::file_info(root)$device_id))
save1(0,"seed.rds")
stopifnot(file.exists(.st_catalog_path("other")))
for (use in c("review","other")) {
  jobs <- pd_prepare_group(1:2, function(i) {
    write <- .st_catalog_write
    testthat::local_mocked_bindings(.st_catalog_write=function(...) {
      if (i==2) Sys.sleep(0.7) else Sys.sleep(0.3)
      write(...)
    }, .package="stamp")
    pd_save_receipt(i,paste0(use,i),use)
  },workers=2L,stores="review")
  ids <- vapply(jobs,function(j) j$result$version_id,"")
  good <- vapply(jobs,function(j) j$result$success,TRUE)
  seen <- ids %in% st_catalog_query(a)$version_id
  cat(use,"success",sum(good),"notes",sum(vapply(jobs,function(j) length(j$entries),0L)),"listed",sum(seen),"success but missing",sum(good & !seen),"\n")
}
