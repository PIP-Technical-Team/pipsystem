# Local folder only. How many times does stamp touch the disk to plan or save
# one file? Counts calls to the functions that go to the file system.
source("tools/release-run/main-library.R"); use_main_library()
base <- tempfile("trips-"); dir.create(base)
stamp::st_init(base, alias = "trips", verbose = FALSE)
sha <- function(x) digest::digest(x, algo = "sha256")
request <- function(i) list(
  schema = 1L, path = file.path(base, sprintf("f%05d.rds", i)), root = TRUE,
  parents = list(), required_components = "calculation",
  components = list(calculation = list(
    hash = sha(i), algorithm = "sha256", schema = "demo-v1")),
  semantic_schema = NULL, semantic = list(), format = "rds")
plan <- function(r) stamp::st_plan_rebuild(
  vapply(r, `[[`, "", "path"), include_targets = TRUE, requests = r)
build <- function(r) stamp::st_rebuild(plan(r), rebuild_fun = function(
  path, parents) list(x = basename(path), format = "rds"))

touched <- new.env()
watch <- list(
  fs = c("file_exists", "dir_exists", "dir_create", "dir_ls", "dir_info",
         "file_info", "path_real", "file_copy", "file_move", "file_delete",
         "link_exists"),
  base = c("file.exists", "dir.exists", "file.info", "readRDS", "saveRDS",
           "normalizePath", "list.files", "readLines", "file.rename",
           "unlink", "file.copy", "readBin"),
  qs2 = c("qs_read", "qs_save"), stamp = c(".st_catalog_read", "st_hash_file")
)
for (package in names(watch)) for (name in watch[[package]]) {
  space <- asNamespace(package)
  if (!exists(name, envir = space, inherits = FALSE)) next
  local({
    key <- paste(package, name, sep = "::")
    suppressMessages(trace(name, where = space, print = FALSE, tracer =
      bquote(assign(.(key), get0(.(key), .(touched), ifnotfound = 0) + 1,
                    envir = .(touched)))))
  })
}
count <- function(label, code, n) {
  rm(list = ls(touched), envir = touched)
  force(code)
  found <- unlist(as.list(touched))
  cat("\n", label, ": ", round(sum(found) / n, 1), " calls per file\n", sep = "")
  print(round(sort(found, decreasing = TRUE)[seq_len(min(9, length(found)))] / n, 1))
}
n <- 20L
requests <- lapply(seq_len(n), request)
count("plan and save, first time", build(requests), n)
count("plan, all current", plan(requests), n)
unlink(base, recursive = TRUE)
