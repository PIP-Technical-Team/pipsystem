source("init.R")
local({
 now=Sys.time()
 testthat::local_mocked_bindings(.st_now_utc=function() format(clock,"%Y-%m-%dT%H:%M:%OS6Z",tz="UTC"),.package="stamp")
 clock=now-3*86400
 old=save1(1)
 clock=now-2*86400
 save1(2)
 clock=now
 save1(3)
 d=st_prune_versions("x.rds",policy=list(days=1),alias=a,dry_run=FALSE)
 cat("pruned",nrow(d),"left",vers(),"latest",load1(),"\n")
 clock=now+2*86400
 save1(4)
 clock=now
 save1(5)
 cat("clock offset in hours",round(as.numeric(difftime(.st_parse_utc_times(st_versions("x.rds",a)$created_at[1]),now,units="hours"))),"\n")
})
