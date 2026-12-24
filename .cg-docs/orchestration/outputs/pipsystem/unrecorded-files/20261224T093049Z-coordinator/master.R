source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf); use_main_library()
library(data.table)
pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
for (x in list(c("pip_master_inventory.qs2", "pip_master"), c("pip_release_inventory.qs2", "pip_inv"))) {
  m <- tryCatch(as.data.table(stamp::st_load(x[1], alias = x[2], verbose = FALSE)), error = function(e) {cat("ERR", x, conditionMessage(e), "\n"); NULL})
  if (is.null(m)) next
  cat("\nMASTER", x, nrow(m), "\n")
  k <- m[grepl("^COL_20(0[2-58-9]|1[0-9]|20)_.*_ALL$", pip_id)]
  cols <- intersect(c("pip_id","release","deflated","version_id_data","content_hash_data","version_id_metadata","version_id_deflated","content_hash_deflated"), names(k))
  options(width = 250); print(k[, ..cols])
  k <- m[grepl("_ALL$", pip_id)]; cat("ALL rows", nrow(k), "\n"); if ("deflated" %in% names(k)) print(k[, .N, by = .(substr(pip_id,1,3), deflated)])
}
