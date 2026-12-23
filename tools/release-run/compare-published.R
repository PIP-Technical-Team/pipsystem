# Compare every saved estimate with the published PIP numbers.
#
# From the pipsystem root, after `estimates`:
#   Rscript --no-init-file tools/release-run/compare-published.R \
#     [--out=<file>.csv] [--version=<public version>] \
#     [--estimates=<file>.rds] [country ...]
#
# --estimates reads the tables of estimates from a file (a named list, one
# table per estimate) instead of the release's store.
#
# Without country codes it compares every country. A path that starts with m3-
# is a task folder under kilo_temp. Nothing on the pipeline drive is changed.
#
# What is compared: mean, median, Gini, mean log deviation, polarization, the
# ten decile shares, and headcount, gap, severity and Watts at each poverty
# line, all in the PPP year of the public version (2021).
#
# Which file stands for a survey: the one PFW says to use (use_microdata,
# use_bin, use_groupdata, use_imputed). Microdata are in the GPWG file or, for
# old surveys, in the HIST file. When public PIP used another kind of data
# than this release's PFW asks for (microdata instead of grouped data, or the
# reverse), a difference is expected and is counted apart.
#
# A public row is matched by country, survey, welfare type, reporting level
# and reporting year (PFW's reporting_year). A number agrees when it is within
# 0.01% of the published one, or within 1e-6 when it is a share or an index
# close to zero. Decile shares can differ a little more: when several people
# at the limit of a decile have the same welfare, the order of the rows
# decides who falls on each side.
#
# Output: one row per survey, reporting level and number (with the gap), and
# a printed summary of counts.

RELATIVE_TOLERANCE <- 1e-4
ABSOLUTE_TOLERANCE <- 1e-6
PPP_COLUMN         <- "welfare_ppp_2021_01_02"

source("tools/release-run/main-library.R")
source("tools/release-run/get-published.R")
source("experiments/one-survey/local-root.R")

arguments <- commandArgs(trailingOnly = TRUE)
flag <- function(name, default = NULL) {
  value <- grep(paste0("^--", name, "="), arguments, value = TRUE)
  if (length(value)) sub("^[^=]*=", "", value[[1L]]) else default
}
countries <- toupper(grep("^--", arguments, value = TRUE, invert = TRUE))

pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder, width = 160L)
use_main_library()
suppressPackageStartupMessages(library(data.table))
pipfun::setup_working_release(
  release = "20261207", identity = "TEST", main_dir = pipeline_folder,
  verbose = FALSE
)


# ---- Our numbers, one row per file, reporting level and number --------------

KEYS <- c(
  "pip_id", "country_code", "surveyid_year", "survey_acronym",
  "welfare_type", "module", "reporting_level"
)

estimates_file <- flag("estimates")
in_memory <- if (!is.null(estimates_file)) readRDS(estimates_file)

read_estimate <- function(name) {
  table <- if (is.null(in_memory)) {
    pipload::pip_read(
      paste0("estimate_", name), alias = "pip_inv", verbose = FALSE
    )
  } else {
    copy(in_memory[[name]])
  }
  table <- as.data.table(table)
  return(table[ppp_column == PPP_COLUMN])
}

scalars <- c("mean", "median", "gini", "mld", "polarization")
ours <- lapply(scalars, function(name) {
  read_estimate(name)[, c(KEYS, name), with = FALSE] |>
    setnames(name, "value") |>
    _[, `:=`(number = name, povline = NA_real_)]
})
deciles <- read_estimate("decile_shares")[
  , c(KEYS, "decile", "share"), with = FALSE
]
deciles[, `:=`(number = paste0("decile", decile), povline = NA_real_)]
deciles[, decile := NULL]
setnames(deciles, "share", "value")
POVERTY <- c("headcount", "poverty_gap", "poverty_severity", "watts")
poverty <- melt(
  setnames(read_estimate("poverty"), "poverty_line", "povline")[
    , c(KEYS, "povline", POVERTY), with = FALSE
  ],
  id.vars = c(KEYS, "povline"), measure.vars = POVERTY,
  variable.name = "number", value.name = "value", variable.factor = FALSE
)
ours <- rbindlist(c(ours, list(deciles, poverty)), use.names = TRUE)
if (length(countries)) {
  ours <- ours[country_code %in% countries]
}


# ---- PFW: which file stands for the survey, and its reporting year ----------

pfw <- as.data.table(pipload::load_aux_data("pfw", verbose = FALSE))
pfw <- pfw[inpovcal == 1, .(
  country_code, surveyid_year = as.integer(surveyid_year),
  survey_acronym = toupper(survey_acronym), welfare_type,
  reporting_year = as.numeric(reporting_year),
  source = fcase(
    use_imputed == 1, "imputed",
    use_groupdata == 1, "group",
    use_bin == 1, "bin",
    default = "micro"
  )
)]
ours[, `:=`(
  surveyid_year = as.integer(surveyid_year),
  survey_acronym = toupper(survey_acronym)
)]
ours <- pfw[ours, on = .(
  country_code, surveyid_year, survey_acronym, welfare_type
), nomatch = NULL]
ours[, rank := fcase(
  source %in% c("micro", "imputed") & module == "GPWG", 1L,
  source %in% c("micro", "imputed") & module == "HIST", 2L,
  source == "bin" & module == "BIN", 1L,
  source == "group" & module == "GROUP", 1L,
  source == "group" & module == "HIST", 2L
)]
ours <- ours[!is.na(rank)]
ours <- ours[
  ours[, .I[rank == min(rank)], by = .(
    country_code, surveyid_year, survey_acronym, welfare_type
  )]$V1
][, rank := NULL]


# ---- Published numbers ------------------------------------------------------

version  <- flag("version", M3_PUBLIC_VERSION)
lines    <- sort(unique(poverty$povline))
wide     <- lapply(lines, function(line) {
  public_survey_rows(povline = line, version = version)
})
PUBLIC_KEYS <- c(
  "country_code", "survey_acronym", "welfare_type", "reporting_level",
  "reporting_year"
)
other <- c(scalars, paste0("decile", 1:10))
published <- rbindlist(c(
  list(melt(
    wide[[1L]][, c(PUBLIC_KEYS, other), with = FALSE],
    id.vars = PUBLIC_KEYS, variable.name = "number",
    value.name = "published", variable.factor = FALSE
  )[, povline := NA_real_]),
  lapply(seq_along(lines), function(i) {
    melt(
      wide[[i]][, c(PUBLIC_KEYS, POVERTY), with = FALSE],
      id.vars = PUBLIC_KEYS, variable.name = "number",
      value.name = "published", variable.factor = FALSE
    )[, povline := lines[[i]]]
  })
), use.names = TRUE)
types <- wide[[1L]][, c(PUBLIC_KEYS, "distribution_type"), with = FALSE]
published[types, distribution_type := i.distribution_type, on = PUBLIC_KEYS]
if (length(countries)) {
  published <- published[country_code %in% countries]
}


# ---- Compare ----------------------------------------------------------------

by_number <- c(PUBLIC_KEYS, "number", "povline")
compared <- merge(published, ours, by = by_number, all = TRUE)
# Public PIP calls binned data micro, and China's joined grouped data
# synthetic.
compared[, other_data := !is.na(source) & !is.na(distribution_type) &
           (source == "group") != (distribution_type %in%
                                     c("group", "synthetic"))]
compared[, gap := abs(value - published)]
compared[, relative_gap := gap / abs(published)]
compared[, result := fcase(
  is.na(pip_id), "published, not ours",
  is.na(distribution_type), "ours, not published",
  is.na(value) & is.na(published), "both missing",
  is.na(value), "ours is missing",
  is.na(published), "published is missing",
  gap <= ABSOLUTE_TOLERANCE | relative_gap <= RELATIVE_TOLERANCE, "agrees",
  other_data, "other data in public PIP",
  default = "differs"
)]
setorderv(compared, by_number)

out <- flag("out")
if (!is.null(out)) {
  out <- kilo_temp_path(out)
  dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
  fwrite(compared, out)
  message("All numbers: ", nrow(compared), " rows in ", out)
}

message("Public version ", version, ", read ", Sys.Date(), ".")
message("Numbers by result:")
order_of <- c(scalars, "decile", POVERTY)
compared[, group := sub("[0-9]+$", "", number)]
print(dcast(
  compared, factor(group, order_of) ~ result, fun.aggregate = length,
  value.var = "number"
))
message("Surveys (country, survey, welfare, level, year) by kind of data:")
surveys <- compared[, .(result = fcase(
  any(result == "published, not ours"), "published, not ours",
  any(result == "ours, not published"), "ours, not published",
  all(result %in% c("agrees", "both missing")), "every number agrees",
  any(other_data), "other data in public PIP",
  result[number == "mean"][1L] == "agrees", "mean agrees, others differ",
  # The distribution is the same and only its level moved: the price index,
  # the PPP or, for grouped data, the survey mean is another one.
  all(result[number %in% c("gini", "mld", "polarization")] == "agrees"),
  "only the level differs",
  default = "mean and distribution differ"
)), by = PUBLIC_KEYS]
surveys[types, distribution_type := i.distribution_type, on = PUBLIC_KEYS]
print(dcast(
  surveys, distribution_type ~ result, fun.aggregate = length,
  value.var = "result"
))
