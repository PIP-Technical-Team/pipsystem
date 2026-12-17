# Synthetic data of the four GROUP areas that missed the gdm mean, with the
# installed wbpip ("before") or the fix branch ("after"). Aggregates only.
which_code <- commandArgs(TRUE)[1]
setwd("/Users/acastanedaa/Developer/pip/pipsystem")
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
use_main_library()
pf <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pf))
options(pipfun.main_dir = pf)
pipfun::setup_working_release(
  release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE
)
suppressMessages(library(data.table))
if (which_code == "after") {
  suppressMessages(
    devtools::load_all("/Users/acastanedaa/Developer/pip/wbpip", quiet = TRUE)
  )
}
synth_fun <- get("sd_create_synth_vector", envir = asNamespace("wbpip"))
gdm <- as.data.table(pipload::load_aux_data("gdm", verbose = FALSE))

areas <- data.table(
  id = c("CHN_1990_CRHS-CUHS_V01_M_V01_A_GMD_GROUP",
         "CHN_1993_CRHS-CUHS_V01_M_V01_A_GMD_GROUP",
         "COL_1980_ENH_V01_M_V01_A_GMD_GROUP",
         "COL_1989_ENH_V01_M_V01_A_GMD_GROUP"),
  urban = c(0L, 0L, NA, NA)
)

gini <- function(x) {
  x <- sort(x)
  n <- length(x)
  return(sum((2 * seq_len(n) - n - 1) * x) / (n^2 * mean(x)))
}

rows <- lapply(seq_len(nrow(areas)), function(i) {
  id <- areas$id[i]
  parts <- strsplit(id, "_")[[1]]
  dt <- as.data.table(pipload::load_dlw_data(id_name = id, verbose = FALSE))
  if (!is.na(areas$urban[i])) dt <- dt[urban == areas$urban[i]]
  level <- if (is.na(areas$urban[i])) NULL else "rural"
  svy <- gdm[toupper(country_code) == parts[1] &
               as.integer(year) == as.integer(parts[2])]
  if (!is.null(level)) svy <- svy[tolower(reporting_level) == level]
  stopifnot(nrow(svy) == 1L)
  daily_mean <- svy$survey_mean_lcu * 12 / 365
  pts <- wbpip::gd_clean_data(
    dt[, .(welfare, weight)],
    welfare = "welfare", population = "weight", gd_type = 5, quiet = TRUE
  )
  s <- synth_fun(
    welfare = pts$welfare, population = pts$weight,
    mean = daily_mean, nobs = 1e5
  )
  data.table(
    area = paste(parts[1], parts[2], if (is.null(level)) "national" else level),
    code = which_code,
    gdm_daily_mean = round(daily_mean, 4),
    synth_mean = round(mean(s$welfare), 4),
    gap_pct = round(100 * (mean(s$welfare) / daily_mean - 1), 3),
    median = round(median(s$welfare), 4),
    gini = round(gini(s$welfare), 5),
    not_positive = sum(!is.finite(s$welfare) | s$welfare <= 0)
  )
})
out <- rbindlist(rows)
print(out)
fwrite(out, file.path(
  "/private/tmp/claude-502/-Users-acastanedaa-Developer-pip-pipsystem",
  "74c9471a-2470-47f2-be50-af0787386018/scratchpad",
  paste0("ba-", which_code, ".csv")
))
