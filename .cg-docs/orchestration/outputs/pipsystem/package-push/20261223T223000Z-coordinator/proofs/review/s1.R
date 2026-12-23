source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/setup.R")
m <- vapply(names(.PD_ESTIMATES), pd_estimate_method, "")
print(is.null(attr(pd_estimate_file,"srcref")))
cat(m, sep="\n")
