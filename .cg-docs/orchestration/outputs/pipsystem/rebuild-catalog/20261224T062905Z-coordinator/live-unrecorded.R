# Read-only: live files whose note names no recorded version. Totals only.
arg <- commandArgs(TRUE)
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pf <- read_pip_main("."); Sys.setenv(PIP_ROOT_DIR = dirname(pf)); options(pipfun.main_dir = pf); use_main_library()
pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp", quiet = TRUE)
pipfun::setup_working_release(release = "20261207", identity = "TEST", main_dir = pf, verbose = FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing = TRUE)
a <- arg[1]; part <- as.integer(arg[2]); parts <- as.integer(arg[3])
cat0 <- .st_catalog_read(alias = a); root <- .st_alias_get(a)$root
f <- basename(gsub("\\\\", "/", cat0$artifacts$path)); mine <- which(seq_along(f) %% parts + 1L == part)
v <- cat0$versions
r <- vapply(mine, function(i) {
  m <- tryCatch(jsonlite::read_json(.st_sidecar_path(f[i], "json", a)), error = function(e) NULL)
  if (is.null(m)) return(c("unreadable", ""))
  w <- v[artifact_id == cat0$artifacts$artifact_id[i]]
  ok <- any(w$created_at == m$created_at & w$content_hash == m$content_hash)
  c(if (ok) "recorded" else if (m$content_hash %in% w$content_hash) "unrecorded, same data" else "unrecorded, other data", substr(m$created_at, 1, 13))
}, character(2))
bad <- r[1, ] != "recorded"
cat("LIVEPART", a, part, "files", length(mine), "|", paste(names(table(r[1, ])), table(r[1, ]), collapse = "; "), "| saved at", paste(names(table(r[2, bad])), table(r[2, bad]), collapse = "; "), "\n")
