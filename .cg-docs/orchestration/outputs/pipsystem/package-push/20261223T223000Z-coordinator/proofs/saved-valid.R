# Read-only, counts only: does the new validity check accept the tables saved
# on December 23, and does any survey have an area as its PFW coverage?
source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/use-library.R")
setwd("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem")
source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR=dirname(pf)); options(pipfun.main_dir=pf,width=150L)
suppressMessages(pkgload::load_all("/Users/acastanedaa/Developer/pip-backend-v2/pipdata", quiet=TRUE))
library(data.table)
pipfun::setup_working_release(release="20261207", identity="TEST", main_dir=pf, verbose=FALSE)
.pd_register_pipeline_stores(only_missing=TRUE)
master <- pipload::load_pip_master_inventory(verbose=FALSE)
files <- pd_estimate_files(master, NULL)
cat("files:", nrow(files), " coverage:", paste(names(table(files$coverage)), table(files$coverage)), "\n")
r <- parallel::mclapply(names(.PD_ESTIMATES), function(n) {
  t0 <- Sys.time(); s <- pd_estimate_latest(n); t <- s$table; t1 <- Sys.time()
  today <- pd_estimate_invalid(t, n, pd_estimate_method(n), files, NULL)
  t$coverage <- files$coverage[match(t$pip_id, files$pip_id)]
  as_saved <- pd_estimate_invalid(t, n, t$method[1], files, NULL)
  keys <- c("pip_id","reporting_level","ppp_column", intersect(c("decile","poverty_line"), names(t)))
  paste(n, "| files", uniqueN(t$pip_id), "| invalid with today's method:", paste(today[, .N, by=reason][, paste(reason, N)], collapse=", "),
        "| invalid with its own method and coverage:", nrow(as_saved), "| repeated keys:", sum(duplicated(t[, ..keys])),
        "| check seconds:", round(as.numeric(Sys.time()-t1, units="secs")/2,1))
}, mc.cores=4L)
cat(unlist(r), sep="\n")
