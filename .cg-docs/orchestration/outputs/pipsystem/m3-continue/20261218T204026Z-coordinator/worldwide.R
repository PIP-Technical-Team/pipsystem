# Check identity and coverage only, without claiming a new mean. Run from
# pipsystem after resolving the active input address (see checks.md).
here <- dirname(sub("^--file=", "", grep(
  "^--file=", commandArgs(), value = TRUE
)))
source(file.path(here, "inventory.R"))
source("tools/release-run/get-published.R")
reference_keys <- c(LINE_KEYS, "reporting_year", "reporting_level")
public_keys <- setdiff(reference_keys, "surveyid_year")
folder <- file.path(dirname(root), "pip_ingestion_pipeline/pc_data",
                    "output-tfs-sync/ITSES-POVERTYSCORE-DATA")
historical <- fst::read_fst(
  file.path(folder, "20260922_2021_01_02_PROD/estimations/survey_means.fst"),
  columns = c(reference_keys, "survey_mean_ppp"), as.data.table = TRUE
) |> key_columns()
historical[, `:=`(
  welfare_type = welfare_type_name(welfare_type),
  reporting_level = tolower(reporting_level)
)]
setnames(historical, "survey_mean_ppp", "mean")
print(c(reference_rows = nrow(historical),
        surveys = nrow(eligible),
        duplicated_public_keys = eligible[, .N, by = public_keys][N > 1L, .N]))

# These are two references from the same date, never new estimates.
public <- public_survey_means()
details <- reference_summary("1bf08b2e775cc226", pfw_pin$version_id, public)
print(details)
stopifnot(details[metric == "public PIP version", value] == M3_PUBLIC_VERSION)
archive <- historical[eligible, on = reference_keys]
stopifnot(nrow(archive) == nrow(eligible), all(is.finite(archive$mean)))
counts <- public[, .(references = .N), by = public_keys]
comparison <- counts[archive, on = public_keys]
comparison[is.na(references), references := 0L]
comparison[public, on = public_keys, published := i.mean]
comparison[references != 1L, published := NA_real_]
comparison[, gap := abs(mean / published - 1)]
print(public[, .(rows = .N, countries = uniqueN(country_code)),
             by = .(read_date, public_version)])
print(c(extra = public[!eligible, on = public_keys, .N],
        shared_keys = eligible[, .N, by = public_keys][N > 1L, .N]))
print(comparison[, .(
  surveys = .N, missing = sum(references == 0L),
  ambiguous = sum(references > 1L), usable = sum(is.finite(gap)),
  above_tolerance = sum(gap > TOLERANCE, na.rm = TRUE)
), by = .(pilot_country = country_code %in% pilot, is_group)])
stopifnot(!anyDuplicated(eligible, by = public_keys),
          nrow(comparison) == nrow(eligible))

# Count the existing file candidates plus the gaps. Without a new release
# record none of these inventory entries can have a comparison result.
detail <- pc[eligible, on = LINE_KEYS]
detail[, `:=`(
  has_file = FALSE, stage = "inventory", status = "NOT RUN",
  reason = "inventory only", store = NA_character_
)]
pins <- data.table(pip_id = character(), version_id = character())
means <- copy(pins)
means[, `:=`(ppp_column = character(), mean = numeric())]
for (include_year in c(TRUE, FALSE)) {
  reference <- if (include_year) historical else public
  lines <- status_means_lines(detail, pins, means, reference)
  results <- survey_results(eligible, lines)
  results[possible, on = LINE_KEYS, reason := fifelse(
    i.type_match, "possible download only", "listed unavailable"
  )]
  print(c(full_key = include_year, lines = nrow(lines),
          matched = lines[n_published == 1L & is.finite(published), .N],
          duplicate_reference = lines[n_published > 1L, .N]))
  print(results[, .N, by = .(module, status, reason)])
  summary <- status_summary(results, surveys = TRUE)
  stopifnot(nrow(results) == 2542L, !anyDuplicated(results, by = LINE_KEYS),
            all(results$status == "NOT RUN"), !anyNA(results$reason),
            results[reason == "listed unavailable", .N] == 16L,
            results[reason == "possible download only", .N] == 221L,
            summary[metric == "NOT RUN share", value] == 1)
  stopifnot(all(lines$n_published == 1L), all(is.finite(lines$published)),
            !length(status_problems(eligible, results, TRUE)))
}
