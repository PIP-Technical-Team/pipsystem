source("init.R")
testthat::with_mocked_bindings({
  clock <- "2026-12-23T00:00:01Z"
  old <- save1(1)
  st_opts(retain_versions=1)
  clock <- "2026-12-23T00:00:00.000000Z"
  new <- save1(2)
  cat("error",!is.null(new$error),"live",load1(v=NULL),"latest",load1(),"new retained",new$version_id %in% st_versions("x.rds",a)$version_id,"\n")
},.st_now_utc=function() clock,.package="stamp")
