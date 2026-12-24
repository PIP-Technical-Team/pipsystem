# Run from pipsystem. Aggregate reads only. Do not initialize any store.
source("tools/release-run/main-library.R")
source("tools/release-run/survey-status.R")
use_main_library()
root <- Sys.getenv("ROOT_READ")
stopifnot(nzchar(root))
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
  "pip_master_inventory", "dca85f79b5708bcd"
)
files <- master[, .(
  country_code, surveyid_year, survey_acronym,
  welfare_type = welfare_type_name(welfare_type), module, pip_id,
  version_id = version_id_data, content_hash = content_hash_data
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
# Register existing paths in this process only. The general initializer
# can create directories on the share. No writes belong in this audit.
for (store_name in names(stores)) {
  path <- fs::path_abs(file.path(root, stores[[store_name]]))
  stopifnot(file.exists(file.path(path, ".stamp", "catalog.qs2")))
  stamp:::.st_alias_register(store_name, path, ".stamp", fs::path(path, ".stamp"))
}
# Keep the pilot independent of the earlier versions. No survey records,
# paths, identifiers or exception messages go into the report.
if ("--pilot" %in% commandArgs(trailingOnly = TRUE)) {
  samples <- located[store %in% c("pip_pc", "pip_tm")]
  stopifnot(nrow(samples) == 103L, all(samples$current))
} else {
  samples <- rbindlist(list(
    located[current == FALSE],
    located[current == TRUE, .SD[1L], by = store]
  ), use.names = TRUE)
}
here <- dirname(sub("^--file=", "", grep(
  "^--file=", commandArgs(), value = TRUE
)))
source(file.path(here, "writer-check.R"))
evidence <- rbindlist(lapply(seq_len(nrow(samples)), function(i) {
  file <- paste0(samples$pip_id[i], ".qs2")
  alias <- samples$store[i]
  pin <- samples$version_id[i]
  folder <- stamp:::.st_version_dir(file, pin, alias = alias)
  saved <- file.path(folder, "artifact")
  meta <- stamp::st_read_sidecar(file, alias = alias, version_id = pin)
  object <- qs2::qs_read(saved, validate_checksum = TRUE)
  restored <- pipload::pip_read(samples$pip_id[i], version = pin,
                                alias = alias, verbose = FALSE)
  stopifnot(identical(meta$content_hash, samples$content_hash[i]))
  diagnostic <- writer_check(saved, object, meta$content_hash)
  cbind(diagnostic, data.table(
    store = alias, current = samples$current[i],
    date = substr(meta$created_at, 1L, 10L),
    length_agrees = file.size(saved) == as.numeric(meta$size_bytes),
    independent_hash = length(meta$file_hash) == 1L,
    raw_match = identical(stamp::st_hash_obj(object), meta$content_hash),
    restored_match = identical(stamp::st_hash_obj(restored), meta$content_hash),
    same_columns = identical(names(object), names(restored)) &&
      all(vapply(seq_along(object), function(k) {
        identical(object[[k]], restored[[k]])
      }, logical(1L)))
  ))
}))
print(evidence[, .N, by = names(evidence)])
stopifnot(nrow(evidence) == nrow(samples), all(evidence$length_agrees),
          all(evidence$same_columns), all(evidence$raw_match),
          all(evidence$restored_match))
