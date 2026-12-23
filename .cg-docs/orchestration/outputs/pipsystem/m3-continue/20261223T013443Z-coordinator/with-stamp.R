# Run another script with a chosen stamp, before the release library is used.
# Usage: Rscript --vanilla with-stamp.R <library with stamp> <script> [arguments]
source("tools/release-run/main-library.R")
use_main_library()
arguments <- commandArgs(trailingOnly = TRUE)
invisible(loadNamespace("stamp", lib.loc = c(arguments[[1L]], .libPaths())))
message("stamp in use: ", utils::packageDescription("stamp")$RemoteSha)
rest <- arguments[-(1:2)]
commandArgs <- function(trailingOnly = FALSE) rest
source(arguments[[2L]], echo = FALSE)
