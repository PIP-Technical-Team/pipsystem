# Rebuild plan step 1, probe. Read only. Prints the latest version of each
# input the December 18 scope scripts pinned. From pipsystem:
#   Rscript --vanilla <this folder>/probe-latest.R
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
use_main_library()
suppressMessages(library(data.table))
root <- read_pip_main(".")
test <- "20261207_TEST"

latest <- function(folder, name) {
  index <- qs2::qs_read(file.path(root, folder, ".stamp", "catalog.qs2"))
  artifact <- as.data.table(index$artifacts)[
    basename(path) == paste0(name, ".qs2")
  ]
  stopifnot(nrow(artifact) == 1L)
  return(artifact$latest_version_id)
}

pinned <- data.table(
  folder = c(
    file.path("pip_repository/pip_inventory", test),
    file.path("aux_repository/aux_data", test),
    "pip_repository/pip_data/master_inventory",
    "dlw_repository/dlw_inventory",
    file.path("dlw_repository/dlw_metadata", test)
  ),
  name = c("pip_release_record", "pfw", "pip_master_inventory",
           "dlw_gmd_inv", "gmd_valid_inv"),
  dec18 = c("1bf08b2e775cc226", "3ef941f81aba888c", "dca85f79b5708bcd",
            "e948c58a9a8d6dd1", "931c3dbc720dd0d9")
)
pinned[, now := mapply(latest, folder, name)]
pinned[, same := dec18 == now]
print(pinned[, .(name, dec18, now, same)])
