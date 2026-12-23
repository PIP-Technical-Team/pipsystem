source("common.R")
a <- save_obj("a.rds",1)
b <- save_obj("b.rds",2,a)
cc <- save_obj("c.rds",3,b)
d <- save_obj("d.rds",4,cc)
a2 <- save_obj("a.rds",11)
b2 <- save_obj("b.rds",12,a)
cc2 <- save_obj("c.rds",13,b)
before <- st_plan_rebuild(a$path)
recipe <- list(schema=1L,path=file.path(root,"r.rds"),root=TRUE,parents=list(),
  required_components="calculation",components=list(calculation=list(
    hash="0123456789abcdef",algorithm="siphash13",schema="v1")),
  semantic_schema=NULL,semantic=list(),format="rds")
rp <- function() st_plan_rebuild(recipe$path, include_targets=TRUE, requests=list(recipe))
print(st_rebuild(rp(),function(...) list(x=5L))$status)
req_plan <- rp()
executed <- 0L
builder <- function(...) {
  executed <<- executed + 1L
  list(x=99L)
}
cat("before",basename(before$path),"request",req_plan$decision,"\n")
for(after in c(FALSE,TRUE)){
 st_batch_start("default")
 a3 <- save_obj("a.rds",21+as.integer(after))
 fail_finish(after)
 errors <- plans("a.rds")
 cat("failed plan stops",sum(grepl("failed",errors)),"/",length(errors),"\n")
 for(plan in list(before,req_plan)) {
  print(result(st_rebuild(plan,builder)$status))
  print(result(st_rebuild(plan,builder,dry_run=TRUE)$status))
 }
 cat("builders run",executed,"request decision",rp()$decision,"execution info",st_execution_info(recipe$path)$state,"\n")
 reads <- list(function() st_latest("a.rds"),function() st_children("a.rds"),
  function() st_lineage("b.rds"),function() st_versions("b.rds"),function() st_info("a.rds"),
  function() st_is_stale("b.rds"),function() st_catalog_query(),
  function() st_load("a.rds",version=0,verbose=FALSE),function() st_save(7,"a.rds",verbose=FALSE),
  function() st_should_save(recipe$path,x=5L,request=recipe),
  function() st_is_stale(recipe$path,request=recipe),
  function() st_prune_versions("a.rds",1L,dry_run=TRUE))
 for(f in reads) cat(deparse(body(f)),substr(result(f()),1,65),"\n")
 cat("live",st_load("a.rds",verbose=FALSE),"exact",st_load_version("a.rds",a$version_id,verbose=FALSE),"\n")
 cat("retry", st_batch_finish(), "plan",basename(st_plan_rebuild("a.rds")$path),"\n")
}
disk <- .st_catalog_read_disk
for(mode in c("strict","propagate")) {
 for(include in c(FALSE,TRUE)){
  for(depth in c(1,2,3,Inf)){
   n <- 0L
   when <- Inf
   plan <- function() st_plan_rebuild(a$path,depth,include,mode)
   testthat::with_mocked_bindings({
      good <- plan()
      stopifnot(nrow(good)==min(depth,3)+(include && mode=="propagate"))
      trials <- n
      bad <- integer()
      for(when in seq_len(trials)){
        n <- 0L
        error <- result(plan())
        if(!identical(error,"ERROR away")) bad <- c(bad, when)
      }
      cat(mode,include,depth,"failures detected",trials-length(bad),"/",trials,"misses",bad,"\n")
   },.st_catalog_read_disk=function(...) {
      n <<- n+1L
      if(n==when) stop("away")
      disk(...)
   },.package="stamp")
  }
 }
}
