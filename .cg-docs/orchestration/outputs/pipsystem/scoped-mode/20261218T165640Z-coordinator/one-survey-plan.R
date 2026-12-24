# Made-up input only. Exercise the installed planner without opening a store.
source("tools/release-run/main-library.R")
use_main_library()
library(data.table)
inventory <- data.table(survey_id = c("AAA_2018_A", "AAA_2019_A", "BBB_2019_B"))
master <- copy(inventory)
master[, pip_id := paste0(survey_id, "_INC")]
context <- list(scope_id = "example")
facts <- master[, .(
  stage = "metadata", entity_id = pip_id, survey_id, pip_id,
  reason = c("aux_cpi_changed", "unknown_provenance", "unknown_provenance"),
  input = "cpi", old = "earlier", new = "later"
)]
plan <- pipdata:::pd_dependency_plan(
  inventory, master, pipdata:::pd_empty_manifest(context), context, list(),
  snapshot = list(facts = facts)
)
# Check all columns with normal settings. Filtering creates search indexes
# on these tables, so also check exact object identity with indexing off.
prior <- copy(plan)
blocked <- tryCatch({
  pipdata:::pd_assert_bootstrap(plan)
  FALSE
}, pipdata_bootstrap_required = function(e) TRUE)
one <- pipdata:::pd_assert_bootstrap(plan, scope_surveys = "AAA_2018_A")
empty <- pipdata:::pd_assert_bootstrap(plan, scope_surveys = character())
for (part in c("actions", "reasons")) {
  stopifnot(identical(as.data.frame(plan[[part]]), as.data.frame(prior[[part]])))
}
options(datatable.auto.index = FALSE)
unchanged <- copy(prior)
single <- pipdata:::pd_assert_bootstrap(unchanged, scope_surveys = "AAA_2018_A")
stopifnot(identical(unchanged, prior),
          identical(as.data.frame(single$actions), as.data.frame(one$actions)),
          identical(as.data.frame(single$reasons), as.data.frame(one$reasons)))
stopifnot(blocked, nrow(one$actions) == 3L,
          identical(unique(one$actions$survey_id), "AAA_2018_A"),
          identical(unique(one$reasons$entity_id), "AAA_2018_A_INC"),
          nrow(one$reasons) == 1L,
          !nrow(empty$actions), !nrow(empty$reasons))
print(c(all = nrow(plan$actions), one = nrow(one$actions),
        none = nrow(empty$actions), unscoped_blocked = blocked))
