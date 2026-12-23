source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/setup.R")
src(paste0(P,"test-pd-release-record.R"))
test_that("idempotent, workers, random damage", {
  local_record_stores(); local_github(); 
  set.seed(1)
  ctry <- as.vector(outer(LETTERS[1:8], LETTERS[1:3], function(a,b) paste0("A",a,b)))
  pfw <- data.table(country_code=ctry, surveyid_year=2020L, survey_acronym="S", welfare_type=rep(c("income","consumption"),12),
     survey_coverage=rep(c("national","national","urban"),8), inpovcal=1L)
  for (m in c("cpi","ppp","pop")) write_one(data.table(x=1), m, "aux")
  write_one(pfw,"pfw","aux",metadata=list(gh=PFW_GH))
  one <- function(i, k=1) { id <- paste(ctry[i],2020,"S",if (i%%2) "INC" else "CON","GPWG",sep="_")
    d <- data.table(welfare_ppp_2021_01_02=round(rlnorm(40,2),3)*k, weight=runif(40)); d[, welfare_ppp_2017_01_02:=welfare_ppp_2021_01_02/1.3]
    setattr(d,"pop_data_level","national"); if (i%%3==0) {d[, area:=rep(c("rural","urban"),20)]; setattr(d,"pop_data_level","area")}
    v <- write_one(d,id,"pip_deflated")
    data.table(pip_id=id, version_id_data="d", content_hash_data="d", version_id_metadata="m", content_hash_metadata="m", version_id_deflated=v$version_id, content_hash_deflated=v$content_hash)}
  master <- rbindlist(lapply(seq_along(ctry), one))
  a <- pd_survey_estimates(master=master, workers=1L, verbose=FALSE)
  h <- function() sapply(names(.PD_ESTIMATES), function(n) stamp::st_versions(paste0("estimate_",n,".qs2"),alias="pip_inv")$content_hash[1])
  truth <- h(); T0 <- lapply(names(.PD_ESTIMATES), function(n) copy(as.data.table(pipload::pip_read(paste0('estimate_',n),alias='pip_inv',verbose=FALSE)))); names(T0) <- names(.PD_ESTIMATES)
  b <- pd_survey_estimates(master=master, workers=1L, verbose=FALSE)
  expect_identical(a$tables, b$tables); expect_true(all(b$files$status=="current"))
  r1 <- pd_release_record(master=master, verbose=FALSE); r2 <- pd_release_record(master=master, verbose=FALSE)
  expect_true(r2$skipped); expect_identical(nrow(r1$files_without_estimates),0L)
  # random damage; then partial run by countries, then all: must equal truth
  for (it in 1:25) { ops <- c()
    for (n in sample(names(.PD_ESTIMATES),3)) {
      t <- copy(as.data.table(pipload::pip_read(paste0("estimate_",n),alias="pip_inv",verbose=FALSE)))
      k <- sample(nrow(t), sample(1:5,1)); op <- sample(2:6,1); ops <- c(ops, n, op)
      t <- switch(op, t[-k], rbind(t,t[k]), t[k, method:="x"], t[k, coverage:=NA], t[k, version_id_deflated:="z"], t[k, reporting_level:="rural"])
      write_one(t, paste0("estimate_",n), "pip_inv")
    }
    rec <- tryCatch({pd_release_record(master=master,verbose=FALSE)}, error=function(e) e)
    cs <- sample(ctry,10)
    pd_survey_estimates(countries=cs, master=master, workers=4L, save_every=3L, verbose=FALSE)
    expect_no_error(pd_release_record(cs, master, verbose=FALSE))
    pd_survey_estimates(master=master, workers=4L, save_every=7L, verbose=FALSE)
    if (!identical(h(),truth)) {cat("DIFF it",it,"last ops",ops,"\n"); for (n in names(T0)[h()!=truth]) {z <- as.data.table(pipload::pip_read(paste0("estimate_",n),alias="pip_inv",verbose=FALSE)); cat(n, "\n"); print(all.equal(z,T0[[n]])); print(fsetdiff(z,T0[[n]])); print(fsetdiff(T0[[n]],z))}; stop("x")}
    expect_identical(h(), truth)
    q <- pd_release_record(master=master, verbose=FALSE); expect_identical(nrow(q$files_without_estimates),0L)
    if (!inherits(rec,"error") && nrow(rec$files_without_estimates)==0) cat("record accepted damage it",it,"\n")
  }
})
