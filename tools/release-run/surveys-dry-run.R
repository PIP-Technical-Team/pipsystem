# Dry run of the `surveys` stage: count what it would download. Saves nothing.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/release-run/surveys-dry-run.R
#
# It reads the current datalibweb catalog and the shared download inventory,
# and applies pipdata's selection rule to them. It does not call the
# download function and does not write to any pipeline folder.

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

# Does stamp see the shared inventory from this machine? stamp names a saved
# file by its full address, so an inventory saved from another machine (or
# under another mount name) is not found through stamp.
seen_by_stamp <- tryCatch(
  nrow(stamp::st_versions("dlw_gmd_inv.qs2", alias = "dlw_inv")),
  error = function(e) 0L
)
message("Versions of the shared inventory that stamp sees here: ", seen_by_stamp)

# For counting only, read the inventory file itself. The real stage reads it
# through stamp (pipdata:::.load_dlw_acquisition_inventory()).
inventory_file <- fs::path(
  pipfun::get_pip_folders("dlw_inventory", verbose = FALSE),
  "dlw_gmd_inv.qs2",
  "dlw_gmd_inv.qs2"
)
prior_raw <- data.table::as.data.table(qs2::qs_read(inventory_file))

# pipdata refuses an inventory with empty checksums. Set those rows aside for
# the count; the stage would treat their files as not downloaded.
no_checksum <- is.na(prior_raw$Checksum) | !nzchar(prior_raw$Checksum)
message(
  "Rows of the shared inventory: ", nrow(prior_raw),
  "; with an empty checksum (set aside): ", sum(no_checksum)
)

prior <- prior_raw[!no_checksum]

# The current datalibweb catalog. pipdata refuses the whole catalog when any
# row has no module or no file type, so count those rows and set them aside.
server_raw <- data.table::as.data.table(dlw::dlw_server_catalog())

module_empty <- is.na(server_raw$Module) | !nzchar(trimws(server_raw$Module))
type_empty   <- is.na(server_raw$Ext) | !nzchar(trimws(server_raw$Ext))
message(
  "Rows of the datalibweb catalog: ", nrow(server_raw),
  "; without a module or file type (set aside): ",
  sum(module_empty | type_empty)
)

# pipdata's own rule (.select_dlw_acquisition_candidates): download a file of
# an active module when its name and checksum are not in the inventory, or
# when the inventory says it was not downloaded.
active_modules <- pipdata:::.dlw_acquisition_active_modules
file_key <- function(catalog) {
  paste(
    pipdata:::.dlw_normalized_filename(catalog$FileName),
    catalog$Checksum,
    sep = "|"
  )
}

server <- server_raw[
  !(module_empty | type_empty) &
    trimws(Module) %in% active_modules &
    tolower(trimws(Ext)) == "dta"
]

known      <- match(file_key(server), file_key(prior))
downloaded <- prior$data_available[known]
candidates <- server[is.na(known) | downloaded == "No"]

# Split the files to download: a new file name, or a known name whose
# checksum changed (a revised file).
name_known <- pipdata:::.dlw_normalized_filename(candidates$FileName) %in%
  pipdata:::.dlw_normalized_filename(prior_raw$FileName)
candidates[, reason := ifelse(name_known, "changed or not downloaded", "new file")]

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

count_line("Files in the datalibweb catalog now:", server)
count_line("Files in the shared inventory:", prior)
count_line("  of which already downloaded:", prior[data_available == "Yes"])
count_line("Files the stage would try to download:", candidates)

message("Active modules: ", paste(active_modules, collapse = ", "))

message("\nFiles to download, by module and reason:")
print(candidates[, .N, keyby = .(Module, reason)])

message("\n", country, " files to download:")
print(candidates[
  is_country(candidates),
  .(Year, Survey_acronym, Module, reason, FileName)
])
