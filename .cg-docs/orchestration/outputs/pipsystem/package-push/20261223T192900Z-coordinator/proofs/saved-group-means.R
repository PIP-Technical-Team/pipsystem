# Read-only: how far is the saved mean of each synthetic grouped file from the
# gdm mean it was built from, before prices? Six surveys; means only.
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR=dirname(pf)); options(pipfun.main_dir=pf,width=150L)
use_main_library(); suppressPackageStartupMessages(library(data.table))
pipfun::setup_working_release(release="20261207", identity="TEST", main_dir=pf, verbose=FALSE); pipdata:::.pd_register_pipeline_stores(only_missing=TRUE)
inv<-as.data.table(pipload::pip_read("pip_release_inventory",alias="pip_inv",verbose=FALSE)); gdm<-as.data.table(pipload::pip_read("gdm",alias="aux",verbose=FALSE))
ids<-grep("^(GNB_1991|SLV_1989|DOM_1992|KEN_1992|MRT_1993|SWZ_1994).*GROUP$",inv$pip_id,value=TRUE)

r<-rbindlist(parallel::mclapply(ids,function(i){x<-as.data.table(pipload::pip_read(i,alias="pip_pc",verbose=FALSE)); x[,.(pip_id=i,mean=weighted.mean(welfare,weight),zero_share=sum(weight[welfare<=0])/sum(weight)),by=area]},mc.cores=3L)); p<-strsplit(r$pip_id,"_"); r[,`:=`(cc=sapply(p,`[`,1),y=as.integer(sapply(p,`[`,2)))]
g<-gdm[country_code%in%r$cc]; print(g[,.(country_code,survey_id,survey_year,reporting_level,survey_mean_lcu)][floor(survey_year)%in%c(r$y,r$y-1)]); print(r[,.(pip_id,area,monthly=mean*365/12,zero_share)])
