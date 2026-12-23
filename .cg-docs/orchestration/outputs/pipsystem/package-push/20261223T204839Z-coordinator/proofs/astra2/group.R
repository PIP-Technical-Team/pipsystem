source("init.R")
source("/Users/acastanedaa/Developer/pip-backend-v2/pipdata/R/parallel.R")
pd_log_count <- function() 0L
pd_log_since <- function(...) NULL
pd_log_replay <- function(...) NULL
other <- paste0(root,"-second")
stopifnot(file.symlink(root,other))
st_init(other,alias="other",verbose=FALSE)
st_state_set(disks_without_lock=as.character(fs::file_info(root)$device_id))
for (use in c("review","other")) {
  jobs <- pd_prepare_group(1:8, function(i) {
    st_save(i,paste0(use,i,".rds"),alias=use,verbose=FALSE)$version_id
  },workers=4L,stores="review")
  ids <- vapply(jobs, function(j) j$result,"")
  cat(use,"returned",length(ids),"notes",sum(vapply(jobs,function(j) length(j$entries),0L)),"in catalog",sum(ids %in% st_catalog_query(a)$version_id),"\n")
}
