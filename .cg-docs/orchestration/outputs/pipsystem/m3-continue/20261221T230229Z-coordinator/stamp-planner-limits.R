# Temporary folder only. (1) Does stamp's planner accept an input kept in
# another store? (2) Can the rows a survey uses be given as a named hash, so
# only that survey reruns? (3) How does planning time grow with files?
source("tools/release-run/main-library.R")
use_main_library()
suppressMessages(library(stamp))
message("stamp ", utils::packageDescription("stamp")$RemoteSha)
base <- tempfile("stamp-limits-"); dir.create(base)
stamp::st_opts(verify_on_load = FALSE, store_file_hash = TRUE)
for (a in c("inputs", "outputs", "scale")) {
  dir.create(file.path(base, a))
  stamp::st_init(file.path(base, a), alias = a, verbose = FALSE)
}
hash <- function(x) digest::digest(x, algo = "sha256")
part <- function(x) list(hash = hash(x), algorithm = "sha256", schema = "demo-v1")
request <- function(path, rows, code = "v1", parents = list()) list(
  schema = 1L, path = path, root = !length(parents), parents = parents,
  required_components = c("calculation", "rows_used"),
  components = list(calculation = part(code), rows_used = part(rows)),
  semantic_schema = NULL, semantic = list(), format = "rds"
)
plan <- function(reqs) stamp::st_plan_rebuild(
  vapply(reqs, `[[`, "", "path"), include_targets = TRUE, requests = reqs)
build <- function(reqs) stamp::st_rebuild(plan(reqs),
  rebuild_fun = function(path, parents) list(x = basename(path), format = "rds"))

# 1. An input in another store.
saved <- stamp::st_save(1:3, "price.rds", alias = "inputs", verbose = FALSE)
cross <- tryCatch(plan(list(request(
  file.path(base, "outputs", "a.rds"), "r1",
  parents = list(list(path = file.path(base, "inputs", "price.rds"),
                      version_id = saved$version_id))
))), error = conditionMessage)
cat("input in another store:", format(cross), "\n")

# 2. Used rows as a named hash; then a code change with a partial run.
f <- function(x) file.path(base, "outputs", paste0(x, ".rds"))
first <- list(request(f("COL"), "c1"), request(f("PER"), "p1"))
print(build(first)[, c("status", "reason")])
show <- function(label, reqs) {
  p <- plan(reqs); p$path <- basename(p$path)
  cat(label, "\n"); print(p[, c("path", "decision", "reason")])
}
show("nothing changed", first)
show("one row used by COL changed",
     list(request(f("COL"), "c2"), request(f("PER"), "p1")))
v2 <- list(request(f("COL"), "c1", "v2"), request(f("PER"), "p1", "v2"))
invisible(build(v2[1]))
show("code changed, COL already rerun", v2)

# 3. Planning time when everything is current.
s <- function(i) file.path(base, "scale", sprintf("f%05d.rds", i))
done <- 0L
for (n in c(50L, 100L, 200L, 400L)) {
  new <- lapply(seq(done + 1L, n), function(i) request(s(i), i))
  b <- system.time(build(new))[["elapsed"]]
  done <- n
  all <- lapply(seq_len(n), function(i) request(s(i), i))
  t <- system.time(p <- plan(all))[["elapsed"]]
  cat("files", n, "| added", length(new), "in", round(b, 1), "s | plan",
      round(t, 1), "s | skip", sum(p$decision == "skip"), "\n")
}
unlink(base, recursive = TRUE)
