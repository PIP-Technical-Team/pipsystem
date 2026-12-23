source("init.R")
local({
  now=Sys.time()
  testthat::local_mocked_bindings(.st_now_utc=function() format(clock,"%Y-%m-%dT%H:%M:%OS6Z",tz="UTC"),.package="stamp")
  for (i in 1:3) {
    clock=now+c(600,-300,0)[i]
    r=save1(i)
    if(i==2) middle=r$version_id
  }
  d=st_prune_versions("x.rds",policy=list(n=1,days=1/1440),alias=a,dry_run=TRUE)
  t2=st_versions("x.rds",a)$created_at[2]
  cat("second save clock -300s, recorded",round(as.numeric(difftime(.st_parse_utc_times(t2),now,units="secs"))),"s, selected for pruning",middle %in% d$version_id,"\n")
})
