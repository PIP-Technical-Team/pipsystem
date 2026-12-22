# Rebuild plan step 2 check. Read only; aggregate counts only, no values.
# For each of the 4 COL raw downloads: the latest version in the downloads
# store must pass the strict check. Then compare the old and the current
# source version of each survey (the December 18 NOT RUN comparison).
# From pipsystem: Rscript --vanilla <this folder>/compare-4.R
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
use_main_library()
suppressMessages(library(data.table))
root <- read_pip_main(".")
dlw <- fs::path_abs(file.path(root, "dlw_repository/dlw_data"))
stamp:::.st_alias_register("dlw_data", dlw, ".stamp", fs::path(dlw, ".stamp"))

pairs <- data.table(
  year = c("2021", "2022"),
  old = c("COL_2021_GEIH_V01_M_V04_A_GMD_GPWG",
          "COL_2022_GEIH_V01_M_V02_A_GMD_GPWG"),
  current = c("COL_2021_GEIH_V02_M_V01_A_GMD_GPWG",
              "COL_2022_GEIH_V01_M_V03_A_GMD_GPWG")
)

# The latest version, read from its own folder, checked against its record.
read_latest <- function(id) {
  file <- paste0(tolower(id), ".qs2")
  version <- stamp::st_latest(file, alias = "dlw_data")
  folder <- stamp:::.st_version_dir(file, version, alias = "dlw_data")
  data <- qs2::qs_read(file.path(folder, "artifact"), validate_checksum = TRUE)
  meta <- stamp::st_read_sidecar(file, alias = "dlw_data", version_id = version)
  strict <- identical(stamp::st_hash_obj(data), meta$content_hash)
  cat(sprintf("%s version=%s created=%s strict=%s\n", id, version,
              substr(meta$created_at, 1L, 19L), strict))
  stopifnot(strict)
  return(as.data.table(data))
}

for (i in seq_len(nrow(pairs))) {
  before <- read_latest(pairs$old[i])
  after <- read_latest(pairs$current[i])
  fields <- intersect(names(before), names(after))
  equal <- vapply(fields, function(name) {
    identical(before[[name]], after[[name]])
  }, logical(1L))
  print(c(year = as.integer(pairs$year[i]),
          rows_old = nrow(before), rows_current = nrow(after),
          same_fields = setequal(names(before), names(after)),
          shared_fields = length(fields), identical_fields = sum(equal)))
  cat("differing fields:", paste(fields[!equal], collapse = " "), "\n")
}
