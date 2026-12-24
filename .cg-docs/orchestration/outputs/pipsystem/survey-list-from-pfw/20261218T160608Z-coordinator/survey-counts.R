# December 17 pilot and December 18 inventory. Read only, aggregate output.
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

# Test selection against inventory entries only. A listed candidate is not
# evidence that a comparison mean has been computed.
candidate_rows <- pc[, .(country_code, surveyid_year, survey_acronym,
                         welfare_type, module, pip_id)]
candidate_rows[, `:=`(
  stage = "inventory", status = "listed", reason = NA_character_,
  has_file = NA, n_published = 0L
)]
selection <- survey_results(eligible, candidate_rows)
print(selection[, .N, by = .(module, reason)])
stopifnot(nrow(selection) == nrow(eligible),
          !anyDuplicated(selection, by = LINE_KEYS),
          selection[is.na(module), .N] == by_survey[candidates == 0L, .N])

# A historical master row does not prove that the current reader can open it.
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
print(located[, .N, by = .(store, current)])
print(located[is.na(store), .N, by = module])
print(record[, .N, by = .(kind, alias)])

# Check actual saved versions, including Table Maker, against the pilot log.
log_path <- file.path(connect_pip_share(KILO_SHARE), KILO_FOLDER,
                      "m3-install-groupdata", "process-saves.csv")
receipts <- fread(log_path)
expected <- eligible[country_code %in% pilot]
verified <- located[receipts, on = .(pip_id, module, store, version_id),
                    nomatch = NULL]
stopifnot(nrow(verified) == nrow(receipts), all(verified$current),
          !anyDuplicated(verified$pip_id),
          all(verified$store == clean_store(verified$module)),
          all(verified$country_code %in% pilot))
calculator <- verified[store == "pip_pc"]
for (grouped in c(FALSE, TRUE)) {
  wanted <- expected[is_group == grouped]
  saved <- calculator[(module == "GROUP") == grouped]
  print(c(grouped = grouped, expected = nrow(wanted), saved = nrow(saved),
          missing = wanted[!saved, on = LINE_KEYS, .N],
          extra = saved[!wanted, on = LINE_KEYS, .N]))
  stopifnot(!anyDuplicated(saved, by = LINE_KEYS),
            !nrow(wanted[!saved, on = LINE_KEYS]),
            !nrow(saved[!wanted, on = LINE_KEYS]))
}
print(verified[, .N, by = .(module, store)])

# Check the saved area labels. Never infer a national mean from two areas.
groups <- calculator[module == "GROUP"][expected[is_group == TRUE],
                                      on = LINE_KEYS]
groups[, areas := vapply(seq_len(.N), function(i) {
  data <- read_saved(stores[["pip_pc"]], pip_id[i])
  stopifnot(identical(stamp::st_hash_obj(data), content_hash[i]))
  paste(sort(unique(tolower(as.character(data$area)))), collapse = "+")
}, character(1L))]
groups[areas == "", areas := "unlabelled"]
print(groups[, .N, by = .(reporting_level, areas)])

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
all_entries <- unique(available[, .(
  country_code = toupper(Country_code), surveyid_year = as.integer(Year),
  survey_acronym = toupper(Survey_acronym), module = toupper(Module),
  available = data_available %in% "Yes"
)])
all_hits <- all_entries[unmatched, on = SURVEY_KEYS]
print(all_hits[, .N, by = .(is_group, use_bin, module, available)])
stopifnot(nrow(unmatched) == 16L, all(!all_hits$available),
          uniqueN(all_hits[module != "ALL"], by = LINE_KEYS) == 16L)

# A reference match only, not a comparison of newly produced means.
output <- file.path(dirname(root), "pip_ingestion_pipeline/pc_data",
                    "output-tfs-sync/ITSES-POVERTYSCORE-DATA")
reference_keys <- c(LINE_KEYS, "reporting_year", "reporting_level")
for (round in c("2017", "2021")) {
  vintage <- paste0("20260922_", round, "_01_02_PROD")
  reference <- fst::read_fst(
    file.path(output, vintage, "estimations", "survey_means.fst"),
    columns = c(reference_keys, "survey_mean_ppp"), as.data.table = TRUE
  )
  reference <- key_columns(reference)
  reference[, `:=`(
    welfare_type = welfare_type_name(welfare_type),
    reporting_level = tolower(reporting_level)
  )]
  found <- reference[, .(
    hits = .N, usable = sum(is.finite(survey_mean_ppp))
  ), by = reference_keys][eligible, on = reference_keys]
  print(c(round = as.integer(round), rows = nrow(reference),
          matched = found[hits == 1L & usable == 1L, .N],
          absent = found[is.na(hits), .N],
          ambiguous = found[hits > 1L, .N],
          missing_mean = found[hits == 1L & usable == 0L, .N]))
  print(found[, .N, by = .(is_group, hits)])
  stopifnot(nrow(found) == 2542L, all(found$hits == 1L), all(found$usable == 1L))
}

# Compare the local release calculation to stored historical observations.
library(glue)
checkout <- fread("tools/pipsys/packages.csv")[package == "pipdata", mac_path]
source(file.path(path.expand(checkout), "R", "pd_deflation.R"))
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
  stats <- rbindlist(lapply(seq_len(nrow(target)), function(i) {
    item <- target[i]
    file <- file.path(cache, vintage, paste0(item$cache_id, ".fst"))
    cols <- c("welfare", "weight", "ppp", "cpi", "bc_lcu", "welfare_lcu",
              "welfare_ppp", "survey_id", "cache_id", "reporting_level")
    x <- fst::read_fst(file, columns = cols, as.data.table = TRUE)
    same_area <- tolower(x$reporting_level) == item$reporting_level
    stopifnot(all(x$survey_id == item$survey_id),
              all(x$cache_id == item$cache_id))
    price <- x$ppp * x$cpi
    minimum <- if (year == "2017") 0.25 else 0.28
    bound <- minimum * price
    data <- data.table(welfare_lcu = x$welfare)
    set(data, j = paste0("cpi", year), value = x$cpi)
    set(data, j = paste0("ppp_", year, "_01_02"), value = x$ppp)
    converted <- get_welfare_ppp(data, year)[[1L]]
    # Only compare a whole-survey mean where the requested area is explicit.
    mean_ok <- NA
    if (any(same_area)) {
      average <- weighted.mean(converted[same_area], x$weight[same_area])
      mean_ok <- abs(average / item$survey_mean_ppp - 1) <= 0.0001
    }
    data.table(
      group = item$is_group, observations = nrow(x),
      below = sum(x$welfare < bound),
      at_floor = sum(abs(x$welfare_ppp - minimum) < 1e-12),
      threshold = all(abs(bound - x$bc_lcu) < 1e-9),
      local_ok = all(abs(pmax(x$welfare, bound) - x$welfare_lcu) < 1e-9),
      ppp_ok = all(abs(converted - x$welfare_ppp) < 1e-9),
      mean_ok = mean_ok
    )
  }))
  print(year)
  print(stats[, .(surveys = .N, rows = sum(observations),
                  lower = sum(below), equal = sum(at_floor)),
              by = .(group, threshold, local_ok, ppp_ok, mean_ok)])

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
    x <- read_saved("pip_repository/pc_data/surveys", item$pip_id)
    stopifnot(identical(stamp::st_hash_obj(x), item$content_hash_data))
    data <- data.table(welfare_lcu = x$welfare)
    set(data, j = paste0("cpi", year), value = item$cpi)
    set(data, j = paste0("ppp_", year, "_01_02"), value = item$ppp)
    converted <- get_welfare_ppp(data, year)[[1L]]
    before <- weighted.mean(x$welfare, x$weight) / (item$cpi * item$ppp)
    after <- weighted.mean(converted, x$weight)
    threshold <- if (year == "2017") 0.25 else 0.28
    raised <- x$welfare < threshold * item$cpi * item$ppp
    data.table(
      same_source = all(same), same_versions = all(same[1:2]),
      same_module = same[3], same_collection = same[4],
      before_pct = 100 * (before / item$survey_mean_ppp - 1),
      after_pct = 100 * (after / item$survey_mean_ppp - 1),
      change = after - before, raised = sum(raised),
      before_ok = abs(before / item$survey_mean_ppp - 1) <= 0.0001,
      after_ok = abs(after / item$survey_mean_ppp - 1) <= 0.0001
    )
  }))
  print(year)
  print(checks[, .(surveys = .N, raised = sum(raised),
                   changed = sum(raised > 0), max_increase = max(change)),
               by = .(same_source, same_versions, same_module, same_collection,
                      before_ok, after_ok)])
}

# Diagnostic only. This earlier comparison names the six years to retest.
# It never supplies a rule or a price to the calculation.
prior_report <- file.path(".cg-docs/orchestration/outputs/pipsystem",
                          "real-data-release-run-20261207-test",
                          "20261210T173111Z-colombia-49/handoff.md")
history <- grep("^\\| [12][0-9]{3} \\| .* \\| -?[0-9.]+ \\| (PASS|FAIL) \\|$",
                readLines(prior_report), value = TRUE)
previous <- tstrsplit(history, "|", fixed = TRUE)
old <- data.table(reporting_year = as.numeric(previous[[2]]),
                  gap = as.numeric(previous[[4]]),
                  previous_fail = trimws(previous[[5]]) == "FAIL")
stopifnot(nrow(old) == 26L, !anyDuplicated(old$reporting_year))
comparison <- checks[cases$country_code == "COL"]
comparison[, reporting_year := cases[country_code == "COL", reporting_year]]
comparison <- comparison[old, on = "reporting_year"]
print(comparison[, .(surveys = .N, lowest_before = min(before_pct),
                     highest_before = max(before_pct),
                     max_abs_after = max(abs(after_pct)),
                     reproduced = sum(abs(before_pct - gap) <= 5e-7)),
                 by = .(previous_fail, before_ok, after_ok)])
