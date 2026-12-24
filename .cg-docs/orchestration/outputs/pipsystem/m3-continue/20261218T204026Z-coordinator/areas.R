# Account for reference rows outside PFW eligibility without pooling areas.
here <- dirname(sub("^--file=", "", grep(
  "^--file=", commandArgs(), value = TRUE
)))
source(file.path(here, "inventory.R"))
source("tools/release-run/get-published.R")
base <- file.path(dirname(root), "pip_ingestion_pipeline/pc_data")
ref_keys <- c(LINE_KEYS, "reporting_year", "reporting_level")
parent_keys <- setdiff(ref_keys, "reporting_level")
public_keys <- setdiff(ref_keys, "surveyid_year")
public <- public_survey_means()
extra <- public[!eligible, on = public_keys]
print(extra[, .N, by = reporting_level])

for (round in c("2017", "2021")) {
  version <- paste0("20260922_", round, "_01_02_PROD")
  archive <- fst::read_fst(
    file.path(base, "output-tfs-sync/ITSES-POVERTYSCORE-DATA",
              version, "estimations/survey_means.fst"),
    columns = c(ref_keys, "cache_id", "survey_mean_ppp", "cpi_data_level",
                "ppp_data_level"), as.data.table = TRUE
  ) |> key_columns()
  archive[, `:=`(
    welfare_type = welfare_type_name(welfare_type),
    reporting_level = tolower(reporting_level)
  )]
  outside <- archive[!eligible, on = ref_keys]
  parent <- archive[eligible, on = ref_keys]
  linked <- outside[parent, on = parent_keys, nomatch = NULL, .(
    country_code, surveyid_year, survey_acronym, welfare_type, reporting_year,
    reporting_level, parent_level = i.reporting_level, group = i.is_group,
    cache_id, same_cache = cache_id == i.cache_id, cpi_data_level, ppp_data_level,
    survey_mean_ppp
  )]
  print(round)
  print(linked[, .N, by = .(reporting_level, parent_level, group, same_cache,
                              cpi_data_level, ppp_data_level)])
  sets <- linked[, .(
    areas = paste(sort(reporting_level), collapse = "+")
  ), by = parent_keys]
  print(sets[, .N, by = .(pilot_country = country_code %in% pilot, areas)])
  stopifnot(nrow(linked) == nrow(outside), !anyDuplicated(linked, by = ref_keys))
  # Compare each explicit historical area to its own released mean.
  # Never combine rural and urban observations into a national value.
  areas <- linked[, {
    saved <- fst::read_fst(
      file.path(base, "cache/clean_survey_data", version,
                paste0(.BY$cache_id, ".fst")),
      columns = c("reporting_level", "welfare_ppp", "weight"),
      as.data.table = TRUE
    )
    saved[, .(calculated = weighted.mean(welfare_ppp, weight)),
          by = .(reporting_level = tolower(reporting_level))]
  }, by = cache_id]
  check <- areas[linked, on = .(cache_id, reporting_level)]
  check[, within := abs(calculated / survey_mean_ppp - 1) <= TOLERANCE]
  print(check[, .N, by = .(reporting_level, within)])
  stopifnot(nrow(check) == nrow(linked), all(is.finite(check$calculated)))
  if (round == "2021") {
    matches <- extra[linked, on = public_keys]
    stopifnot(nrow(matches) == nrow(extra), all(is.finite(matches$mean)),
              all(abs(matches$survey_mean_ppp / matches$mean - 1) <= TOLERANCE))
  }
}
