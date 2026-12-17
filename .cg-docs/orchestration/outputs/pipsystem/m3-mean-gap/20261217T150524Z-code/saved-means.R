# Mean of each saved synthetic GROUP file against its gdm mean.
# Read-only: reads the pip_pc store and gdm, prints aggregates only.
setwd("/Users/acastanedaa/Developer/pip/pipsystem")
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
use_main_library()
pf <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pf))
options(pipfun.main_dir = pf)
pipfun::setup_working_release(
  release = "20261207",
  identity = "TEST",
  main_dir = pf,
  verbose = FALSE
)
suppressMessages(library(data.table))

cat("wbpip", packageDescription("wbpip")$RemoteSha, "\n")

gdm <- as.data.table(pipload::load_aux_data("gdm", verbose = FALSE))
store <- file.path(pf, "pip_repository", "pc_data", "surveys")
ids <- sub("\\.qs2$", "", grep("_GROUP\\.qs2$", list.files(store), value = TRUE))

rows <- lapply(ids, function(id) {
  dt <- as.data.table(qs2::qs_read(file.path(store, paste0(id, ".qs2"), paste0(id, ".qs2"))))
  parts <- strsplit(id, "_")[[1]]
  svy <- gdm[toupper(country_code) == parts[1] & as.integer(year) == as.integer(parts[2])]
  area_col <- intersect(c("area", "reporting_level"), names(dt))[1]
  if (is.na(area_col)) dt[, area := "national"] else dt[, area := as.character(get(area_col))]
  dt[, area := fifelse(is.na(area) | !nzchar(area), "national", tolower(area))]
  dt[, .(saved_mean = sum(welfare * weight) / sum(weight)), by = area][
    , gdm_daily := vapply(area, function(a) {
      m <- svy[tolower(reporting_level) == a]
      if (!nrow(m) && nrow(svy) == 1L) m <- svy
      if (nrow(m) == 1L) m$survey_mean_lcu * 12 / 365 else NA_real_
    }, numeric(1))][
    , `:=`(id = id, gap_pct = round(100 * (saved_mean / gdm_daily - 1), 4))]
})
tab <- rbindlist(rows, fill = TRUE)
setcolorder(tab, c("id", "area"))
options(width = 200)
print(tab, nrows = 200)
cat("areas:", nrow(tab), " max |gap| %:", max(abs(tab$gap_pct), na.rm = TRUE),
    " NA gaps:", sum(is.na(tab$gap_pct)), "\n")
