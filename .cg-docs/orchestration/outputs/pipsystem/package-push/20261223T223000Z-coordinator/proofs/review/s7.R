source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/setup.R")
src(paste0(P,"test-pd-survey-estimates.R"))
test_that("a whole price year or area missing from a saved table", { local_estimate_stores()
  m <- write_adjusted(CHN, c(1,3,8,10), c(1,1,2,1), c("rural","rural","urban","urban"))
  pd_survey_estimates(master=m, estimates="mean", verbose=FALSE); ok <- read_estimate("mean")
  for (bad in list(ok[ppp_year!=2017], ok[reporting_level!="rural"], ok[reporting_level=="national"])) { pipload::pip_write(bad,"estimate_mean",alias="pip_inv",verbose=FALSE)
    r <- pd_survey_estimates(master=m, estimates="mean", verbose=FALSE); cat(nrow(ok),"rows expected,",nrow(bad),"saved ->", r$files$status, "\n") } ; expect_true(TRUE)})
for (f in c("test-pd-survey-estimates.R","test-pd-release-record.R","test-save-failures.R","test-pd-failed-clean.R","test-pd-cpfw-merge.R","test-pd-aux-attr.R","test-pd-group-synth.R","test-adjust-population.R")) { x <- as.data.frame(test_file(paste0(P,f), reporter="silent")); cat(f, "failed", sum(x$failed), "errors", sum(x$error), "of", sum(x$nb), "\n") }
