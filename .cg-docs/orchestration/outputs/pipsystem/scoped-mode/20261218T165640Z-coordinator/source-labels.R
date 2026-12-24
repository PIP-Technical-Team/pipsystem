# Compare household source labels in aggregate. No identifiers in output.
# Run from pipsystem with Rscript --vanilla. No stage or live download.
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
source("tools/release-run/survey-status.R")
use_main_library()
root <- read_pip_main(".")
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
  "pip_master_inventory", "dca85f79b5708bcd"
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
cache <- file.path(dirname(root), "pip_ingestion_pipeline/pc_data/cache/clean_survey_data")
output <- file.path(dirname(root), "pip_ingestion_pipeline/pc_data",
                    "output-tfs-sync/ITSES-POVERTYSCORE-DATA")
reference_keys <- c(LINE_KEYS, "reporting_year", "reporting_level")
for (year in c("2017", "2021")) {
  vintage <- paste0("20260922_", year, "_01_02_PROD")
  ref <- fst::read_fst(file.path(output, vintage, "estimations",
                                 "survey_means.fst"), as.data.table = TRUE)
  ref <- key_columns(ref)
  ref[, `:=`(welfare_type = welfare_type_name(welfare_type),
             reporting_level = tolower(reporting_level))]
  target <- ref[eligible[country_code %in% pilot], on = reference_keys]
  stopifnot(nrow(target) == 76L, !anyNA(target$cache_id))
  m <- master[module != "ALL" & country_code %in% pilot, .(
    country_code, surveyid_year, survey_acronym,
    welfare_type = welfare_type_name(welfare_type), module, survey_id, pip_id,
    content_hash_data, vermast, veralt, collection)] |> key_columns()
  matched <- target[m, on = LINE_KEYS]
  # Limit the test to household inputs with a single national price factor.
  cases <- matched[!is_group & reporting_level == "national" &
                   cpi_data_level == "national" & ppp_data_level == "national"]
  stopifnot(nrow(cases) == 46L, !anyDuplicated(cases, by = LINE_KEYS))
  checks <- rbindlist(lapply(seq_len(nrow(cases)), function(i) {
    item <- cases[i]
    fields <- c("vermast", "veralt", "module", "collection")
    origin <- fst::read_fst(
      file.path(cache, vintage, paste0(item$cache_id, ".fst")),
      columns = fields, as.data.table = TRUE
    )
    same <- vapply(fields, function(field) {
      all(toupper(origin[[field]]) == toupper(item[[field]]))
    }, logical(1L))
    stopifnot(uniqueN(origin) == 1L)
    data.table(
      module = toupper(item$module),
      same_after_prefix = sub("^PC-", "", toupper(origin$module[1L])) ==
        toupper(item$module),
      same_collection = same[["collection"]],
      primary = same[["vermast"]],
      secondary = same[["veralt"]]
    )
  }))
  print(year)
  print(checks[, .N, by = names(checks)])
}
