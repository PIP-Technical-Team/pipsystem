# Read only. How fast does this computer read a stored price-adjusted file from
# the pipeline store? Reads the bytes of up to 3 files, for at most 40 seconds.
# Prints sizes and seconds only. From pipsystem: Rscript --vanilla read-speed.R
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
use_main_library()
invisible(pipfun::setup_working_release(
  release = "20261207", identity = "TEST", main_dir = pipeline_folder,
  verbose = FALSE))
invisible(utils::capture.output(
  asNamespace("pipdata")$.pd_register_pipeline_stores(
    pipeline_folder, only_missing = TRUE), type = "message"))
rows <- as.data.frame(stamp::st_catalog_query(alias = "pip_deflated"))
folder <- stamp::st_alias_get("pip_deflated")$root
files <- file.path(folder, basename(rows$path), basename(rows$path))
found <- file.exists(files[1:6])
cat("files listed:", nrow(rows), "| first 6 found:", sum(found), "\n")
start <- Sys.time()
for (f in head(files[1:6][found], 3L)) {
  if (difftime(Sys.time(), start, units = "secs") > 40) break
  size <- file.size(f)
  time <- system.time(readBin(f, "raw", n = size))[["elapsed"]]
  cat(sprintf("%.1f MB in %.1f s: %.1f MB per second\n",
              size / 1e6, time, size / 1e6 / time))
}
