# Dry run of the `surveys` stage: count what it would download. Saves nothing.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/release-run/surveys-dry-run.R
#
# It uses the same three pipdata functions the real stage starts with: read
# the shared download inventory through stamp, read the current datalibweb
# catalog, and select the files to download. It does not call the download
# function and does not write to any pipeline folder.

release  <- "20261207"
identity <- "TEST"
country  <- "COL"

source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")

pipeline_folder <- read_pip_main(".")

Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)

use_main_library()

invisible(pipfun::setup_working_release(
  release  = release,
  identity = identity,
  main_dir = pipeline_folder,
  verbose  = FALSE
))

# Step 1. The shared inventory, as the stage reads it.
seen_by_stamp <- nrow(stamp::st_versions("dlw_gmd_inv.qs2", alias = "dlw_inv"))
message("Versions of the shared inventory that stamp sees here: ", seen_by_stamp)

prior <- pipdata:::.load_dlw_acquisition_inventory("dlw_gmd_inv")

# Step 2. The current datalibweb catalog, as the stage reads it: survey files
# of the supported modules only.
server <- pipdata:::.load_dlw_acquisition_server_catalog()

# Step 3. The stage's own selection: a file of an active module whose name
# and checksum are not in the inventory, or that the inventory marks as not
# downloaded.
candidates <- pipdata:::.select_dlw_acquisition_candidates(
  server        = server,
  prior         = prior,
  check_missing = TRUE
)

# Split the files to download: a new file name, or a known name (a revised
# file, or one that was not downloaded before).
name_known <- pipdata:::.dlw_normalized_filename(candidates$FileName) %in%
  pipdata:::.dlw_normalized_filename(prior$FileName)
candidates[
  ,
  reason := data.table::fifelse(
    name_known,
    "changed or not downloaded",
    "new file"
  )
]

is_country <- function(catalog) {
  toupper(catalog$Country) == country
}

count_line <- function(label, catalog) {
  message(sprintf(
    "%-46s world %6d   %s %4d",
    label,
    nrow(catalog),
    country,
    sum(is_country(catalog))
  ))
}

count_line("Survey files in the datalibweb catalog now:", server)
count_line("  of which without a checksum:", server[Checksum == ""])
count_line("Files in the shared inventory:", prior)
count_line("  of which already downloaded:", prior[data_available == "Yes"])
count_line("  of which without a checksum:", prior[Checksum == ""])
count_line("Files the stage would try to download:", candidates)

message(
  "Active modules: ",
  paste(pipdata:::.dlw_acquisition_active_modules, collapse = ", ")
)

message("\nFiles to download, by module and reason:")
print(candidates[, .N, keyby = .(Module, reason)])

message("\n", country, " files to download:")
print(candidates[
  is_country(candidates),
  .(Year, Survey_acronym, Module, reason, FileName)
])
