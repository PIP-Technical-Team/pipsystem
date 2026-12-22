# December 17 pilot and December 18 inventory. Read only, aggregate output.
# Run from pipsystem with Rscript --vanilla. No stage or live download.
source("tools/release-run/main-library.R")
source("tools/release-run/survey-status.R")
use_main_library()
source("experiments/one-survey/local-root.R"); root <- read_pip_main(".")

test <- "20261207_TEST"
pilot <- c("COL", "JPN", "BGD", "CHN")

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

record <- read_snapshot(
  file.path("pip_repository/pip_inventory", test),
  "pip_release_record", "1bf08b2e775cc226"
)
pfw_pin <- record[kind == "aux" & tolower(pip_id) == "pfw"]
stopifnot(identical(pfw_pin$version_id, "3ef941f81aba888c"))
pfw <- read_snapshot(
  file.path("aux_repository/aux_data", test), "pfw", pfw_pin$version_id
)
stopifnot(identical(stamp::st_hash_obj(pfw), pfw_pin$content_hash))
master <- read_snapshot(
  "pip_repository/pip_data/master_inventory",
  "pip_master_inventory", "61e700ee7876337c"
)

eligible <- pfw[inpovcal == 1, .(
  country_code, surveyid_year, survey_acronym,
  welfare_type = welfare_type_name(welfare_type),
  reporting_level = tolower(survey_coverage),
  reporting_year, is_group = use_groupdata == 1, use_bin
)] |> key_columns()
print(c(
  listed = nrow(pfw), eligible = nrow(eligible),
  excluded_in_this_file = nrow(pfw) - nrow(eligible),
  unique_surveys = uniqueN(eligible, by = LINE_KEYS),
  countries = uniqueN(eligible$country_code),
  incomplete = sum(!complete.cases(eligible)),
  competing = eligible[, .N, by = .(country_code, surveyid_year,
                                     welfare_type)][N > 1L, .N]
))
stopifnot(!anyDuplicated(eligible, by = LINE_KEYS))

files <- master[, .(
  country_code, surveyid_year, survey_acronym,
  welfare_type = welfare_type_name(welfare_type), module, pip_id,
  version_id = version_id_data, content_hash = content_hash_data
)] |> key_columns()
pc <- files[module != "ALL"]
matches <- pc[eligible, on = LINE_KEYS]
by_survey <- matches[, .(
  modules = paste(sort(module), collapse = ","), candidates = sum(!is.na(module))
), by = c(LINE_KEYS, "is_group", "use_bin")]
print(by_survey[, .N, by = .(modules, is_group, use_bin, candidates)])
print(c(missing = by_survey[candidates == 0L, .N],
        multiple = by_survey[candidates > 1L, .N],
        extra_files = files[!eligible, on = LINE_KEYS, .N]))
stopifnot(nrow(by_survey) == nrow(eligible))
# The saved download listing has no welfare type. This is a candidate
# match on three fields only, not proof of access, validation or use.
available <- read_snapshot(
  "dlw_repository/dlw_inventory", "dlw_gmd_inv", "e948c58a9a8d6dd1"
)
listed <- unique(available[data_available == "Yes" & Module != "ALL", .(
  country_code = toupper(Country_code), surveyid_year = as.integer(Year),
  survey_acronym = toupper(Survey_acronym), module = toupper(Module)
)])
missing <- by_survey[candidates == 0L]
potential <- listed[missing, on = SURVEY_KEYS]
potential[, compatible := fcase(
  is_group, module %in% "GROUP",
  use_bin == 1, module %in% "BIN",
  default = module %in% c("GPWG", "HIST")
)]
possible <- potential[, .(
  listed_match = any(!is.na(module)), type_match = any(compatible)
), by = c(LINE_KEYS, "is_group", "use_bin")]
print(possible[, .N, by = .(is_group, use_bin, listed_match, type_match)])
stopifnot(nrow(possible) == nrow(missing))

# Check the remainder against every listing, including unavailable files.
unmatched <- possible[type_match == FALSE]
