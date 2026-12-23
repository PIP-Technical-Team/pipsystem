source("init.R")
st_batch_start(a)
s <- save1(1)
interrupt_finish <- function() {
  testthat::local_mocked_bindings(.st_catalog_write=function(...) stop("drive offline"),.package="stamp")
  attempt(st_batch_finish())
}
cat("first finish",interrupt_finish(),"\n")
withdrawn <- st_batch_take()
s2 <- save1(1)
cat("withdrawn",length(withdrawn),"skip",s2$skipped,"same",identical(s2$version_id,s$version_id),"before",vers(),"finish",st_batch_finish(),"after",vers(),"\n")
