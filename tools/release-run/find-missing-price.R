# Find the fifth test country of M3 step 1: a country with a survey that has
# no CPI, PPP or PCE value in the release's auxiliary data.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/release-run/find-missing-price.R \
#     [--write tools/release-run/m3-test-countries.txt]
#
# Surveys in scope: the PFW rows with inpovcal == 1, one per country, survey
# year, survey acronym and welfare type (as pipdata's release record counts
# them). A value is present when the auxiliary data have at least one row for
# the survey and no row of it is NA:
#   CPI  country, survey year and acronym; CPI base year 2021
#   PPP  country; PPP version 2021_01_02 (ppp_year 2021, v1, adaptation v2)
#   PCE  country and survey year
#
# Rule (plan R1): among the countries, other than the four named ones, with
# at least one survey lacking a value, add the one with the fewest surveys
# in scope; on a tie, the first ISO3 code.
#
# The script prints the counts and stops with an error when they do not add
# up, or when the countries file it wrote does not hold the five countries.

NAMED_COUNTRIES <- c("COL", "JPN", "BGD", "CHN")
RELEASE         <- "20261207"
IDENTITY        <- "TEST"
PRICE_BASE_YEAR <- 2021L
PPP_VERSION     <- list(year = 2021L, release = "v1", adaptation = "v2")

arguments  <- commandArgs(trailingOnly = TRUE)
write_at   <- match("--write", arguments)
out_file   <- if (is.na(write_at)) NA_character_ else arguments[write_at + 1L]
if (!is.na(write_at) && is.na(out_file)) {
  stop("Give a file after --write.", call. = FALSE)
}

source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")

pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
use_main_library()

pipfun::setup_working_release(
  release  = RELEASE,
  identity = IDENTITY,
  main_dir = pipeline_folder,
  verbose  = FALSE
)

library(data.table)

load_aux <- function(measure) {
  as.data.table(pipload::load_aux_data(measure, verbose = FALSE))
}

pfw <- load_aux("pfw")
cpi <- load_aux("cpi")
ppp <- load_aux("ppp")
pce <- load_aux("pce")


# ---- Surveys in scope ------------------------------------------------------

scope <- pfw[
  inpovcal == 1,
  .(
    country_code   = toupper(as.character(country_code)),
    surveyid_year  = as.integer(surveyid_year),
    survey_acronym = toupper(as.character(survey_acronym)),
    welfare_type   = tolower(as.character(welfare_type))
  )
] |>
  unique()


# ---- Is each value present? -------------------------------------------------

# One row per key: TRUE when the key has rows and none of them is NA.
present_by_key <- function(dt, keys, value) {
  dt[, .(present = .N > 0L & !anyNA(get(value))), by = keys]
}

cpi_present <- cpi[cpi_year == PRICE_BASE_YEAR] |>
  _[, `:=`(
    country_code   = toupper(country_code),
    surveyid_year  = as.integer(year),
    survey_acronym = toupper(survey_acronym)
  )] |>
  present_by_key(
    keys  = c("country_code", "surveyid_year", "survey_acronym"),
    value = "cpi_value"
  )

ppp_present <- ppp[
  ppp_year == PPP_VERSION$year &
    release_version == PPP_VERSION$release &
    adaptation_version == PPP_VERSION$adaptation
] |>
  _[, country_code := toupper(country_code)] |>
  present_by_key(keys = "country_code", value = "ppp")

pce_present <- pce[, `:=`(
  country_code  = toupper(country_code),
  surveyid_year = as.integer(year)
)] |>
  present_by_key(keys = c("country_code", "surveyid_year"), value = "pce")

scope[, has_cpi := cpi_present[
  scope,
  on = c("country_code", "surveyid_year", "survey_acronym"),
  x.present
]]
scope[, has_ppp := ppp_present[scope, on = "country_code", x.present]]
scope[, has_pce := pce_present[
  scope,
  on = c("country_code", "surveyid_year"),
  x.present
]]
# No row at all is a missing value.
for (column in c("has_cpi", "has_ppp", "has_pce")) {
  set(scope, which(is.na(scope[[column]])), column, FALSE)
}


# ---- Counts ----------------------------------------------------------------

counts <- data.table(
  measure = c("CPI", "PPP", "PCE"),
  with    = c(sum(scope$has_cpi), sum(scope$has_ppp), sum(scope$has_pce)),
  without = c(sum(!scope$has_cpi), sum(!scope$has_ppp), sum(!scope$has_pce))
)
counts[, in_scope := nrow(scope)]

message("Surveys in scope (PFW inpovcal == 1): ", nrow(scope))
print(counts)

if (any(counts$with + counts$without != nrow(scope))) {
  rlang::abort("Counts with and without a value do not add up to the scope.")
}

scope[, lacks_one := !(has_cpi & has_ppp & has_pce)]

by_country <- scope[, .(
  surveys     = .N,
  lacking     = sum(lacks_one),
  no_cpi      = sum(!has_cpi),
  no_ppp      = sum(!has_ppp),
  no_pce      = sum(!has_pce)
), by = country_code]

lacking <- by_country[lacking > 0L]
setorder(lacking, surveys, country_code)

message(
  "Countries with a survey lacking a value: ", nrow(lacking),
  " (surveys lacking one: ", sum(lacking$lacking), ")"
)
print(lacking, nrows = 500L)


# ---- The fifth country -----------------------------------------------------

missing_named <- setdiff(NAMED_COUNTRIES, scope$country_code)
if (length(missing_named) > 0L) {
  rlang::abort(paste(
    "Named test countries with no survey in scope:",
    paste(missing_named, collapse = ", ")
  ))
}

candidates <- lacking[!country_code %in% NAMED_COUNTRIES]
if (nrow(candidates) == 0L) {
  rlang::abort("No country other than the named four lacks a value.")
}
fifth <- candidates$country_code[[1L]]
test_countries <- c(NAMED_COUNTRIES, fifth)

message("Fifth country: ", fifth)
print(scope[country_code == fifth])


# ---- Write and read back ---------------------------------------------------

if (!is.na(out_file)) {
  writeLines(test_countries, out_file)
  written <- trimws(readLines(out_file, warn = FALSE))
  written <- written[nzchar(written)]

  if (!identical(written, test_countries)) {
    rlang::abort(paste(
      "The countries file does not hold the five countries:",
      out_file
    ))
  }
  message("Wrote ", out_file, ": ", paste(written, collapse = " "))
}
