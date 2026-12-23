# From this folder run TMPDIR=$PWD PKG=pub Rscript --no-init-file compare.R
# and TMPDIR=$PWD PKG=astra10 Rscript --no-init-file compare.R
source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
pkg <- Sys.getenv("PKG", "astra10")
suppressMessages(pkgload::load_all(file.path("/Users/acastanedaa/temp/stamp-review", pkg)))
st_opts_reset()
st_init(tempfile(), verbose = FALSE)
rows <- function(path) tryCatch(nrow(st_plan_rebuild(path)), error = function(e) {
  message <- gsub("[[:space:]]+", " ", conditionMessage(e))
  if (grepl("not under alias root", message)) return("outside root")
  if (grepl("finish.*failed", message)) return("finish failed")
  message
})
leaf <- st_save(1, "leaf.rds", verbose = FALSE)
outside <- tempfile(fileext = ".rds")
saveRDS(1, outside)
cat(pkg, "leaf", rows(leaf$path), "never", rows("never.rds"), "outside", rows(outside), "\n")
st_init(tempfile(), alias = "B", verbose = FALSE)
p <- st_save(1, "p.rds", alias = "B", verbose = FALSE)
k <- st_save(10, "k.rds", alias = "B", verbose = FALSE,
  parents = list(list(path = p$path, version_id = p$version_id)))
cat("default A", rows(p$path), "explicit B", nrow(st_children(p$path, alias = "B")), "\n")
if (pkg == "astra10") {
  st_batch_start("B")
  st_save(2, "p.rds", alias = "B", verbose = FALSE)
  testthat::with_mocked_bindings({
    tryCatch(st_batch_finish(), error = function(e) cat(conditionMessage(e), "\n"))
  }, .st_catalog_write = function(...) stop("offline"), .package = "stamp")
  cat("failed B, default A", rows(p$path), "\n")
  st_switch("B")
  cat("failed B, default B", rows(p$path), "\n")
  st_batch_finish()
} else st_switch("B")
cat("default B", rows(p$path), "\n")
