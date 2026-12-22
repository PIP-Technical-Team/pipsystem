# Read only, aggregates only. In release 20261207_TEST, does the older
# engine's build record hold results built with different code versions while
# its stage-wide code table says one version? Run from pipsystem.
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
use_main_library()
invisible(pipfun::setup_working_release(
  release = "20261207", identity = "TEST",
  main_dir = pipeline_folder, verbose = FALSE
))
suppressMessages(library(data.table))
pd <- asNamespace("pipdata")
message("pipdata installed: ", utils::packageDescription("pipdata")$RemoteSha)

context  <- pd$pd_dependency_context()
manifest <- pd$pd_manifest_read(context)
stopifnot(!inherits(manifest, "pipdata_manifest_absent"))
print(attr(manifest, "manifest_identity")$generation)

records <- copy(as.data.table(manifest$records))
records[, country := substr(entity_id, 1L, 3L)]
now <- as.data.table(pd$pd_code_fingerprints()$summary)
records[now, on = "stage", installed_code := i.hash]
print(records[, .(
  files = .N,
  countries = paste(sort(unique(country)), collapse = " ")
), by = .(stage, code = substr(code_hash, 1L, 8L),
          same_as_installed = code_hash == installed_code)][order(stage)])

# The stage-wide table against the installed code, by part of the code.
parts <- merge(
  as.data.table(manifest$fingerprints)[, .(stage, component, recorded = hash)],
  as.data.table(pd$pd_code_fingerprints()$components)[
    , .(stage, component, installed = hash)],
  by = c("stage", "component"), all = TRUE
)
print(parts[, .(
  parts = .N,
  different = sum(is.na(recorded) | is.na(installed) | recorded != installed)
), by = stage])
