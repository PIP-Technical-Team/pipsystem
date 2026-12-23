source("common.R")
st_init(file.path(root,"a"),verbose=FALSE)
p <- st_save(1,"p.rds",verbose=FALSE)
kid <- st_save(10,"kid.rds",parents=list(list(path=p$path, version_id=p$version_id)),verbose=FALSE)
show_plan <- function() {
  cat("plan", nrow(st_plan_rebuild(p$path)), "strict",nrow(st_plan_rebuild(p$path, mode="strict")), "children",tryCatch(nrow(st_children(p$path)),error=function(e) "ERROR"),"kid",st_load("kid.rds",verbose=FALSE),"parent",st_load("p.rds",verbose=FALSE),"stale", tryCatch(st_is_stale(kid$path),error=function(e) "ERROR"),"\n")
}
show_plan()
st_batch_start("a")
p2 <- st_save(2,"p.rds",verbose=FALSE)
show_plan()
write <- .st_catalog_write
testthat::with_mocked_bindings({
  cat("finish",tryCatch(st_batch_finish(),error=conditionMessage),"\n")
},.st_catalog_write=function(cat,path) {
   write(cat,path=path)
   stop("lost reply")
},.package="stamp")
show_plan()
plan <- st_plan_rebuild(p$path)
cat("retry",st_batch_finish(),"\n")
show_plan()
cat("rebuilds",nrow(st_rebuild(plan,rebuild_fun=function(...) 20)),"kid",st_load("kid.rds",verbose=FALSE),"\n")
