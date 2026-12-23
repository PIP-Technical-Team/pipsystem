source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R"); use_main_library()
a <- commandArgs(TRUE); suppressMessages(pkgload::load_all(a[1], quiet=TRUE))
st_opts_reset(); st_init(tempfile(), alias="c", verbose=FALSE)
times <- c("2026-12-23T00:00:01.000000Z","2026-12-23T00:00:00.000000Z"); 
for (batch in as.logical(a[-1])) { f <- paste0("f",batch,".rds"); i <- 0L
 testthat::with_mocked_bindings({ if (batch) st_batch_start("c")
   for (v in 1:2) { i <- v; st_save(v, f, alias="c", verbose=FALSE) }
   if (batch) st_batch_finish() }, .st_now_utc=function() times[i], .package="stamp")
 q <- st_catalog_query("c"); q <- q[basename(q$path)==f]
 cat(basename(a[1]), if (batch) "batch" else "ordinary", "live", st_load(f,alias="c",verbose=FALSE), "st_latest", st_load(f,version=0,alias="c",verbose=FALSE), "\n")
}
