# Read-only, counts only. The first count (row-order.R) set the end of the
# rebuilt rows at the last step back, so it had to find none after it. Here the
# end is the last row saved before the date in the name of the backup file.
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf)
use_main_library(); suppressPackageStartupMessages(library(data.table))
pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
for (a in unique(stamp::st_alias_list()$alias)) {
  v <- as.data.table(stamp:::.st_catalog_read(alias = a)$versions)[, row := .I]; if (!nrow(v)) next
  v[, time := as.POSIXct(created_at, format = "%Y-%m-%dT%H:%M:%OSZ", tz = "UTC")]
  b <- list.files(dirname(as.character(stamp:::.st_catalog_path(a))), pattern = "corrupt-")
  made <- if (length(b)) as.POSIXct(sub(".*corrupt-", "", b[1L]), format = "%Y%m%d-%H%M%S", tz = "America/New_York")
  end <- if (length(b)) max(v[time < made]$row) else 0L
  before_after <- if (length(b)) sum(v[row <= end]$time >= made) else 0L
  setorder(v, artifact_id, row); v[, gap := as.numeric(time) - shift(as.numeric(time)), by = artifact_id]
  old <- v[row <= end & !is.na(gap)]
  late <- v[row > end & !is.na(gap)]
  cat(sprintf("STORE %-12s backup=%s end row=%d later rows inside=%d | rebuilt pairs=%d back=%d | later pairs=%d back=%d smallest gap=%.2f\n",
    a, if (length(b)) "yes" else "no", end, before_after, nrow(old), sum(old$gap < 0), nrow(late), sum(late$gap < 0), if (nrow(late)) min(late$gap) else NA))
}
