setwd("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem")
source("tools/release-run/main-library.R"); use_main_library()
suppressMessages(pkgload::load_all(commandArgs(TRUE)[1], quiet = TRUE, helpers = FALSE, export_all = TRUE))
data.table::setDTthreads(1L)
base <- "/Users/acastanedaa/temp/pip-runs/version-order/review/stores"
dir.create(base, showWarnings = FALSE)
clock <- "2020-01-01T00:00:00.000000Z"
assignInNamespace(".st_now_utc", function() get("clock", globalenv()), ns = "stamp")
at <- function(d) sprintf("2020-01-%02dT12:00:00.000000Z", d)
fresh <- function() { rm(list = ls(.stamp_aliases, all.names = TRUE), envir = .stamp_aliases); suppressWarnings(st_state_set(batch = NULL)); r <- tempfile("s", base); dir.create(r); suppressMessages(st_init(r, alias = "s", verbose = FALSE)); r }
sv <- function(v, day, f = "x.rds") { clock <<- at(day); suppressMessages(st_save(v, f, alias = "s", verbose = FALSE))$version_id }
quiet <- function(x) suppressWarnings(suppressMessages(x))
show <- function(tag, ids) {
  v <- quiet(st_versions("x.rds", alias = "s"))$version_id
  nm <- function(z) paste(ifelse(is.na(match(z, ids)), "?", names(ids)[match(z, ids)]), collapse = " ")
  q <- tryCatch(quiet(st_catalog_query("s")), error = function(e) NULL)
  n <- quiet(st_info("x.rds", alias = "s"))$catalog$n_versions
  cat(sprintf("%-22s versions: %-12s pointer: %-8s n_versions: %d rows: %s\n", tag, nm(v), if (is.null(q)) "ERROR" else nm(q$version_id), n, nm(.st_catalog_read("s")$versions$version_id)))
}
