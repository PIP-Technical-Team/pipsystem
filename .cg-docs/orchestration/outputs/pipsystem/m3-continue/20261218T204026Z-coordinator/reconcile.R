# Isolate the clean worker to master handoff. Only made-up field values.
source("tools/release-run/main-library.R")
use_main_library()
library(data.table)
master <- data.table(
  survey_id = "s", pip_id = "p", latest_version_id_dlw = "old",
  content_hash_dlw = "prior", size_bytes_data = 10,
  version_id_data = "v1", content_hash_data = "previous-clean"
)
receipt <- data.table(
  pip_id = "p", latest_version_id = "next",
  content_hash = "new-clean", version_id = "v2", success = TRUE
)
for (previous in list(master, master[0L])) {
  result <- pipdata:::pd_reconcile_inventory(
    previous, "clean", receipt, "s", "p"
  )
  stopifnot(result$success)
  print(result$candidate)
}
