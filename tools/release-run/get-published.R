# Dated public reference for M3. No store setup and no survey downloads.
# Source this file to obtain the table in memory. Running it directly prints
# only counts, the date and the public release identifier.
M3_PUBLIC_VERSION <- "20260922_2021_01_02_PROD"

# Every survey row of public PIP at one poverty line (2021 PPP dollars a day):
# means, medians, inequality, decile shares and poverty.
public_survey_rows <- function(povline = 3, version = M3_PUBLIC_VERSION) {
  endpoint <- "https://api.worldbank.org/pip/v1/pip"
  response <- httr2::request(endpoint) |>
    httr2::req_url_query(
      country = "all", year = "all", povline = povline, version = version,
      fill_gaps = "false", format = "csv"
    ) |>
    httr2::req_perform()
  bytes <- httr2::resp_body_raw(response)
  rows <- utils::read.csv(text = rawToChar(bytes)) |>
    data.table::as.data.table()

  # Survey year in the public extract can be fractional. It is not the
  # year ID. Retain the reporting year and area used by survey-status.R.
  if (!nrow(rows) || !"is_interpolated" %in% names(rows) ||
      !all(rows$is_interpolated %in% FALSE)) {
    rlang::abort("Expected public PIP survey observations only.")
  }
  rows[, `:=`(
    country_code = toupper(country_code),
    survey_acronym = toupper(survey_acronym),
    welfare_type = tolower(welfare_type),
    reporting_level = tolower(reporting_level),
    reporting_year = as.numeric(reporting_year),
    public_version = version,
    read_date = as.character(Sys.Date())
  )]
  return(rows[])
}

public_survey_means <- function() {
  rows <- public_survey_rows()
  result <- rows[, .(
    country_code, survey_acronym, welfare_type, reporting_level,
    reporting_year, mean, public_version, read_date
  )]
  return(result[])
}

if (sys.nframe() == 0L) {
  source("tools/release-run/main-library.R")
  use_main_library()
  library(data.table)
  reference <- public_survey_means()
  print(reference[, .(rows = .N, countries = uniqueN(country_code),
                      missing = sum(!is.finite(mean))),
                  by = .(read_date, public_version)])
}
