# Rebuild plan step 1 (raw downloads). Read only; counts and IDs only.
# Copy of the December 18 source-versions.R with the master pinned to
# 61e700ee7876337c (inventory.R) and the IDs of each raw pair printed.
# From pipsystem: Rscript --vanilla <this folder>/sources-4.R
here <- dirname(sub("^--file=", "", grep(
  "^--file=", commandArgs(), value = TRUE
)))
source(file.path(here, "inventory.R"))
source(file.path(here, "writer-check.R"))
validation <- read_snapshot(
  file.path("dlw_repository/dlw_metadata", test),
  "gmd_valid_inv", "931c3dbc720dd0d9"
)
valid <- validation[status == "valid" & data_available == "Yes"] |>
  key_columns()
valid[, module := toupper(module)]
listed_keys <- c(SURVEY_KEYS, "module")
candidates <- potential[compatible == TRUE]
print(c(listed_surveys = uniqueN(candidates, by = LINE_KEYS),
        with_validation = uniqueN(
          candidates[valid, on = listed_keys, nomatch = NULL], by = LINE_KEYS
        ), validation_rows = nrow(valid),
        countries = uniqueN(valid$country_code)))

# Count matched source versions on the saved list for each mismatched label.
version <- function(x) as.integer(sub("^V", "", toupper(x)))
options <- available[data_available == "Yes", .(
  country_code = toupper(Country_code), surveyid_year = as.integer(Year),
  survey_acronym = toupper(Survey_acronym), module = toupper(Module),
  primary = version(Vermast), secondary = version(Veralt)
)]
cache <- file.path(dirname(root), "pip_ingestion_pipeline/pc_data/cache/clean_survey_data")
output <- file.path(dirname(root), "pip_ingestion_pipeline/pc_data",
                    "output-tfs-sync/ITSES-POVERTYSCORE-DATA")
reference_keys <- c(LINE_KEYS, "reporting_year", "reporting_level")
# Check the exact saved downloads behind changed labels. Compare only
# aggregate counts of matching columns, without exporting any values.
dlw <- fs::path_abs(file.path(root, "dlw_repository/dlw_data"))
stamp:::.st_alias_register("dlw_data", dlw, ".stamp", fs::path(dlw, ".stamp"))
raw_input <- function(row) {
  stopifnot(nrow(row) == 1L)
  file <- basename(gsub("\\", "/", row$file_path, fixed = TRUE))
  stopifnot(toupper(file) == paste0(toupper(row$survey_id), ".QS2"))
  directory <- stamp:::.st_version_dir(
    file, row$latest_version_id, alias = "dlw_data"
  )
  input <- qs2::qs_read(file.path(directory, "artifact"), validate_checksum = TRUE)
  meta <- stamp::st_read_sidecar(
    file, alias = "dlw_data", version_id = row$latest_version_id
  )
  verified <- identical(stamp::st_hash_obj(input), row$content_hash)
  print(c(verified = verified, catalog = identical(meta$content_hash, row$content_hash),
          size = file.size(file.path(directory, "artifact")) == as.numeric(meta$size_bytes)))
  if (!verified) {
    diagnosis <- tryCatch(
      writer_check(file.path(directory, "artifact"), input, row$content_hash),
      error = function(e) "Source differs from the historical encoding."
    )
    print(diagnosis)
    return(NULL)
  }
  return(input)
}
failed <- 0L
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
  target[, survey_id := NULL]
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
    versions <- options[item, on = listed_keys, nomatch = NULL,
                        .(primary, secondary)]
    checked <- valid[item, on = listed_keys, nomatch = NULL,
                     .(primary = version(x.vermast),
                       secondary = version(x.veralt))]
    old <- c(version(origin$vermast[1L]), version(origin$veralt[1L]))
    new <- c(version(item$vermast), version(item$veralt))
    contains <- function(x, pair) {
      any(x$primary == pair[1L] & x$secondary == pair[2L])
    }
    if (year == "2021" && !identical(old, new)) {
      rows <- valid[item, on = listed_keys, nomatch = NULL]
      earlier <- rows[version(vermast) == old[1L] & version(veralt) == old[2L]]
      current <- rows[version(vermast) == new[1L] & version(veralt) == new[2L]]
      stopifnot(identical(toupper(current$survey_id), toupper(item$survey_id)))
      print(c(old_choices = nrow(earlier), current_choices = nrow(current)))
      print(rbind(earlier[, .(which = "old", survey_id, latest_version_id)], current[, .(which = "current", survey_id, latest_version_id)]))
      before <- raw_input(earlier)
      after <- raw_input(current)
      if (!is.null(before) && !is.null(after)) {
        fields <- intersect(names(before), names(after))
        equal <- vapply(fields, function(name) {
          identical(before[[name]], after[[name]])
        }, logical(1L))
        print(c(rows_equal = nrow(before) == nrow(after),
                same_fields = setequal(names(before), names(after)),
                shared_fields = length(fields), identical_fields = sum(equal)))
      } else {
        failed <<- failed + 1L
      }
    }
    data.table(
      module = item$module,
      raw_match = all(same[1:2]),
      primary_same = old[1L] == new[1L],
      secondary_same = old[2L] == new[2L],
      old_listed = contains(versions, old),
      new_listed = contains(versions, new),
      old_checked = contains(checked, old),
      new_checked = contains(checked, new)
    )
  }))
  print(year)
  print(checks[, .N, by = names(checks)])
}
stopifnot(failed == 0L)
