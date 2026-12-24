# Read only. List the pilot master rows that lack their source version or
# content hash, by survey ID only (no survey rows). Saves the master
# snapshot hash so the after-run comparison uses the same starting point.
release  <- "20261207"
identity <- "TEST"
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
use_main_library()
invisible(pipfun::setup_working_release(
  release = release, identity = identity,
  main_dir = pipeline_folder, verbose = FALSE
))
suppressMessages(library(data.table))
pilot <- c("COL", "JPN", "BGD", "CHN")
master <- as.data.table(pipload::load_pip_master_inventory(verbose = FALSE))
cat("master rows:", nrow(master), " hash:", stamp::st_hash_obj(master), "\n")
rows <- master[country_code %in% pilot]
cat("pilot rows:", nrow(rows), "\n")
missing <- rows[
  is.na(latest_version_id_dlw) | is.na(content_hash_dlw),
  .(survey_id, pip_id, country_code, module,
    has_size = !is.na(size_bytes_data), has_date = !is.na(created_at_data))
]
print(missing)
cat("column classes:\n")
print(vapply(
  master[, .(size_bytes_data, created_at_data, latest_version_id_dlw,
             content_hash_dlw, Checksum_dlw, path_dlw, pipeline_version_dlw)],
  function(x) paste(class(x), collapse = "/"), character(1L)
))
