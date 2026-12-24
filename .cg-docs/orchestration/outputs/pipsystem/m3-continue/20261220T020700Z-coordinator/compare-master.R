# Read only. Compare the shared master after the repair with the version
# saved before it. Prints counts and survey IDs only (no survey rows).
#
# From the pipsystem root:
#   Rscript --vanilla <this folder>/compare-master.R <version before>

before_version <- commandArgs(trailingOnly = TRUE)[1L]
stopifnot(!is.na(before_version))

source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
use_main_library()
invisible(pipfun::setup_working_release(
  release  = "20261207",
  identity = "TEST",
  main_dir = pipeline_folder,
  verbose  = FALSE
))
suppressMessages(library(data.table))

repaired <- c(
  "BGD_1983_HHES_v01_M_v01_A_GMD_GROUP",
  "BGD_1985_HHES_v01_M_v01_A_GMD_GROUP",
  "BGD_1988_HHES_v01_M_v01_A_GMD_GROUP",
  "COL_1980_ENH_v01_M_v01_A_GMD_GROUP",
  "COL_1988_ENH_v01_M_v01_A_GMD_GROUP",
  "COL_1989_ENH_v01_M_v01_A_GMD_GROUP",
  "COL_2024_GEIH_V01_M_V01_A_GMD_ALL",
  "COL_2024_GEIH_V01_M_V01_A_GMD_GPWG"
)

before <- as.data.table(pipload::load_pip_master_inventory(
  version = before_version,
  verbose = FALSE
))
after <- as.data.table(pipload::load_pip_master_inventory(verbose = FALSE))

cat("rows before:", nrow(before), " after:", nrow(after), "\n")
cat("same columns:", identical(names(before), names(after)), "\n")
cat("hash before:", stamp::st_hash_obj(before),
    " after:", stamp::st_hash_obj(after), "\n")

# Every entry other than the eight must be unchanged, in the same columns.
# Except one: each master save points every entry to the release list
# version it has just written (pipdata 97507a8 R/dependency_manifest.R:525,
# one value required at :430-433), so that column changes on all entries.
pointer <- "latest_release_version_id"
cat("release list pointer before:", unique(before[[pointer]]),
    " after:", unique(after[[pointer]]), "\n")
key_cols <- setdiff(names(before), pointer)
before   <- before[, ..key_cols]
others_before <- before[!survey_id %in% repaired]
others_after  <- after[!survey_id %in% repaired, ..key_cols]
setkeyv(others_before, c("survey_id", "module"))
setkeyv(others_after, c("survey_id", "module"))
cat("other entries before:", nrow(others_before),
    " after:", nrow(others_after),
    " identical:", isTRUE(all.equal(others_before, others_after,
                                    check.attributes = FALSE)), "\n")

pilot <- c("COL", "JPN", "BGD", "CHN")
cat("other pilot entries identical:", isTRUE(all.equal(
  others_before[country_code %in% pilot],
  others_after[country_code %in% pilot],
  check.attributes = FALSE
)), "\n")

# The eight entries: are the source fields now filled?
fixed <- after[survey_id %in% repaired, .(
  survey_id,
  module,
  has_version = !is.na(latest_version_id_dlw),
  has_hash    = !is.na(content_hash_dlw),
  has_size    = !is.na(size_bytes_data),
  has_date    = !is.na(created_at_data)
)]
print(fixed)
cat("entries still missing a source field:",
    fixed[!(has_version & has_hash), .N], "\n")

# Which columns changed on the eight (row order is the same before and after).
fixed_before <- before[survey_id %in% repaired]
fixed_after  <- after[survey_id %in% repaired, ..key_cols]
changed <- key_cols[vapply(key_cols, function(col) {
  !identical(fixed_before[[col]], fixed_after[[col]])
}, logical(1L))]
cat("columns changed on the eight:", changed, "\n")
