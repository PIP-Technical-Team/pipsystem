source("pre.R"); library(testthat)
ex <- parse("/Users/acastanedaa/temp/stamp-review/opus/tests/testthat/test-portable-records.R")
for (e in ex) if (is.call(e) && identical(e[[1]], as.name("<-"))) eval(e, asNamespace("stamp") |> (\(n) globalenv())())
suppressMessages(st_opts(meta_format="json", versioning="content", retain_versions=Inf, store_file_hash=TRUE))
