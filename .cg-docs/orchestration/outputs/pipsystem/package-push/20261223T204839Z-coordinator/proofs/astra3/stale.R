source("init.R")
source(file.path(Sys.getenv("P"), "../pipdata/R/parallel.R"))
source(file.path(Sys.getenv("P"), "../pipdata/R/save_pip.R"))
grp <- function(change) pd_prepare_group(1:2, function(i) {
  id <- paste0("z",i)
  f <- as.character(.st_artifact_path(paste0(id,".qs2"),a))
  if(change) {
    fi <- fs::file_info
    old <- fi(f)$size
    testthat::local_mocked_bindings(file_info=function(path,...) {
      out <- fi(path,...)
      if (identical(as.character(path),f) && file.exists(f) && file.size(f)!=old) out$size <- old
      out
    },.package="fs")
  }
  pd_save_receipt(if(change) rnorm(10000) else i,id,a)
},workers=2L,stores=a)
invisible(grp(FALSE))
o <- grp(TRUE)
for (j in o) {
 r <- j$result
 file <- paste0(r$artifact,".qs2")
 cat("success",r$success,"revalidated", pd_revalidate_receipt(r)$success,"recorded",as.numeric(r$size_bytes),"disk",file.size(.st_artifact_path(file,a)),"pin",attempt({.st_save_retained_pin(file,a);"OK"}),"\n")
}
