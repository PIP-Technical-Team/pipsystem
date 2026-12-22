# Local folder only. Does planning an unchanged file read the file itself?
source("tools/release-run/main-library.R"); use_main_library()
base <- tempfile("size-"); dir.create(base)
stamp::st_init(base, alias = "size", verbose = FALSE)
request <- function(name) list(
  schema = 1L, path = file.path(base, name), root = TRUE, parents = list(),
  required_components = "calculation", components = list(calculation = list(
    hash = digest::digest("v1", "sha256"), algorithm = "sha256",
    schema = "demo-v1")),
  semantic_schema = NULL, semantic = list(), format = "qs2")
plan <- function(r) stamp::st_plan_rebuild(
  r$path, include_targets = TRUE, requests = list(r))
for (rows in c(1e3, 1e6, 5e6)) {
  r <- request(sprintf("f%d.qs2", as.integer(rows)))
  invisible(stamp::st_rebuild(plan(r), rebuild_fun = function(path, parents)
    list(x = data.frame(a = runif(rows), b = runif(rows)), format = "qs2")))
  invisible(plan(r))
  read <- 0
  suppressMessages(trace("st_hash_file", where = asNamespace("stamp"),
    print = FALSE, tracer = quote(assign("trips_mb", get0("trips_mb",
      .GlobalEnv, ifnotfound = 0) + file.size(path) / 1e6, .GlobalEnv))))
  trips_mb <- 0
  time <- system.time(p <- plan(r))[["elapsed"]]
  suppressMessages(untrace("st_hash_file", where = asNamespace("stamp")))
  file <- list.files(base, pattern = "^artifact$|^f.*qs2$", recursive = TRUE,
                     full.names = TRUE)
  file <- file[grepl(basename(r$path), file, fixed = TRUE) & !dir.exists(file)]
  cat(sprintf("file %.1f MB | plan %.2f s | %s | read for fingerprints %.1f MB\n",
              max(file.size(file)) / 1e6, time, p$decision, trips_mb))
}
unlink(base, recursive = TRUE)
