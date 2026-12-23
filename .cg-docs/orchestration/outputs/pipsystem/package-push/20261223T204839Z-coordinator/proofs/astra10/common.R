source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
pkg <- Sys.getenv("PKG","astra10")
suppressMessages(pkgload::load_all(file.path("/Users/acastanedaa/temp/stamp-review",pkg)))
st_opts_reset()
root <- tempfile()
st_init(root,verbose=FALSE)
save_obj <- function(file, x, parent=NULL, alias=NULL) {
  parents <- if (is.null(parent)) list() else list(list(path=parent$path, version_id=parent$version_id))
  st_save(x,file,parents=parents,verbose=FALSE,alias=alias)
}
result <- function(expr) tryCatch(suppressMessages(force(expr)), error=function(e) paste("ERROR",strsplit(conditionMessage(e),"\n")[[1]][1]))
cases <- expand.grid(depth=c(1,2,3,Inf), include_targets=c(FALSE,TRUE),mode=c("strict","propagate"), stringsAsFactors=FALSE)
plans <- function(target) apply(seq_len(nrow(cases)) |> as.matrix(), 1, function(i) {
  ans <- result(do.call(st_plan_rebuild, c(list(targets=target), as.list(cases[i,]))))
  if (is.data.frame(ans)) paste0(nrow(ans)," rows") else ans
})
show <- function(target) print(table(plans(target)))
fail_finish <- function(after_write=TRUE){
  writer <- .st_catalog_write
  testthat::with_mocked_bindings({
    print(result(st_batch_finish()))
  }, .st_catalog_write=function(cat,path) {
     if (after_write) writer(cat,path=path)
     stop("lost reply")
  }, .package="stamp")
}
