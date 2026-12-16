# Mean gap of synthetic GROUP data, by area and Lorenz model.
# Read-only: reads survey files and gdm, prints aggregates only.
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

cat("wbpip", as.character(packageVersion("wbpip")),
    packageDescription("wbpip")$RemoteSha, "\n")

gdm <- as.data.table(pipload::load_aux_data("gdm", verbose = FALSE))
dlw_dir <- pipfun::get_pip_folders(folder = "dlw_data", verbose = FALSE)
files <- toupper(list.files(dlw_dir))
files <- files[grepl("_GROUP\\.", files) &
                 grepl("^(COL|JPN|BGD|CHN)_", files)]
ids <- sort(unique(sub("\\.[A-Z0-9]+$", "", files)))
# Latest master and alternative version per survey, as pipdata picks.
ids <- data.table(id = ids)[, key := sub("_V[0-9]+_M_V[0-9]+_A_.*$", "", id)][
  order(id), .SD[.N], by = key]$id
print(ids)
cat("GROUP files found:", length(ids), "\n")

gap_pct <- function(synth, daily_mean) {
  100 * (mean(synth$welfare) / daily_mean - 1)
}

one_area <- function(points, daily_mean) {
  ff <- wbpip:::create_functional_form_lq(points$welfare, points$weight)
  coef_q <- wbpip:::regres(ff, is_lq = TRUE)$coef
  kv <- wbpip:::gd_lq_key_values(coef_q[1], coef_q[2], coef_q[3])
  valid_q <- wbpip::check_curve_validity_lq(
    coef_q[1], coef_q[2], coef_q[3], kv
  )
  ffb <- wbpip:::create_functional_form_lb(points$welfare, points$weight)
  coef_b <- wbpip:::regres(ffb, is_lq = FALSE)$coef
  valid_b <- wbpip:::check_curve_validity_dist_lb(
    coef_b[1], coef_b[2], coef_b[3]
  )
  synth <- function(model) {
    tryCatch(
      wbpip:::sd_create_synth_vector(
        welfare = points$welfare,
        population = points$weight,
        mean = daily_mean,
        nobs = 1e5,
        selected_model = model
      ),
      error = function(e) NULL
    )
  }
  s_auto <- synth(NULL)
  s_q <- synth("q")
  s_b <- synth("b")
  chosen <- if (is.null(s_auto)) NA_character_ else
    if (isTRUE(all.equal(s_auto$welfare, s_q$welfare))) "q" else "b"
  data.table(
    chosen = chosen,
    gap_q = if (is.null(s_q)) NA_real_ else gap_pct(s_q, daily_mean),
    gap_b = if (is.null(s_b)) NA_real_ else gap_pct(s_b, daily_mean),
    A_plus_C = unname(coef_q[1] + coef_q[3]),
    e_q = kv$e,
    q_valid = valid_q$is_valid,
    b_valid = valid_b$is_valid,
    q_bad_rows = if (is.null(s_q)) NA_integer_ else
      sum(!is.finite(s_q$welfare) | s_q$welfare <= 0),
    b_bad_rows = if (is.null(s_b)) NA_integer_ else
      sum(!is.finite(s_b$welfare) | s_b$welfare <= 0)
  )
}

rows <- lapply(ids, function(id) {
  parts <- strsplit(id, "_")[[1]]
  dt <- as.data.table(pipload::load_dlw_data(id_name = id, verbose = FALSE))
  # Area as in pipdata add_area.pipgd (R/pd_dlw_clean.R:539-570).
  if ("urban" %in% names(dt)) {
    dt[, area := fcase(urban == 1, "urban", urban == 0, "rural",
                       is.na(urban), "national", default = "")]
  } else if (!"area" %in% names(dt)) {
    dt[, area := ""]
  }
  # gd_type: the file's, else gdm's (pipdata pd_fill_gd_type).
  svy <- gdm[toupper(country_code) == parts[1] &
               as.integer(year) == as.integer(parts[2])]
  gd_type <- if ("gd_type" %in% names(dt)) unique(dt$gd_type) else
    unique(toupper(svy$gd_type))
  gd_type <- as.numeric(sub("T0", "", toupper(gd_type)))
  out <- lapply(unique(dt$area), function(a) {
    level <- if (!nzchar(a)) "national" else a
    m <- svy[tolower(reporting_level) == level]
    if (!nzchar(a) && !nrow(m) && nrow(svy) == 1L) m <- svy
    if (nrow(m) != 1L || length(gd_type) != 1L) {
      return(data.table(id = id, area = level, note = "no single mean/type"))
    }
    pts <- wbpip::gd_clean_data(
      dt[area == a, .(welfare, weight)],
      welfare = "welfare", population = "weight",
      gd_type = gd_type, quiet = TRUE
    )
    res <- tryCatch(
      one_area(pts, m$survey_mean_lcu * 12 / 365),
      error = function(e) data.table(note = conditionMessage(e))
    )
    cbind(data.table(id = id, area = level, gd_type = gd_type,
                     n_points = nrow(pts)), res)
  })
  rbindlist(out, fill = TRUE)
})
tab <- rbindlist(rows, fill = TRUE)
tab[, id := sub("_V[0-9]+_M_V[0-9]+_A_GMD_GROUP$", "", id)]
num <- c("gap_q", "gap_b", "A_plus_C", "e_q")
tab[, (num) := lapply(.SD, round, 3), .SDcols = num]
options(width = 200)
print(tab, nrows = 500)
fwrite(tab, "/private/tmp/claude-502/-Users-acastanedaa-Developer-pip-pipsystem/74c9471a-2470-47f2-be50-af0787386018/scratchpad/gap-all.csv")
