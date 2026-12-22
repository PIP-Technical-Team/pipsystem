# Made-up files in temporary folders only; stamp itself is not changed.
# What stops stamp from accepting its own records through another address?
# Usage, from pipsystem:
#   Rscript --vanilla address-causes.R <folder with stamp's source at b975f9a>
source("tools/release-run/main-library.R")
use_main_library()
options(cli.default_handler = function(...) NULL, warn = 1)
suppressMessages(pkgload::load_all(
  commandArgs(trailingOnly = TRUE)[[1L]], quiet = TRUE, helpers = FALSE
))
ns <- asNamespace("stamp")
st_opts(store_file_hash = TRUE)
say <- function(label, ...) cat(sprintf("%-62s", label), ..., "\n")

part <- function(x) list(
  hash = digest::digest(x, "sha256"), algorithm = "sha256", schema = "demo-v1"
)
request <- function(root, file, parents = list(), code = "v1") list(
  schema = 1L, path = file.path(root, file), root = !length(parents),
  parents = parents, required_components = "calculation",
  components = list(calculation = part(code)), semantic_schema = NULL,
  semantic = list(), format = "rds"
)
plan <- function(...) {
  all <- list(...)
  st_plan_rebuild(vapply(all, `[[`, "", "path"), include_targets = TRUE,
                  requests = all)
}
build <- function(...) st_rebuild(plan(...), rebuild_fun = function(path, parents)
  list(x = data.frame(id = 1:3), format = "rds"))
decision <- function(p) paste(p$decision, p$reason, collapse = " | ")
why <- function(r, alias) {
  d <- .st_execution_decide(r, alias)
  paste0(d$decision, " ", d$reason, if (nzchar(d$msg)) paste0(" (", d$msg, ")"))
}
new_id <- function() basename(tempfile("s"))
base <- normalizePath(tempfile("address-causes-"), mustWork = FALSE)
dir.create(base)
base <- normalizePath(base)
store <- function(name, alias = new_id()) {
  root <- file.path(base, name)
  dir.create(root, showWarnings = FALSE)
  st_init(root, alias = alias, verbose = FALSE)
  list(root = root, alias = alias)
}
move <- function(from, to) {
  stopifnot(file.rename(file.path(base, from), file.path(base, to)))
}
record <- function(s, file) {
  found <- .st_execution_records(file, s$alias)
  found[[length(found)]]
}

cat("\n1. The same request saved in two folders: which parts differ?\n")
a <- store("one"); b <- store("two")
for (s in list(a, b)) build(request(s$root, "p.rds"))
pin <- function(s) list(list(path = file.path(s$root, "p.rds"),
                             version_id = st_latest("p.rds", alias = s$alias)))
for (s in list(a, b)) build(request(s$root, "c.rds", pin(s)))
ra <- record(a, "c.rds"); rb <- record(b, "c.rds")
flat <- function(x) unlist(x, use.names = TRUE)
fa <- flat(ra); fb <- flat(rb)
differ <- names(fa)[fa != fb[names(fa)]]
say("fields that differ:", paste(differ, collapse = ", "))

cat("\n2. The same store after a move to another address\n")
move("one", "one-moved")
a2 <- store("one-moved")
say("request, no parent:", why(request(a2$root, "p.rds"), a2$alias))
say("request, one parent:", why(request(a2$root, "c.rds", pin(a2)), a2$alias))
move("one-moved", "one")
say("moved back to the first address:",
    why(request(a$root, "c.rds", pin(a)), a$alias))

cat("\n3. A file saved without a request, with a parent (full address too)\n")
q <- store("plain")
p1 <- st_save(1:3, "p.rds", alias = q$alias, verbose = FALSE)
st_save(4:6, "b.rds", alias = q$alias, verbose = FALSE,
        parents = list(list(path = p1$path, version_id = p1$version_id)))
as_parent <- function(s) request(s$root, "c.rds", list(list(
  path = file.path(s$root, "b.rds"),
  version_id = st_latest("b.rds", alias = s$alias))))
say("used as a parent, same address:", why(as_parent(q), q$alias))
st_save(7:9, "p.rds", alias = q$alias, verbose = FALSE)
say("st_is_stale(b) after p changed, same address:",
    st_is_stale("b.rds", alias = q$alias))
move("plain", "plain-moved")
q2 <- store("plain-moved")
say("used as a parent, other address:", why(as_parent(q2), q2$alias))
say("st_is_stale(b) after p changed, other address:", tryCatch(
  st_is_stale("b.rds", alias = q2$alias),
  error = function(e) paste("ERROR", conditionMessage(e))))

cat("\n4. Two addresses for one folder in one session (a link stands in for a\n",
    "  drive letter against a network address)\n", sep = "")
real <- store("real"); build(request(real$root, "a.rds"))
link <- file.path(base, "link"); stopifnot(file.symlink(real$root, link))
say("store opened by one address, file named by the other:",
    why(request(link, "a.rds"), real$alias))
l <- store("link")
say("store opened and file named by the other address:",
    why(request(link, "a.rds"), l$alias))

cat("\n5. Capital letters: Windows records paths in lower case\n")
w <- store("Windows")
own <- ns$.st_normalize_path
testthat::with_mocked_bindings(
  build(request(w$root, "COL_2010.rds")),
  .st_normalize_path = function(path) tolower(own(path)), .package = "stamp"
)
saved <- jsonlite::read_json(list.files(file.path(w$root), "receipt.json",
  recursive = TRUE, full.names = TRUE, all.files = TRUE)[[1L]])
say("path inside the store, as recorded:", saved$artifact$path)
say("same address, read with capitals:",
    why(request(w$root, "COL_2010.rds"), w$alias))

cat("\n6. The R version in the digests\n")
core <- .st_request_core(ra$request)
old_r <- "/Library/Frameworks/R.framework/Versions/4.5-arm64/Resources"
files <- file.path(base, c("core.rds", "core-r45.bin", "grown.bin", "run.R"))
saveRDS(core, files[[1L]], version = 2L)
grown <- quote({
  x <- list()
  for (i in 1:5) x[[paste0("name", i)]] <- paste0("value", i)
  y <- character()
  for (i in 1:5) y[i] <- paste0("v", i)
  x$y <- y
  x
})
writeLines(c(
  sprintf("x <- readRDS('%s')", files[[1L]]),
  sprintf("writeBin(serialize(x, NULL, version = 2L), '%s')", files[[2L]]),
  paste(c("g <-", deparse(grown)), collapse = "\n"),
  sprintf("writeBin(serialize(g, NULL, version = 2L), '%s')", files[[3L]]),
  "cat(R.version.string)"
), files[[4L]])
said <- system2("env", c(
  paste0("R_HOME=", old_r), paste0("R_SHARE_DIR=", old_r, "/share"),
  paste0("R_INCLUDE_DIR=", old_r, "/include"), paste0("R_DOC_DIR=", old_r, "/doc"),
  file.path(old_r, "bin/exec/R"), "--vanilla", "--slave", "-f", files[[4L]]
), stdout = TRUE)
bytes <- function(f) readBin(f, "raw", file.size(f))
sip <- secretbase::siphash13
now <- serialize(core, NULL, version = 2L); then <- bytes(files[[2L]])
say(paste("same request, digest equal in", said, "and this R:"),
    identical(sip(now), sip(then)))
say("  equal without the 14-byte header:",
    identical(sip(now[-(1:14)]), sip(then[-(1:14)])))
g_now <- serialize(eval(grown), NULL, version = 2L); g_then <- bytes(files[[3L]])
say("list and names grown one by one, equal without the header:",
    identical(sip(g_now[-(1:14)]), sip(g_then[-(1:14)])))
# stamp's own functions, run as if by R 4.5.1 (the Windows computer's version).
as_r451 <- function(name) {
  place <- new.env(parent = ns)
  place$serialize <- function(object, connection, ...) {
    out <- base::serialize(object, connection, ...)
    out[7:10] <- as.raw(c(0L, 4L, 5L, 1L))
    out
  }
  copy <- ns[[name]]
  environment(copy) <- place
  copy
}
for (case in list(".st_request_id", ".st_execution_validate_pin")) {
  v <- store(new_id())
  mocks <- stats::setNames(list(as_r451(case)), case)
  do.call(testthat::with_mocked_bindings, c(
    list(quote(invisible(build(request(v$root, "a.rds"))))), mocks,
    list(.package = "stamp")))
  say(paste("saved with R 4.5.1's bytes in", case),
      why(request(v$root, "a.rds"), v$alias))
}

cat("\n7. Does the address tell one store from another?\n")
foreign <- function(kind) {
  x <- store("same-place")
  r <- request(x$root, "a.rds")
  if (kind == "failure") {
    st_record_outcome("a.rds", "failed", r, alias = x$alias, failure = list(
      class = "deterministic", message = "made-up"))
  } else build(r)
  out <- file.path(base, paste0("taken-", kind)); move("same-place", basename(out))
  # Another store at the same address, with the same file name.
  y <- store("same-place", x$alias)
  st_save(data.frame(id = 1:3), "a.rds", alias = y$alias, verbose = FALSE)
  dir <- .st_execution_path("a.rds", y$alias)$storage_dir
  from <- sub(y$root, out, dir, fixed = TRUE)
  for (item in c("executions", "current-execution.json")) {
    file.copy(file.path(from, item), dir, recursive = TRUE)
  }
  answer <- why(r, y$alias)
  unlink(y$root, recursive = TRUE)
  answer
}
say("success record copied in from another store:", foreign("success"))
say("failure record copied in from another store:", foreign("failure"))

cat("\n8. Deleting old versions (retention) when the catalog holds another address\n")
k <- store("keep")
build(request(k$root, "p.rds"))
build(request(k$root, "c.rds", pin(k)))
st_save(data.frame(id = 9L), "p.rds", alias = k$alias, verbose = FALSE)
all_files <- function() {
  d <- suppressMessages(
    st_prune_versions(policy = 1, dry_run = TRUE, alias = k$alias)
  )
  paste(d$reason[grepl("p.rds", d$artifact_path)], collapse = ",")
}
say("version of p that c's record needs, catalog has this address:", all_files())
catalog <- .st_catalog_read(alias = k$alias)
data.table::set(catalog$artifacts, j = "path", value = sub(
  k$root, "//server/share/keep", catalog$artifacts$path, fixed = TRUE))
.st_catalog_write(catalog, alias = k$alias)
say("same, catalog written through another address:", all_files())
kept <- st_versions("p.rds", alias = k$alias)$version_id
folders <- function() sum(dir.exists(vapply(kept, function(id)
  as.character(.st_version_dir("p.rds", id, k$alias)), "")))
before <- folders()
try(suppressWarnings(st_prune_versions(policy = 1, dry_run = FALSE,
                                       alias = k$alias)), silent = TRUE)
say("  versions of p on disk before and after a real prune:", before, folders())
unlink(base, recursive = TRUE)
