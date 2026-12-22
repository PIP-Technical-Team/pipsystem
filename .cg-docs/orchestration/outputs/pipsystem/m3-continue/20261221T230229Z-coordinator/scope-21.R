# Rebuild plan step 1 (formatted files). Read only. Prints counts, survey
# IDs and version IDs; no survey rows. Adapted from the December 18
# versions.R: master pinned to its current version 61e700ee7876337c (the
# December 21 repair), and each file's source download is checked too.
# From pipsystem:  Rscript --vanilla <this folder>/scope-21.R
source("tools/release-run/main-library.R")
source("tools/release-run/survey-status.R")
source("experiments/one-survey/local-root.R")
use_main_library()
suppressMessages(library(data.table))
root <- read_pip_main(".")
test <- "20261207_TEST"

read_saved <- function(folder, name) {
  file <- paste0(name, ".qs2")
  return(qs2::qs_read(file.path(root, folder, file, file)))
}
catalog <- function(folder) {
  return(qs2::qs_read(file.path(root, folder, ".stamp", "catalog.qs2")))
}
# Fail if the dated evidence changed. Never silently substitute a newer file.
read_snapshot <- function(folder, name, version) {
  index <- catalog(folder)
  artifact <- as.data.table(index$artifacts)[
    basename(path) == paste0(name, ".qs2") & latest_version_id == version
  ]
  entry <- as.data.table(index$versions)[
    artifact_id %in% artifact$artifact_id & version_id == version
  ]
  data <- read_saved(folder, name)
  stopifnot(nrow(entry) == 1L,
            identical(stamp::st_hash_obj(data), entry$content_hash))
  return(as.data.table(data))
}

master <- read_snapshot(
  "pip_repository/pip_data/master_inventory",
  "pip_master_inventory", "61e700ee7876337c"
)
files <- master[, .(
  country_code, surveyid_year, survey_acronym,
  welfare_type = welfare_type_name(welfare_type), module, pip_id, survey_id,
  version_id = version_id_data, content_hash = content_hash_data,
  dlw_version = latest_version_id_dlw, dlw_hash = content_hash_dlw,
  dlw_path = path_dlw
)] |> key_columns()
stores <- c(pip = "pip_repository/pip_data/surveys",
            pip_pc = "pip_repository/pc_data/surveys",
            pip_tm = "pip_repository/tm_data/surveys")
listed_versions <- rbindlist(lapply(names(stores), function(store_name) {
  index <- catalog(stores[[store_name]])
  artifacts <- as.data.table(index$artifacts)
  versions <- as.data.table(index$versions)
  versions[artifacts, on = "artifact_id", .(
    pip_id = toupper(tools::file_path_sans_ext(basename(path))),
    version_id, content_hash, store = store_name,
    current = version_id == latest_version_id
  )]
}))
version_keys <- c("pip_id", "version_id", "content_hash")
located <- listed_versions[files, on = version_keys]
stopifnot(nrow(located) == nrow(master), !anyNA(located$current))
print(located[, .N, by = .(store, current)])

# Register existing paths in this process only. No writes.
for (store_name in names(stores)) {
  path <- fs::path_abs(file.path(root, stores[[store_name]]))
  stopifnot(file.exists(file.path(path, ".stamp", "catalog.qs2")))
  stamp:::.st_alias_register(store_name, path, ".stamp", fs::path(path, ".stamp"))
}
dlw <- fs::path_abs(file.path(root, "dlw_repository/dlw_data"))
stamp:::.st_alias_register("dlw_data", dlw, ".stamp", fs::path(dlw, ".stamp"))

# Same sample as December 18: every earlier version the master points to,
# plus the first current file of each store.
samples <- rbindlist(list(
  located[current == FALSE],
  located[current == TRUE, .SD[1L], by = store]
), use.names = TRUE)

# Validation list of the release: can process --survey= take this ID?
validation <- read_snapshot(
  file.path("dlw_repository/dlw_metadata", test),
  "gmd_valid_inv", "931c3dbc720dd0d9"
)
valid_ids <- toupper(validation[status == "valid" & data_available == "Yes",
                                survey_id])

strict <- function(file, version, alias, expected) {
  folder <- stamp:::.st_version_dir(file, version, alias = alias)
  object <- qs2::qs_read(file.path(folder, "artifact"), validate_checksum = TRUE)
  return(identical(stamp::st_hash_obj(object), expected))
}

evidence <- rbindlist(lapply(seq_len(nrow(samples)), function(i) {
  row <- samples[i]
  meta <- stamp::st_read_sidecar(paste0(row$pip_id, ".qs2"),
                                 alias = row$store, version_id = row$version_id)
  stopifnot(identical(meta$content_hash, row$content_hash))
  source_file <- basename(gsub("\\", "/", row$dlw_path, fixed = TRUE))
  source_ok <- if (is.na(row$dlw_version) || !nzchar(source_file)) NA else
    strict(source_file, row$dlw_version, "dlw_data", row$dlw_hash)
  data.table(
    country = row$country_code, survey_id = row$survey_id,
    module = row$module, store = row$store, version_id = row$version_id,
    current = row$current, written = substr(meta$created_at, 1L, 10L),
    file_ok = strict(paste0(row$pip_id, ".qs2"), row$version_id,
                     row$store, row$content_hash),
    source_file = source_file, source_version = row$dlw_version,
    source_ok = source_ok,
    validated = toupper(row$survey_id) %in% valid_ids
  )
}))
options(width = 200)
print(evidence[, .N, by = .(store, current, file_ok)])
failing <- evidence[file_ok == FALSE]
print(failing[, .(country, survey_id, module, store, version_id, current,
                  written, source_version, source_ok, validated)])
cat("failing:", nrow(failing),
    " sources failing:", failing[source_ok == FALSE, .N],
    " sources missing:", failing[is.na(source_ok), .N],
    " not validated:", failing[validated == FALSE, .N], "\n")
cat("countries:", paste(sort(unique(failing$country)), collapse = " "), "\n")
fwrite(failing, Sys.getenv("SCOPE_OUT", "/dev/null"))
