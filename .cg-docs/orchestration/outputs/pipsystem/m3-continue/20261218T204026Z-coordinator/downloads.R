# Match the dated listing to actual catalog entries. The availability
# list does not identify a welfare type or prove a successful validation.
here <- dirname(sub("^--file=", "", grep(
  "^--file=", commandArgs(), value = TRUE
)))
source(file.path(here, "inventory.R"))
validation <- read_snapshot(
  file.path("dlw_repository/dlw_metadata", test),
  "gmd_valid_inv", "931c3dbc720dd0d9"
)
validation <- validation[status == "valid" & data_available == "Yes"] |>
  key_columns()
validation[, module := toupper(module)]
keys <- c(SURVEY_KEYS, "module")
index <- catalog("dlw_repository/dlw_data")
downloaded <- as.data.table(index$artifacts)[, .(
  file = toupper(tools::file_path_sans_ext(basename(path))),
  latest_version_id, n_versions
)]
stopifnot(!anyDuplicated(downloaded$file))
listing <- available[, .(
  country_code = toupper(Country_code), surveyid_year = as.integer(Year),
  survey_acronym = toupper(Survey_acronym), module = toupper(Module),
  file = toupper(tools::file_path_sans_ext(basename(FileName))),
  data_available
)]
matched <- downloaded[listing, on = "file"]
print(matched[, .N, by = .(data_available, in_store = !is.na(latest_version_id))])
choices <- matched[potential[compatible == TRUE], on = keys, nomatch = NULL]
choices <- choices[data_available == "Yes"]
counts <- choices[, .(
  files = uniqueN(file), present = sum(!is.na(latest_version_id)),
  multiple_versions = any(n_versions > 1)
), by = LINE_KEYS]
print(counts[, .N, by = .(one_file = files == 1L, all_present = files == present,
                           multiple_versions)])
print(c(candidates = nrow(counts), source_files = uniqueN(choices$file),
        multiple_names = sum(counts$files > 1L),
        with_validation = uniqueN(
          choices[validation, on = keys, nomatch = NULL], by = LINE_KEYS
        )))
stopifnot(nrow(counts) == 221L, all(counts$files == counts$present))

# A retained file with the same name cannot overrule a refused download.
refused <- matched[data_available == "No" & !is.na(latest_version_id)]
print(refused[, .N, by = module])
print(c(refused_with_name = nrow(refused),
        eligible_names = nrow(refused[unmatched, on = SURVEY_KEYS,
                                      nomatch = NULL])))
# Verify the original download version recorded for every formatted pilot
# file, independently of today's latest version.
versions <- as.data.table(index$versions)
pins <- versions[as.data.table(index$artifacts), on = "artifact_id", .(
  survey_id = toupper(tools::file_path_sans_ext(basename(path))),
  version_id, content_hash
)]
pilot_pins <- master[country_code %in% pilot, .(
  survey_id = toupper(survey_id), version_id = latest_version_id_dlw,
  content_hash = content_hash_dlw, module, pip_id
)]
valid_pins <- validation[, .(
  survey_id = toupper(survey_id), version_id = latest_version_id,
  content_hash
)]
pin_keys <- c("survey_id", "version_id", "content_hash")
print(c(pilot = nrow(pilot_pins),
        not_in_catalog = nrow(pilot_pins[!pins, on = pin_keys]),
        not_validated = nrow(pilot_pins[!valid_pins, on = pin_keys])))
missing <- pilot_pins[!pins, on = pin_keys]
print(missing[, .N, by = .(
  module, missing_version = is.na(version_id), missing_hash = is.na(content_hash)
)])
matched_names <- valid_pins[missing[, .(survey_id)], on = "survey_id"]
print(c(same_name = nrow(matched_names),
        distinct_names = uniqueN(matched_names$survey_id),
        missing_values = sum(!complete.cases(matched_names)),
        absent_from_downloads = nrow(matched_names[!pins, on = pin_keys])))

# Verify the formatted versions separately from the source versions.
stores <- c(pip_pc = "pip_repository/pc_data/surveys",
            pip_tm = "pip_repository/tm_data/surveys")
saved <- rbindlist(lapply(names(stores), function(store) {
  entry <- catalog(stores[[store]])
  as.data.table(entry$versions)[as.data.table(entry$artifacts),
    on = "artifact_id", .(
      pip_id = toupper(tools::file_path_sans_ext(basename(path))),
      module_store = store, version_id_data = version_id,
      content_hash_data = content_hash, size = size_bytes,
      saved_at = created_at
    )]
}))
clean_keys <- c("pip_id", "module_store", "version_id_data", "content_hash_data")
formatted <- master[country_code %in% pilot]
formatted[, module_store := clean_store(module)]
verified <- saved[formatted, on = clean_keys, nomatch = NULL]
print(verified[, .(
  files = .N, no_source = sum(is.na(latest_version_id_dlw)),
  no_size = sum(is.na(size_bytes_data)),
  size_differs = sum(size != size_bytes_data, na.rm = TRUE),
  no_date = sum(is.na(created_at_data))
), by = module_store])
stopifnot(nrow(verified) == 103L, uniqueN(verified$pip_id) == 103L)
stopifnot(nrow(pilot_pins) == 103L, !nrow(pilot_pins[!pins, on = pin_keys]),
          !nrow(pilot_pins[!valid_pins, on = pin_keys]))
