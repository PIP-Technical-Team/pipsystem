source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
pkg <- commandArgs(TRUE)[1]
suppressMessages(pkgload::load_all(pkg))
batched <- exists("st_batch_start")
for (what in c("same","different","other-file","changed-id")) {
  st_init(tempfile(),verbose=FALSE)
  f <- "v.rds"
  s <- function(v,file=f) st_save(v,file,verbose=FALSE)
  old <- s(0)
  if (what == "changed-id") {
    d <- .st_catalog_read()
    d$store_id <- "old"
    .st_catalog_write(d)
  }
  testthat::with_mocked_bindings({
    if (batched) {
      st_batch_start("default")
      pending <- s(1)
      if (what == "changed-id") {
        d$store_id <- "new"
        .st_catalog_write(d)
        stopifnot(grepl("original ID",tryCatch(st_batch_finish(),error=conditionMessage)))
      } else {
        testthat::with_mocked_bindings({
          stopifnot(tryCatch(st_batch_finish(),error=conditionMessage)=="offline")
        }, .st_catalog_write=function(...) stop("offline"),.package="stamp")
      }
      notes <- st_batch_take()
      stopifnot(length(notes)==1L,is.null(st_state_get("batch")))
      st_batch_start("default")
      stopifnot(grepl("another batch",tryCatch(st_batch_finish(notes),error=conditionMessage)))
      st_batch_finish()
    } else {
      testthat::with_mocked_bindings({
        invisible(s(1))
      }, .st_catalog_write=function(...) stop("offline"),.package="stamp")
    }
    dirs <- function() list.dirs(dirname(.st_version_dir(f,old$version_id)),recursive=FALSE,full.names=FALSE)
    orphan <- setdiff(dirs(),old$version_id)
    stopifnot(length(orphan)==1L)
    if (what=="other-file") stopifnot(s(3,"y.rds")$version_id==st_latest("y.rds"))
    value <- if(what=="different") 2 else 1
    saved <- s(value)
    stopifnot(saved$version_id==st_latest(f),st_load(f,version=0,verbose=FALSE)==value,
              st_load_version(f,orphan,verbose=FALSE)==1, nrow(st_versions(f))==2L,
              !orphan %in% st_versions(f)$version_id, length(dirs())==3L)
    cat(basename(pkg),what,"latest",value,"folders",length(dirs()),"records",nrow(st_versions(f)),"suffix",endsWith(saved$version_id,"-0000000002"),"\n")
  },.st_now_utc=function() "2030-10-10T10:10:10.000000Z",.package="stamp")
}
