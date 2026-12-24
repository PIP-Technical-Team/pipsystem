# Read-only comparison from pipsystem. No release setup or survey writes.
# Use temporary copies of dependencies and load the two working packages.
source("experiments/one-survey/local-root.R")
folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(folder))
options(pipfun.main_dir = folder, pipdata.verbose = FALSE, width = 150)
b <- path.expand("~/Library/Application Support/pipsystem/R/arm64/4.6")
deps <- c("pipaux", "pipfun", "pipload", "wbpip", "dlw")
lib <- tempfile("deps")
dir.create(lib)
stopifnot(all(file.copy(file.path(b, "main", deps), lib, recursive = TRUE)))
.libPaths(c(lib, path.expand("~/temp/pip-runs/pipdata-repair/library"),
  file.path(b, "dev"), .libPaths()))
stopifnot(!any(endsWith(.libPaths(), "/main")))
suppressMessages({
  library(data.table)
  pkgload::load_all("../pipster", quiet = TRUE, helpers = FALSE)
  pkgload::load_all("../pipdata", quiet = TRUE, helpers = FALSE)
  invisible(loadNamespace("haven"))
})
setDTthreads(1L)
collapse::set_collapse(nthreads = 1L)

# Read existing files directly. The saved reference tables need data.table
# semantics for cleaning and metadata lookups.
read_current <- function(root, key) {
  file <- paste0(key, ".qs2")
  qs2::qs_read(file.path(folder, root, "20261207_TEST", file, file))
}
meas <- c("pfw", "gdm", "cpi", "ppp", "pop", "gdp", "pce")
aux <- lapply(setNames(meas, meas),
  function(k) read_current("aux_repository/aux_data", k))
saved <- function(k) read_current("pip_repository/pip_inventory", k)
spec <- list(spec = saved("recode_spec"), version_id = "practice")
aux <- lapply(aux, as.data.table)
raw <- file.path(folder, "dlw_repository/dlw_data")
ids <- toupper(sub("[.]qs2$", "", grep("[.]qs2$", list.files(raw), value = TRUE)))
f <- data.table(survey_id = ids, file = file.path(raw, paste0(tolower(ids),
  ".qs2"), paste0(tolower(ids), ".qs2")))
f[, c("cc", "yr", "ac", "vm", "M", "va", "A", "col",
  "mod") := tstrsplit(survey_id, "_", fixed = TRUE)]
f <- f[mod %in% c("GPWG", "BIN", "GROUP", "HIST")]
setorder(f, cc, yr, ac, mod, -vm, -va)
f <- f[, .SD[1L], by = .(cc, yr, ac, mod)]
pfw <- as.data.table(aux$pfw)
cover <- pfw[inpovcal == 1, .(cc = toupper(country_code),
  yr = as.integer(surveyid_year), ac = toupper(survey_acronym),
  wt = tolower(welfare_type), coverage = tolower(survey_coverage))]
cat(format(Sys.time(), "%H:%M:%S"), nrow(f), "files\n")

# pd_estimate_file() with the survey given instead of read
estimate_mem <- pd_estimate_file
reader <- body(estimate_mem)[[2]][[3]][[2]]
stopifnot(identical(reader[[2]][[3]][[1]], quote(pipload::pip_read)))
body(estimate_mem)[[2]][[3]][[2]][[2]][[3]] <- quote(file_data)
formals(estimate_mem) <- alist(file = , wanted = , methods = , file_data = )
environment(estimate_mem) <- asNamespace("pipdata")
wanted <- names(.PD_ESTIMATES)
methods <- setNames(rep("practice", length(wanted)), wanted)

one <- function(i) {
  row <- f[i]
  step <- "read"
  t0 <- Sys.time()
  size <- file.size(row$file)
  tryCatch(
    {
      raw_data <- qs2::qs_read(row$file)
      t1 <- Sys.time()
      rows_in <- nrow(raw_data)
      step <- "clean"
      dt <- data_to_dt(raw_data, row$survey_id)
      merged <- pd_cpfw_merge(dt, aux$pfw)
      merged <- pd_fill_gd_type(merged, aux$gdm)
      clean <- suppressMessages(pd_dlw_clean(merged, verbose = FALSE, recode_spec = spec))
      clean <- pd_synth_group_files(clean, aux$gdm)
      pd_validate_clean_output(clean)
      res <- lapply(names(clean), function(id) {
        step <<- "metadata"
        meta <- pd_aux_attr(clean[id], aux[c("cpi", "ppp", "pop", "gdp", "pce")])[[id]]
        step <<- "deflate"
        x <- clean[[id]]
        .validate_deflation_input(x)
        d <- if (inherits(x, "pipmd")) .deflation_pipmd_core(x, meta$cpi,
          meta$ppp, meta$pop) else .deflation_pipgd_core(x, meta$cpi, meta$ppp, meta$pop)
        step <<- "estimate"
        w <- tolower(attr(x, "welfare_type"))
        cov <- cover[cc == row$cc & yr == as.integer(row$yr) & ac == row$ac & wt == w, coverage][1]
        file <- data.table(pip_id = toupper(id), country_code = row$cc,
          surveyid_year = as.integer(row$yr), survey_acronym = row$ac,
          welfare_type = w, module = row$mod, coverage = cov,
          version_id_deflated = "practice")
        e <- estimate_mem(file, wanted, methods, d)
        list(type = attr(d, "distribution_type"),
          draws = if ("sim" %in% names(d)) uniqueN(d[["sim"]]) else 0L,
          values = e$values, failures = e$failures, id = toupper(id), rows = nrow(x))
      })
      list(survey_id = row$survey_id, ok = TRUE, res = res, rows_in = rows_in,
        size = size, t_read = as.numeric(t1 - t0, units = "secs"),
        t_all = as.numeric(Sys.time() - t0, units = "secs"))
    },
    error = function(e) {
      root <- pd_condition_root(e)
      list(survey_id = row$survey_id, ok = FALSE, step = step,
        message = conditionMessage(root), class = class(root)[1])
    }
  )
}
start <- Sys.time()
groups <- split(seq_len(nrow(f)), ceiling(seq_len(nrow(f)) / 200))
r <- list()
for (g in names(groups)) {
  a <- parallel::mclapply(groups[[g]], one, mc.cores = 5L, mc.preschedule = FALSE)
  cat(g, "of", length(groups), "failed", sum(!vapply(a,
    function(x) is.list(x) && isTRUE(x$ok), TRUE)), "elapsed",
    round(as.numeric(Sys.time() - start, units = "secs")), "\n")
  r <- c(r, a)
}

# Compare each numeric field on its full set of keys before comparing the
# six PFW imputed surveys against the previously retrieved public version.
ok <- Filter(function(x) isTRUE(x$ok), r)
bad <- Filter(function(x) !isTRUE(x$ok), r)
cat("raw files, ok, failed", length(r), length(ok), length(bad), "\n")
print(table(vapply(bad, function(x) paste(x$step, x$class), "")))
v <- unlist(lapply(ok, function(x) x$res), recursive = FALSE)
cat("files", length(v), "estimate failures", sum(vapply(v,
  function(y) length(y$failures), 1L)), "\n")
imps <- vapply(v, function(x) identical(x$type, "imputed"), TRUE)
ids <- vapply(v[imps], function(x) x$id, "")
print(table(vapply(v, function(x) paste(x$type, x$draws), "")))
tabs <- lapply(setNames(wanted, wanted), function(k) rbindlist(lapply(v,
  function(a) a$values[[k]])))
for (k in wanted) {
  prev <- as.data.table(saved(paste0("estimate_", k)))
  now <- tabs[[k]]
  keys <- c("pip_id", "reporting_level", "ppp_column", intersect(names(now),
    c("poverty_line", "decile")))
  vals <- switch(k,
    poverty = c("headcount", "poverty_gap", "poverty_severity", "watts"),
    decile_shares = "share",
    k
  )
  z <- merge(prev[, c(keys, vals), with = FALSE], now[, c(keys, vals),
    with = FALSE], by = keys, all = TRUE)
  z[, changed := FALSE]
  for (j in vals) {
    x <- z[[paste0(j, ".x")]]
    y <- z[[paste0(j, ".y")]]
    z[, changed := changed | is.na(x) | is.na(y) | x != y]
  }
  cat(k, nrow(prev), nrow(now), nrow(z), "unmatched", sum(!complete.cases(z)),
    "other files", uniqueN(z[!pip_id %in% ids, pip_id]), "other changed",
    uniqueN(z[!pip_id %in% ids & changed, pip_id]), "imputed changed",
    uniqueN(z[pip_id %in% ids & changed, pip_id]), "\n")
}
pub <- fread("~/temp/pip-runs/working-version/practice/world3-compare.csv")
pub <- pub[pip_id %in% ids & !is.na(published)]
cat("imputed public", nrow(pub), uniqueN(pub$pip_id), "\n")
read_estimate <- function(name) copy(tabs[[name]][ppp_column == "welfare_ppp_2021_01_02" & pip_id %in% ids])
KEYS <- c("pip_id", "country_code", "surveyid_year", "survey_acronym",
  "welfare_type", "module", "reporting_level")
lines <- readLines("tools/release-run/compare-published.R")
eval(parse(text = lines[grep("^scalars <-", lines):grep("^ours <- rbindlist", lines)]))
comp <- merge(pub[, .(pip_id, reporting_level, number, povline, published,
  before = value)], ours, by = c("pip_id", "reporting_level", "number",
  "povline"), all = TRUE)
comp[, gap := abs(value - published)]
comp[, relative := fifelse(published == 0, fifelse(gap == 0, 0, Inf),
  gap / abs(published))]
print(comp[, .(
  n = .N,
  missing = sum(is.na(relative)),
  agree = sum(relative <= 1e-4, na.rm = TRUE),
  max_pct = 100 * max(relative, na.rm = TRUE),
  gini_old_pct = 100 * max(abs(
    before[number == "gini"] / published[number == "gini"] - 1
  )),
  gini_new_pct = 100 * max(relative[number == "gini"])
), by = .(country_code, surveyid_year)])
print(comp[is.na(relative) | relative > 1e-4, .(
  country_code, surveyid_year, reporting_level, number, povline,
  published, value, relative
)])
