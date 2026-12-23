source("init.R")
source(file.path(Sys.getenv("P"), "../pipdata/R/parallel.R"))
source(file.path(Sys.getenv("P"), "../pipdata/R/save_pip.R"))
for (z in .PD_SURVEY_STORES) st_init(file.path(root,z), alias=z,verbose=FALSE)
for(round in 1:3){
 jobs <- pd_prepare_group(1:12,function(i){
   alias <- .PD_SURVEY_STORES[(i-1)%%4+1]
   r <- pd_save_receipt(i+as.integer(round>1),paste0("item",i),alias)
   if(i==1 && round==2) quit(save="no",status=0,runLast=FALSE)
   list(r=r,pid=Sys.getpid())
 },workers=4L,stores=.PD_SURVEY_STORES)
 results <- Filter(Negate(is.null),lapply(jobs,"[[","result"))
 good <- vapply(results,function(j) isTRUE(j$r$success) && isTRUE(pd_revalidate_receipt(j$r)$success),TRUE)
 seen <- vapply(results,function(j) j$r$version_id %in% st_catalog_query(j$r$alias)$version_id,TRUE)
 cat(round,"processes",length(unique(sapply(results,"[[","pid"))),"verified",sum(good),"listed",sum(seen),"notes",sum(sapply(jobs,function(j)length(j$entries))),"versions",sum(sapply(.PD_SURVEY_STORES,function(s)nrow(.st_catalog_read_disk(.st_catalog_path(s))$versions))),"\n")
}
