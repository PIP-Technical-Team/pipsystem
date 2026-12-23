# Read-only. Which review findings touched the saved test release? Counts only.
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR=dirname(pf)); options(pipfun.main_dir=pf,width=150L)
use_main_library(); suppressPackageStartupMessages(library(data.table))
pipfun::setup_working_release(release="20261207", identity="TEST", main_dir=pf, verbose=FALSE)
rd <- function(n,a) as.data.table(pipload::pip_read(n, alias=a, verbose=FALSE))
nm <- c("mean","median","gini","mld","polarization","decile_shares","poverty")
t <- setNames(parallel::mclapply(nm, function(n) rd(paste0("estimate_",n),"pip_inv"), mc.cores=4L), nm)
pfw <- rd("pfw","aux")[inpovcal==1]; inv <- rd("pip_release_inventory","pip_inv")
cat("F3 methods per table:", sapply(t,function(x) uniqueN(x$method)), "\n")
p<-t$poverty; cat("F3 sets of lines per PPP year:"); print(p[,.(k=paste(sort(poverty_line),collapse="|")),by=.(pip_id,reporting_level,ppp_column,ppp_year)][,.(sets=uniqueN(k),N=.N),by=ppp_year])
cat("F2 files per table:", sapply(t,function(x) uniqueN(x$pip_id)), "\n")
m<-t$mean; cat("F8 files with 2+ columns for one PPP year:", m[,.N,by=.(pip_id,reporting_level,ppp_year)][N>1,uniqueN(pip_id)], "\n")
cat("F5/F3 estimates not on the listed deflated version:", sum(!(m$version_id_deflated==inv$version_id_deflated[match(m$pip_id,inv$pip_id)]) %in% TRUE), "\n")
k<-c("country_code","surveyid_year","survey_acronym","welfare_type")
cat("F11 surveys with 2+ modules in the estimates:\n"); print(unique(m[,c(k,"module"),with=FALSE])[,.(mods=paste(sort(module),collapse="+")),by=k][grepl("+",mods,fixed=TRUE),.N,by=mods])
pfw[,`:=`(cc=toupper(country_code))]
cov<-pfw[,.(country_code=cc,surveyid_year=as.integer(surveyid_year),survey_acronym=toupper(survey_acronym),welfare_type=tolower(welfare_type),cov=tolower(survey_coverage))]
z<-merge(unique(m[,c(k,"pip_id","reporting_level"),with=FALSE])[,`:=`(country_code=toupper(country_code),survey_acronym=toupper(survey_acronym),welfare_type=tolower(welfare_type))],cov,by=k)
cat("F4 one-area surveys with a national row, or the reverse:", z[,.(bad=(cov[1]!="national" & "national"%in%reporting_level)|(cov[1]=="national" & !"national"%in%reporting_level)),by=pip_id][,sum(bad)], "of", uniqueN(z$pip_id),"\n")
f<-intersect(c("survey_year","reporting_year","survey_coverage","cpi_domain","ppp_domain","gdp_domain","pce_domain","pop_domain","cpi_domain_var","ppp_domain_var","pop_domain_var","use_imputed","use_microdata","use_bin","use_groupdata","reporting_level"),names(pfw))
pr<-pfw[,if(.N==2L) .(alt_first=isTRUE(as.logical(is_alt_welf[1])), diff=paste(f[vapply(.SD,uniqueN,1L)>1L],collapse=",")),by=.(cc,surveyid_year,survey_acronym),.SDcols=f]
cat("F1 surveys with two welfare types, by order and by PFW fields that differ in the pair:\n"); print(pr[,.N,by=.(alt_first,diff)])
cat("F12 PPP years in files:", sort(unique(m$ppp_year)), " in poverty:", sort(unique(p$ppp_year)),"\n")
