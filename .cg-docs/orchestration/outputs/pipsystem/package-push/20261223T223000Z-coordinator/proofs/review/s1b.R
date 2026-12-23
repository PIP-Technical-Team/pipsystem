source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/setup.R")
f <- pd_estimate_file
e1 <- new.env(); options(keep.source=FALSE); sys.source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/pkg/R/pd_survey_estimates.R", e1, keep.source=FALSE)
g <- compiler::cmpfun(e1$pd_estimate_file)
stopifnot(is.null(attr(g,"srcref")))
print(identical(pd_hash_object(pd_canonical_function(f)), pd_hash_object(pd_canonical_function(g))))
# speed: 2500 files, 3 ppp, mean + poverty + deciles
n <- 2500; files <- data.table(pip_id=paste0("F",1:n), coverage="national", version_id_deflated="v")
t <- CJ(pip_id=files$pip_id, reporting_level=c("national","rural","urban"), ppp_year=c(2011L,2017L,2021L), decile=1:10)
t[, `:=`(country_code="AAA", surveyid_year=2020L, survey_acronym="S", welfare_type="income", module="GPWG", coverage="national", ppp_column=paste0("welfare_ppp_",ppp_year,"_01_01"), share=.1, version_id_deflated="v", method="m")]
print(system.time(x <- pd_estimate_invalid(t,"decile_shares","m",files,NULL))); print(nrow(x))
