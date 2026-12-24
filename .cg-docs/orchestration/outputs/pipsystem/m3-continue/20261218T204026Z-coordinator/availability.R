here <- dirname(sub("^--file=", "", grep(
  "^--file=", commandArgs(), value = TRUE
)))
source(file.path(here, "inventory.R"))
stopifnot(nzchar(Sys.getenv("KILO_READ")))
log_path <- file.path(Sys.getenv("KILO_READ"), "release-run-20261207",
                      "download-2.log")
events <- readLines(log_path, warn = FALSE)
denied <- events[grepl("Not subscribed", events, fixed = TRUE) &
                 grepl("674", events, fixed = TRUE)]
names_denied <- regmatches(denied, regexpr(
  "[A-Za-z]{3}_[0-9]{4}_[-A-Za-z_0-9]+[.]dta", denied, ignore.case = TRUE
)) |> toupper()
absent <- available[data_available == "No", .(
  country_code = toupper(Country_code), surveyid_year = as.integer(Year),
  survey_acronym = toupper(Survey_acronym), module = toupper(Module),
  denied = toupper(FileName) %in% names_denied
)]
stopifnot(length(unique(names_denied)) == 32L, nrow(absent) == 32L,
          setequal(toupper(available[data_available == "No", FileName]),
                   names_denied))
joined <- absent[unmatched, on = SURVEY_KEYS]
print(joined[, .(entries = .N, refused = sum(denied),
                 surveys = uniqueN(.SD, by = LINE_KEYS)), by = module])
print(c(countries = uniqueN(joined$country_code),
        missing_surveys = uniqueN(joined, by = LINE_KEYS),
        extra_files = nrow(absent[!unmatched, on = SURVEY_KEYS])))
stopifnot(all(joined$denied), nrow(unmatched) == 16L,
          uniqueN(joined[module != "ALL"], by = LINE_KEYS) == 16L)
