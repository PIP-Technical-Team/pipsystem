# Rebuild plan step 1, second probe. Read only; counts and IDs only.
# For the 21 formatted files: any row in the release validation list, and
# whether the DLW listing still offers their source version.
# From pipsystem: Rscript --vanilla <this folder>/probe-validation.R <scope-21.csv>
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
use_main_library()
suppressMessages(library(data.table))
root <- read_pip_main(".")
test <- "20261207_TEST"
read_saved <- function(folder, name) {
  file <- paste0(name, ".qs2")
  return(as.data.table(qs2::qs_read(file.path(root, folder, file, file))))
}
failing <- fread(commandArgs(trailingOnly = TRUE)[1L])
stopifnot(nrow(failing) == 21L)
ids <- toupper(failing$survey_id)

validation <- read_saved(file.path("dlw_repository/dlw_metadata", test),
                         "gmd_valid_inv")
validation[, ID := toupper(survey_id)]
cat("validation rows:", nrow(validation), " countries:",
    uniqueN(validation$country_code), "\n")
print(validation[ID %in% ids, .N, by = .(status, data_available)])
cat("of the 21 with any validation row:", sum(ids %in% validation$ID), "\n")
cat("validated countries among the 16:",
    paste(intersect(unique(failing$country), unique(validation$country_code)),
          collapse = " "), "\n")

available <- read_saved("dlw_repository/dlw_inventory", "dlw_gmd_inv")
names(available) <- tolower(names(available))
print(names(available))
id_col <- intersect(c("filename", "survey_id", "file_name"), names(available))
cat("id column:", id_col, "\n")
if (length(id_col)) {
  available[, ID := toupper(sub("[.](dta|qs2)$", "", get(id_col[1L])))]
  offered <- available[ID %in% ids]
  print(offered[, .N, by = .(data_available)])
  cat("of the 21 listed by DLW:", sum(ids %in% available$ID), "\n")
}
