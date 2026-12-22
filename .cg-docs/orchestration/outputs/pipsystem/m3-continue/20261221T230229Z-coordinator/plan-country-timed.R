# Read only. The plan pipdata makes for `run-release.R process <country>`:
# the same survey choice as pd_run_pipeline() (newest validated version of
# each survey and module, the chosen country only). Nothing is saved and no
# lock is taken. bootstrap = TRUE only so that the plan is shown even when a
# step has no build history; such steps are listed under "unknown_provenance".
#
# From the pipsystem root:  Rscript --vanilla <this file> COL

release   <- "20261207"
identity  <- "TEST"
arguments <- commandArgs(trailingOnly = TRUE)
country   <- toupper(arguments[[1L]])

source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
use_main_library()
invisible(pipfun::setup_working_release(
  release   = release,
  identity  = identity,
  main_dir  = pipeline_folder,
  verbose   = FALSE
))
suppressMessages(library(data.table))
pd <- asNamespace("pipdata")
message("pipdata installed: ", utils::packageDescription("pipdata")$RemoteSha)
invisible(utils::capture.output(
  pd$.pd_register_pipeline_stores(pipeline_folder, only_missing = TRUE),
  type = "message"
))

# The same choice of surveys as pd_run_pipeline(inv = NULL, countries = ...).
validated <- pipload::load_gmd_valid_inv(verbose = FALSE)
inv       <- pd$.filter_completed_dlw_validation_inventory(validated)
inv       <- inv[pd$pd_survey_country(survey_id) %in% country]
master    <- as.data.table(pipload::load_pip_master_inventory(verbose = FALSE))

timed <- system.time(execution <- pd$pd_prepare_execution_locked(
  inv                        = inv,
  master                     = master,
  context                    = pd$pd_dependency_context(),
  lease                      = NULL,
  bootstrap                  = TRUE,
  verbose                    = FALSE,
  metadata_measures          = c("cpi", "ppp", "pop"),
  strict_bootstrap_selectors = TRUE,
  scope_surveys              = inv$survey_id)
)
actions <- execution$plan$actions
reasons <- execution$plan$reasons

cat("Surveys in scope:", nrow(inv), "\n")
cat("Steps in the plan:", nrow(actions), "\n")
cat("Steps by stage and action:\n")
print(actions[, .N, by = .(stage, action)][order(stage, action)])
cat("Reasons by stage and reason:\n")
print(reasons[, .N, by = .(stage, reason)][order(stage, reason)])
cat("Steps that would run (action other than none):\n")
print(
  actions[action != "none", .(stage, entity_id, action)],
  nrows = 1000L
)
cat(
  "Steps with no build history (unknown_provenance):",
  nrow(reasons[reason == "unknown_provenance"]), "\n"
)
cat(sprintf("TIMING pipdata planner | surveys %d | steps %d | %.1f s in all | %.0f ms per step\n",
            nrow(inv), nrow(actions), timed[["elapsed"]], 1000 * timed[["elapsed"]] / nrow(actions)))
snap <- execution$snapshot
one <- system.time(for (a in names(snap$catalogs)) stamp::st_catalog_query(alias = a))[["elapsed"]]
cat(sprintf("TIMING reading the %d store lists once: %.1f s\n", length(snap$catalogs), one))
cat("INPUTS BEHIND REASONS\n")
print(execution$snapshot$facts[, .N, by = .(stage, reason, input)][order(stage, reason)])
