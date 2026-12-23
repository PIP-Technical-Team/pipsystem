# Is the newest version chosen worse on the branch than on GitHub (63eb100)?
# Rscript order-compare.R <package folder>; made-up data in a temporary folder.
source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
folder <- commandArgs(TRUE)[1L]
suppressMessages(pkgload::load_all(folder, quiet = TRUE))
has_batch <- exists("st_batch_start", asNamespace("stamp"))
clocks <- list(
  normal = sprintf("2026-12-23T00:00:%02d.000000Z", 1:4),
  equal = rep("2026-12-23T00:00:01.000000Z", 4),
  back = sprintf("2026-12-23T00:00:%02d.000000Z", c(1, 5, 9, 3)),
  whole = c("2026-12-23T00:00:01Z", sprintf("2026-12-23T00:00:01.%d00000Z", 5:7))
)
for (kind in names(clocks)) for (way in c("ordinary", if (has_batch) c("batch", "batch, notes reversed"))) {
  st_opts_reset()
  alias <- paste0("a", sample(1e8, 1))
  suppressWarnings(st_init(tempfile("order-"), alias = alias, verbose = FALSE))
  now <- NULL
  testthat::with_mocked_bindings({
    batch <- way != "ordinary"
    if (batch) st_batch_start(alias)
    for (i in 1:4) { now <- clocks[[kind]][i]; st_save(i, "x.rds", alias = alias, verbose = FALSE) }
    if (way == "batch") st_batch_finish()
    if (way == "batch, notes reversed") st_batch_finish(rev(st_batch_take()))
  }, .st_now_utc = function() now, .package = "stamp")
  got <- st_load_version("x.rds", st_latest("x.rds", alias = alias), alias = alias, verbose = FALSE)
  cat("query",st_load_version("x.rds",st_catalog_query(alias)$version_id,alias=alias,verbose=FALSE)," ")
  cat(sprintf("%-7s %-22s live 4 latest %d\n", kind, way, got))
}
