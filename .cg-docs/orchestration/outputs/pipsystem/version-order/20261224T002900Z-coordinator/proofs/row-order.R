# Read-only, counts only, 13 stores of the test release. Three questions:
# 1. Were the rows that are out of order written by pipdata's
#    data-raw/rebuild_stamp_catalog.R? It lists version folders by name, so
#    its rows are in the order of version_id inside each file.
# 2. After those rows, is a later row ever older by the clock (a clock that
#    stepped back)?
# 3. How close in time are two saves of one file? A clock must step back by
#    more than that to give a wrong newest version.
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
use_main_library()
suppressPackageStartupMessages(library(data.table))
pipfun::setup_working_release(release = "20261207", identity = "TEST",
  main_dir = pipeline_folder, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)

one <- function(alias) {
  catalog <- stamp:::.st_catalog_read(alias = alias)
  v <- as.data.table(catalog$versions)[, row := .I]
  if (!nrow(v)) return(sprintf("%s: empty", alias))
  v[, time := as.numeric(as.POSIXct(as.character(created_at),
    format = "%Y-%m-%dT%H:%M:%OSZ", tz = "UTC"))]
  setorder(v, artifact_id, row)
  v[, gap := time - shift(time), by = artifact_id]
  v[, id_up := version_id > shift(version_id), by = artifact_id]
  # Rows of one file next to each other: a mark of the rebuild script.
  v[, beside := row - shift(row) == 1L, by = artifact_id]
  back <- v[gap < 0]
  last_back <- if (nrow(back)) max(back$row) else 0L
  early <- v[row <= last_back & !is.na(gap)]
  late <- v[row > last_back & !is.na(gap)]
  folder <- dirname(as.character(stamp:::.st_catalog_path(alias)))
  backups <- list.files(folder, pattern = "corrupt-")
  sprintf(paste0(
    "%-10s rows=%d files=%d steps back=%d last at row=%d | up to there: ",
    "pairs=%d beside=%d id order=%d | after: pairs=%d back=%d equal=%d ",
    "smallest gap=%.2fs under 5s=%d | catalog backups=%s"),
    alias, nrow(v), uniqueN(v$artifact_id), nrow(back), last_back,
    nrow(early), sum(early$beside), sum(early$id_up),
    nrow(late), sum(late$gap < 0), sum(late$gap == 0),
    if (nrow(late)) min(late$gap) else NA, sum(late$gap < 5),
    paste(backups, collapse = ","))
}
res <- parallel::mclapply(unique(stamp::st_alias_list()$alias), function(a)
  tryCatch(one(a), error = function(e) paste(a, "ERROR", conditionMessage(e))),
  mc.cores = 4L)
cat(unlist(res), sep = "\n")
cat("stamp", as.character(packageVersion("stamp")),
    packageDescription("stamp")$RemoteSha, "\n")
