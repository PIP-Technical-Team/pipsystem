# Read-only, counts only: PPP years in the saved files and in the poverty table.
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR=dirname(pf)); options(pipfun.main_dir=pf,width=150L)
use_main_library(); suppressPackageStartupMessages(library(data.table))
pipfun::setup_working_release(release="20261207", identity="TEST", main_dir=pf, verbose=FALSE)
rd <- function(n,a) as.data.table(pipload::pip_read(n, alias=a, verbose=FALSE))
m <- rd("estimate_mean","pip_inv"); p <- rd("estimate_poverty","pip_inv"); pfw <- rd("pfw","aux")[inpovcal==1]
cat("PPP years, mean:", sort(unique(m$ppp_year)), " poverty:", sort(unique(p$ppp_year)), "\n")
k <- c("pip_id","reporting_level","ppp_column")
cat("rows of mean without poverty:", nrow(m[!unique(p[,..k]), on=k]), "of", nrow(m), "\n")
pop <- rd("pop","aux"); cat("pop columns:", names(pop), "\n")
ppp <- rd("ppp","aux"); cat("ppp columns:", names(ppp), "\n")
d <- ppp[ppp_default_by_year %in% TRUE & ppp_year != 2005]
lv <- intersect(c("reporting_level","ppp_data_level"), names(d))
cat("default PPP versions per country, year and level, more than one:", nrow(d[, .N, by=c("country_code","ppp_year",lv)][N>1]), "\n")
s <- pfw[, .(cc=toupper(country_code), y=surveyid_year, a=toupper(survey_acronym), w=welfare_type)]
cat("PFW rows that repeat country, year, acronym and welfare type:", sum(duplicated(s)), "\n")
cat("surveys with 2 welfare types:", nrow(s[, .N, by=.(cc,y,a)][N>1]), " alternative rows per survey other than 1:", nrow(pfw[, .(alt=sum(is_alt_welf %in% TRUE), n=.N), by=.(country_code,surveyid_year,survey_acronym)][n>1 & alt!=1]), "\n")
cat("coverage values:", sort(unique(tolower(pfw$survey_coverage))), " missing:", sum(is.na(pfw$survey_coverage)), "\n")
