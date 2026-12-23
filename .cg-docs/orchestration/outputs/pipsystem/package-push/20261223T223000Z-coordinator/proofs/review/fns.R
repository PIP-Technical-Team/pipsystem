source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/use-library.R")
for (f in c("pipmd_check_input","pipmd_finite","pipmd_sorted","pipmd_mean","pipmd_median","pipmd_gini","pipmd_mld","pipmd_polarization","pipmd_quantile_shares","pipmd_poverty")) {cat("\n###",f,"\n"); print(get(f,asNamespace("pipster")))}
for (f in c("md_compute_poverty_stats","md_compute_fgt","calc_fgt","md_compute_watts","watt_computation","md_compute_polarization","md_compute_median","md_compute_lorenz","md_compute_cumulative_share","md_compute_mld","md_compute_gini")) {cat("\n###",f,"\n"); print(get(f,asNamespace("wbpip")))}
cat("\n### pip_write\n"); print(pipload::pip_write); print(pipload::pip_read)
