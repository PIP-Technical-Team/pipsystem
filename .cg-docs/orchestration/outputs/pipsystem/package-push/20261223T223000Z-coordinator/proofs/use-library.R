# Libraries for the pipdata repair: the repaired stamp first, then the main
# library (read only), as tools/release-run/main-library.R gives it.
source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
.libPaths(c("/Users/acastanedaa/temp/pip-runs/pipdata-repair/library", .libPaths()))
stopifnot(startsWith(packageDescription("stamp")$RemoteSha, "71a137b"))
