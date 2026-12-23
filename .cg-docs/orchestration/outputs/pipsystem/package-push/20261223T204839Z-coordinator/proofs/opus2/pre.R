source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R"); use_main_library()
PKG <- Sys.getenv("PKG", "/Users/acastanedaa/temp/stamp-review/opus2")
suppressMessages(pkgload::load_all(PKG, quiet=TRUE, helpers=FALSE, export_all=TRUE))
new <- function(a) { r <- tempfile("st-", "/private/tmp/op2/s"); st_init(r, alias=a, verbose=FALSE); r }
dir.create("/private/tmp/op2/s", FALSE)
invisible(suppressMessages(st_opts(meta_format="json", versioning="content", retain_versions=Inf)))
