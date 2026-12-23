source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R"); use_main_library()
suppressMessages(pkgload::load_all("/Users/acastanedaa/temp/stamp-review/opus", quiet=TRUE, helpers=FALSE, export_all=TRUE))
new <- function(a) { r <- tempfile("st-", "/private/tmp/stamp-opus"); st_init(r, alias=a, verbose=FALSE); r }
req <- function(root, file, value=1L) list(schema=1L)
