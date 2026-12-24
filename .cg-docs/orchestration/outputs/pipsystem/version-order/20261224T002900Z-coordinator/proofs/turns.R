# One turn on a made-up store: Rscript turns.R <code folder> <store> <action> <values> <seconds>
# actions: save; batch (values saved in one batch, notes given back in reverse);
# prune (value = how many to keep); prunedays (value = days); read
a <- commandArgs(TRUE)
source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R"); use_main_library()
suppressMessages(pkgload::load_all(a[1], quiet = TRUE, helpers = FALSE))
suppressWarnings(suppressMessages(st_init(a[2], alias = "s", verbose = FALSE)))
num <- function(x) as.integer(strsplit(x, ",")[[1L]])
at <- function(s) format(as.POSIXct(paste0(Sys.Date(), " 00:00:00"), tz = "UTC") + s, "%Y-%m-%dT%H:%M:%OS6Z")
if (a[3] %in% c("save", "batch")) {
  value <- num(a[4]); second <- num(a[5])
  if (a[3] == "batch") st_batch_start("s")
  for (i in seq_along(value)) {
    assignInNamespace(".st_now_utc", local({ now <- at(second[i]); function() now }), ns = "stamp")
    suppressMessages(st_save(value[i], "x.rds", alias = "s", verbose = FALSE))
  }
  if (a[3] == "batch") st_batch_finish(rev(st_batch_take()))
} else if (a[3] == "prune") { suppressMessages(st_prune_versions(policy = num(a[4]), dry_run = FALSE, alias = "s"))
} else if (a[3] == "prunedays") { suppressMessages(st_prune_versions(policy = list(days = num(a[4])), dry_run = FALSE, alias = "s"))
} else {
  id <- st_versions("x.rds", alias = "s")$version_id
  got <- vapply(id, function(i) st_load_version("x.rds", i, alias = "s", verbose = FALSE), 1L)
  q <- st_catalog_query("s")$version_id
  cat(sprintf("newest first: %-10s query: %d", paste(got, collapse = " "), got[match(q, id)]))
}
