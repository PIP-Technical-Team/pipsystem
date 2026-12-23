source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/setup.R")
src(paste0(P,"test-pd-release-record.R"))
root <- "/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/store"
reg <- getFromNamespace(".stamp_aliases","stamp")
for (a in c("aux","pip_pc","pip_tm","pip_meta","pip_deflated","pip_inv","piplog")) { if (exists(a,envir=reg,inherits=FALSE)) rm(list=a,envir=reg); stamp::st_init(file.path(root,a), alias=a, verbose=FALSE) }
rd <- function(n) as.data.table(pipload::pip_read(paste0("estimate_",n), alias="pip_inv", verbose=FALSE))
test_that("x", { local_github()
if (Sys.getenv("STEP")=="base") {
  write_aux(); set.seed(3)
  mk <- function(id, area) { x <- write_processed(id, 1, 1); d <- data.table(welfare_ppp_2021_01_02=rlnorm(300,2), weight=runif(300)); d[, welfare_ppp_2017_01_02:=welfare_ppp_2021_01_02/1.2]; setattr(d,"pop_data_level", if (area) "area" else "national"); if (area) d[, area:=sample(c("rural","urban"),300,TRUE)]
    v <- write_one(d,id,"pip_deflated"); x[, `:=`(version_id_deflated=v$version_id, content_hash_deflated=v$content_hash)]; x }
  master <- rbind(mk("COL_2020_GEIH_INC_GPWG",TRUE), mk("BOL_2020_EH_CON_GPWG",FALSE))
  pd_survey_estimates(master=master, verbose=FALSE); r <- pd_release_record(master=master, verbose=FALSE); rc <- pd_release_record("COL", master, verbose=FALSE)
  saveRDS(list(master=master, all=r$version_id, col=rc$version_id, t=lapply(setNames(nm=names(.PD_ESTIMATES)), rd)), file.path(root,"s.rds"))
} else { s <- readRDS(file.path(root,"s.rds")); m <- s$master
  for (n in names(s$t)) { a <- pd_release_read(n,"estimate",s$all); stopifnot(isTRUE(all.equal(a[order(pip_id,reporting_level,ppp_column)], s$t[[n]][order(pip_id,reporting_level,ppp_column)], check.attributes=FALSE))); b <- pd_release_read(n,"estimate",s$col); stopifnot(unique(b$pip_id)==m$pip_id[1], nrow(b)==nrow(s$t[[n]][pip_id==m$pip_id[1]])) }
  cat("old records read back OK\n")
  cat(conditionMessage(tryCatch(pd_release_record(master=m,verbose=FALSE), error=identity)), "\n")
  r <- pd_survey_estimates(countries="COL", master=m, workers=3L, verbose=FALSE); print(table(r$files$status))
  cat("record COL:", is.list(pd_release_record("COL",m,verbose=FALSE)), "\n"); cat("record all:", inherits(tryCatch(pd_release_record(master=m,verbose=FALSE), error=identity),"error"), "\n")
  print(rd("mean")[, .(pip_id, coverage, reporting_level, mean)])
  r <- pd_survey_estimates(master=m, verbose=FALSE); print(r$files[, .N, by=.(pip_id,status)])
  for (n in names(s$t)) { a <- rd(n)[, !c("coverage","method")]; b <- s$t[[n]][, !"method"]; setcolorder(b, names(a)); print(c(n, all.equal(a,b,tolerance=0,check.attributes=FALSE))) }
  cat("record all now:", nrow(pd_release_record(master=m,verbose=FALSE)$files_without_estimates), "missing\n")
  # every worker dies after a method change: what does the record say?
  local_mocked_bindings(pd_estimate_file=function(...) tools::pskill(Sys.getpid(),9))
  r <- suppressWarnings(pd_survey_estimates(master=m, workers=2L, verbose=FALSE)); print(table(r$files$status, r$files$message)); x <- pd_release_record(master=m,verbose=FALSE); cat("record saved with", nrow(x$files_without_estimates), "of 14 estimates missing\n")
}})
