source("init.R")
local({
  t <- "2026-12-23T00:00:00.000000Z"
  testthat::local_mocked_bindings(.st_now_utc=function() t, .package="stamp")
  st_batch_start(a)
  save1(1,"x5.rds")
  if (length(commandArgs(TRUE))) t <- "2026-12-22T23:59:59.000000Z"
  save1(2,"x5.rds")
  n <- st_batch_finish()
  cat("added",n,"live",load1("x5.rds",NULL),"latest",load1("x5.rds"),
      "catalog",load1("x5.rds",st_catalog_query(a)$version_id),"\n")
})
