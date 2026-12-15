# Tests of tools/release-run/survey-status.R on synthetic tables (plan C4).
# Every value below is made up in this file; none comes from a survey.
#
# From the pipsystem root:
#   Rscript --no-init-file tests/release-run/test-survey-status.R

suppressPackageStartupMessages(library(testthat))
source("tools/release-run/survey-status.R")


# ---- Synthetic release -----------------------------------------------------

# Surveys in scope. AAA 2010 has both welfare types and an ALL file beside
# GPWG; AAA 2012 is reported for 2013 (reporting year differs from the
# survey year); BBB has HIST and BIN; CCC is a GROUP survey; DDD has GPWG
# beside HIST.
make_scope <- function() {
  data.table(
    country_code    = c("AAA", "AAA", "AAA", "BBB", "CCC", "DDD"),
    surveyid_year   = c(2010L, 2010L, 2012L, 2015L, 2016L, 2018L),
    survey_acronym  = c("HS", "HS", "HS", "LFS", "GS", "ES"),
    welfare_type    = c("income", "consumption", "income", "income",
                        "consumption", "consumption"),
    reporting_year  = c(2010, 2010, 2013, 2015, 2016, 2018),
    reporting_level = "national",
    is_group        = c(FALSE, FALSE, FALSE, FALSE, TRUE, FALSE)
  )
}

make_valid <- function() {
  data.table(
    country_code   = c("AAA", "AAA", "AAA", "BBB", "BBB", "CCC", "DDD",
                       "DDD"),
    surveyid_year  = c(2010L, 2010L, 2012L, 2015L, 2015L, 2016L, 2018L,
                       2018L),
    survey_acronym = c("HS", "HS", "HS", "LFS", "LFS", "GS", "ES", "ES"),
    module         = c("GPWG", "ALL", "GPWG", "HIST", "BIN", "GROUP",
                       "GPWG", "HIST")
  )
}

make_saved <- function() {
  saved <- data.table(
    country_code   = c("AAA", "AAA", "AAA", "AAA", "AAA", "BBB", "BBB",
                       "CCC", "DDD", "DDD"),
    surveyid_year  = c(2010L, 2010L, 2010L, 2010L, 2012L, 2015L, 2015L,
                       2016L, 2018L, 2018L),
    survey_acronym = c("HS", "HS", "HS", "HS", "HS", "LFS", "LFS", "GS",
                       "ES", "ES"),
    welfare_type   = c("income", "consumption", "income", "consumption",
                       "income", "income", "income", "consumption",
                       "consumption", "consumption"),
    module         = c("GPWG", "GPWG", "ALL", "ALL", "GPWG", "HIST", "BIN",
                       "GROUP", "GPWG", "HIST"),
    pip_id         = c("AAA_2010_HS_INC_GPWG", "AAA_2010_HS_CON_GPWG",
                       "AAA_2010_HS_INC_ALL", "AAA_2010_HS_CON_ALL",
                       "AAA_2012_HS_INC_GPWG",
                       "BBB_2015_LFS_INC_HIST", "BBB_2015_LFS_INC_BIN",
                       "CCC_2016_GS_CON_GROUP", "DDD_2018_ES_CON_GPWG",
                       "DDD_2018_ES_CON_HIST")
  )
  saved[, `:=`(store = clean_store(module), version_id = "v1")]
  return(saved[])
}

no_conditions <- function() {
  data.table(
    country_code = character(), surveyid_year = integer(),
    survey_acronym = character(), welfare_type = character(),
    module = character(), severity = character(), message = character()
  )
}

# Each recorded mean has a newer saved version beside it (v2) that the
# release record does not name; v2 is 50% higher, so reading it would FAIL.
make_means <- function() {
  ids <- make_saved()$pip_id
  recorded <- c(10, 20, 10, 20, 30, 40, 40, 60, 50, 50)
  rbindlist(list(
    data.table(pip_id = ids, version_id = "v1",
               ppp_column = PPP_COLUMN, mean = recorded),
    data.table(pip_id = ids, version_id = "v2",
               ppp_column = PPP_COLUMN, mean = recorded * 1.5),
    data.table(pip_id = ids, version_id = "v1",
               ppp_column = "welfare_ppp_2017_01_02", mean = 999)
  ))
}

make_record_means <- function() {
  data.table(pip_id = make_saved()$pip_id, version_id = "v1")
}

# Published rows: AAA 2012 is published under reporting year 2013; DDD has
# no published row.
make_published <- function() {
  data.table(
    country_code    = c("AAA", "AAA", "AAA", "BBB"),
    reporting_year  = c(2010, 2010, 2013, 2015),
    survey_acronym  = c("HS", "HS", "HS", "LFS"),
    welfare_type    = c("income", "consumption", "income", "income"),
    reporting_level = "national",
    mean            = c(10.0005, 20, 30, 40)
  )
}

processing_lines <- function(conditions = no_conditions()) {
  status_processing_lines(
    make_scope(), make_valid(), make_saved(), conditions
  )
}

means_lines <- function(published = make_published()) {
  status_means_lines(
    processing_lines(), make_record_means(), make_means(), published
  )
}


# ---- Modules ---------------------------------------------------------------

test_that("clean_store() sends ALL to Table Maker and the rest to PC", {
  expect_identical(
    clean_store(c("ALL", "GPWG", "HIST", "BIN", "GROUP")),
    c("pip_tm", "pip_pc", "pip_pc", "pip_pc", "pip_pc")
  )
})


# ---- Processing ------------------------------------------------------------

test_that("a correct processing table passes", {
  lines <- processing_lines()
  expect_length(status_problems(make_scope(), lines, means_mode = FALSE), 0L)
})

test_that("GPWG beside HIST gives a line for each module", {
  lines <- processing_lines()
  expect_setequal(lines[country_code == "DDD", module], c("GPWG", "HIST"))
})

test_that("an ALL file is saved in pip_tm and GPWG in pip_pc", {
  lines <- processing_lines()
  aaa <- lines[country_code == "AAA" & surveyid_year == 2010L &
                 welfare_type == "income"]
  expect_identical(aaa[module == "ALL", store], "pip_tm")
  expect_identical(aaa[module == "GPWG", store], "pip_pc")
  expect_identical(aaa$status, c("saved", "saved"))
})

test_that("HIST and BIN give one line each", {
  lines <- processing_lines()
  expect_setequal(lines[country_code == "BBB", module], c("HIST", "BIN"))
})

test_that("a survey with both welfare types gives a line for each", {
  lines <- processing_lines()
  expect_setequal(
    lines[country_code == "AAA" & surveyid_year == 2010L, welfare_type],
    c("income", "consumption")
  )
})

test_that("a saved GROUP file is saved in pip_pc with its version", {
  lines <- processing_lines()
  expect_identical(lines[country_code == "CCC", status], "saved")
  expect_identical(lines[country_code == "CCC", store], "pip_pc")
  expect_identical(lines[country_code == "CCC", version_id], "v1")
})

test_that("only a version held by its module's store counts as saved", {
  master <- make_saved()
  setnames(master, "version_id", "version_id_data")
  master[, store := NULL]
  # The shared list writes INC and CON.
  master[, welfare_type := fifelse(welfare_type == "income", "INC", "CON")]
  stores <- make_saved()[, .(pip_id, store, version_id)]
  # GROUP: the shared list still points to an older version, from before
  # the stores by purpose; the pip_pc store does not hold it.
  master[module == "GROUP", version_id_data := "v-old"]
  # HIST of BBB: the version sits in the wrong store.
  stores[pip_id == "BBB_2015_LFS_INC_HIST", store := "pip_tm"]

  saved <- saved_from_master(master, stores, c("AAA", "BBB", "CCC", "DDD"))

  expect_false("CCC_2016_GS_CON_GROUP" %in% saved$pip_id)
  expect_false("BBB_2015_LFS_INC_HIST" %in% saved$pip_id)
  expect_identical(nrow(saved), 8L)
  expect_setequal(saved$welfare_type, c("income", "consumption"))
  expect_setequal(
    saved[module == "ALL", unique(store)], "pip_tm"
  )
})

test_that("a saved line with no version fails the tool", {
  lines <- processing_lines()
  lines[country_code == "CCC", version_id := NA_character_]
  expect_match(
    status_problems(make_scope(), lines, means_mode = FALSE),
    "no store or version"
  )
})

test_that("a survey with no valid file is NOT RUN with that reason", {
  scope <- rbindlist(list(make_scope(), data.table(
    country_code = "EEE", surveyid_year = 2019L, survey_acronym = "XS",
    welfare_type = "income", reporting_year = 2019,
    reporting_level = "national", is_group = FALSE
  )))
  lines <- status_processing_lines(
    scope, make_valid(), make_saved(), no_conditions()
  )
  expect_identical(lines[country_code == "EEE", reason], NO_FILE_REASON)
  expect_identical(lines[country_code == "EEE", stage], "listed")
})

test_that("a process condition gives the reason of a file not saved", {
  saved <- make_saved()[pip_id != "AAA_2012_HS_INC_GPWG"]
  conditions <- data.table(
    country_code = "AAA", surveyid_year = 2012L, survey_acronym = "HS",
    welfare_type = NA_character_, module = NA_character_,
    severity = "error", message = "no gdm mean for area 'urban'"
  )
  lines <- status_processing_lines(
    make_scope(), make_valid(), saved, conditions
  )
  line <- lines[country_code == "AAA" & surveyid_year == 2012L]
  expect_identical(line$status, "NOT RUN")
  expect_identical(line$stage, "validated")
  expect_identical(line$reason, "no gdm mean for area 'urban'")
})

test_that("a condition on a saved file becomes a note", {
  conditions <- data.table(
    country_code = "AAA", surveyid_year = 2012L, survey_acronym = "HS",
    welfare_type = "income", module = "GPWG",
    severity = "warning", message = "no PCE value"
  )
  lines <- processing_lines(conditions)
  line <- lines[country_code == "AAA" & surveyid_year == 2012L]
  expect_identical(line$status, "saved")
  expect_identical(line$note, "no PCE value")
})

test_that("a file not saved with no reason fails the tool", {
  saved <- make_saved()[pip_id != "AAA_2012_HS_INC_GPWG"]
  lines <- status_processing_lines(
    make_scope(), make_valid(), saved, no_conditions()
  )
  expect_match(
    status_problems(make_scope(), lines, means_mode = FALSE),
    "with no reason"
  )
})

test_that("a survey in scope with no line fails the tool", {
  lines <- processing_lines()[country_code != "CCC"]
  expect_match(
    status_problems(make_scope(), lines, means_mode = FALSE),
    "have no line"
  )
})

test_that("a status outside the allowed ones fails the tool", {
  lines <- processing_lines()
  lines[1L, status := "done"]
  expect_match(
    status_problems(make_scope(), lines, means_mode = FALSE),
    "do not add up"
  )
})


# ---- Stage times -----------------------------------------------------------

test_that("stage times need a start and an end for validate and process", {
  times <- data.table(
    stage = c("validate", "process"),
    start = as.POSIXct(c("2026-12-15 08:00", "2026-12-15 08:10")),
    end   = as.POSIXct(c("2026-12-15 08:05", NA))
  )
  expect_match(times_problems(times), "process has no start or end")
  expect_match(times_problems(times[stage == "validate"]), "process")
  times[2L, end := as.POSIXct("2026-12-15 09:10")]
  expect_length(times_problems(times), 0L)
})

test_that("the summary gives minutes per survey-module group", {
  times <- data.table(
    stage = "process",
    start = as.POSIXct("2026-12-15 08:00"),
    end   = as.POSIXct("2026-12-15 08:16")
  )
  lines <- processing_lines()
  summary <- status_summary(lines, times)
  value <- summary[metric == "minutes per survey-module group: process", value]
  expect_equal(value, round(16 / nrow(lines), 2L))
})


# ---- Means -----------------------------------------------------------------

test_that("a correct means table passes", {
  lines <- means_lines()
  expect_length(status_problems(make_scope(), lines, means_mode = TRUE), 0L)
})

test_that("the mean is read at the recorded version, not the newest", {
  lines <- means_lines()
  line <- lines[pip_id == "AAA_2012_HS_INC_GPWG"]
  expect_equal(line$mean, 30)
  expect_identical(line$status, "PASS")
})

test_that("the 2021 PPP column is compared, not another round", {
  lines <- means_lines()
  expect_false(any(lines$mean == 999, na.rm = TRUE))
})

test_that("a reporting year that differs from the survey year matches", {
  lines <- means_lines()
  line <- lines[pip_id == "AAA_2012_HS_INC_GPWG"]
  expect_equal(line$n_published, 1L)
})

test_that("both welfare types match their own published row", {
  lines <- means_lines()
  expect_identical(
    lines[country_code == "AAA" & surveyid_year == 2010L &
            module == "GPWG", status],
    c("PASS", "PASS")
  )
})

test_that("a gap within 0.01% is PASS and beyond is FAIL", {
  lines <- means_lines()
  # 10 against 10.0005 is a gap of 0.005%.
  expect_identical(lines[pip_id == "AAA_2010_HS_INC_GPWG", status], "PASS")
  published <- make_published()
  published[1L, mean := 10.002]
  lines <- means_lines(published)
  line <- lines[pip_id == "AAA_2010_HS_INC_GPWG"]
  expect_identical(line$status, "FAIL")
  expect_match(line$reason, "differs from the published mean")
  expect_length(status_problems(make_scope(), lines, means_mode = TRUE), 0L)
})

test_that("a line with no published row is FAIL, no published mean", {
  lines <- means_lines()
  line <- lines[pip_id == "DDD_2018_ES_CON_GPWG"]
  expect_identical(line$status, "FAIL")
  expect_identical(line$reason, "no published mean")
})

test_that("a saved file with no recorded mean is NOT RUN", {
  lines <- status_means_lines(
    processing_lines(),
    make_record_means()[pip_id != "BBB_2015_LFS_INC_BIN"],
    make_means(),
    make_published()
  )
  line <- lines[pip_id == "BBB_2015_LFS_INC_BIN"]
  expect_identical(line$status, "NOT RUN")
  expect_identical(line$reason, "no mean in the release record")
})

test_that("a line matching two published rows fails the tool", {
  published <- rbindlist(list(make_published(), make_published()[4L]))
  lines <- means_lines(published)
  expect_match(
    status_problems(make_scope(), lines, means_mode = TRUE),
    "more than one published row",
    all = FALSE
  )
})

test_that("a PASS beyond 0.01% fails the tool", {
  lines <- means_lines()
  lines[pip_id == "DDD_2018_ES_CON_GPWG", `:=`(
    status = "PASS", relative_gap = 0.5
  )]
  expect_match(
    status_problems(make_scope(), lines, means_mode = TRUE),
    "beyond 0.01%",
    all = FALSE
  )
})

test_that("a FAIL with no reason fails the tool", {
  lines <- means_lines()
  lines[pip_id == "DDD_2018_ES_CON_GPWG", reason := NA_character_]
  expect_match(
    status_problems(make_scope(), lines, means_mode = TRUE),
    "with no reason"
  )
})

test_that("the summary gives the FAIL share and counts by reason", {
  lines <- means_lines()
  summary <- status_summary(lines)
  fails <- sum(lines$status == "FAIL")
  expect_equal(
    summary[metric == "FAIL share", value],
    round(fails / nrow(lines), 4L)
  )
  # DDD GPWG, DDD HIST and CCC GROUP have no published row.
  expect_equal(summary[metric == "reason: no published mean", value], 3)
})

cat("All survey-status tests passed.\n")
