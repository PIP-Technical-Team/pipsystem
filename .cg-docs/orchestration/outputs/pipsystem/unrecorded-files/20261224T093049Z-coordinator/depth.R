# Read-only, catalogs only. A copied folder can steal saves only when one recorded place is the end of a longer one,
# or when a recorded place lies in a subfolder of the store. Totals per store.
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf); use_main_library()
pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp", quiet = TRUE)
pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
for (a in sort(st_alias_list()$alias)) {
  cat0 <- tryCatch(.st_catalog_read(alias = a), error = function(e) NULL); if (is.null(cat0)) { cat("DEPTH", a, "no catalog\n"); next }
  root <- tolower(basename(.st_alias_get(a)$root))
  p <- tolower(gsub("\\\\", "/", cat0$artifacts$path))
  rel <- sub(paste0("^.*/", root, "/"), "", p)   # last folder named like the root
  # the recorded path ends <file> or <file>/<file>; drop the storage folder when doubled
  cat(sprintf("DEPTH %-13s files %5d | in a subfolder %4d | same place twice %d | place is the end of another %d | rows whose id is not the portable one %d\n",
    a, length(p), sum(grepl("/", rel)), sum(duplicated(rel)),
    sum(vapply(which(grepl("/", rel)), function(i) any(endsWith(rel[i], paste0("/", rel[-i]))), NA)),
    sum(vapply(rel, secretbase::siphash13, "") != cat0$artifacts$artifact_id)))
}
