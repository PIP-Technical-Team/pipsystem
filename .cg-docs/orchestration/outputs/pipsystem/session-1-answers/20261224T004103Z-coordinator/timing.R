# From pipsystem on this Mac, with the test installation of stamp first.
# Use a new task folder. Only synthetic rows enter the store.
stopifnot(
  packageDescription("stamp")$RemoteSha ==
    "71a137bc36d8a23080d334462b36ca66a916a7e7"
)
source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
root <- kilo_temp_path("m3-session1-20261224T004103Z")
dir.create(root, showWarnings = FALSE)
stamp::st_init(root, alias = "session1", verbose = FALSE)

n <- 20L
pieces <- lapply(seq_len(n), function(i) {
  data.table::data.table(
    survey = sprintf("example-%03d", i),
    reporting_level = "national",
    ppp_year = c(2011L, 2017L, 2021L),
    mean = i + c(0.25, 0.5, 0.75)
  )
})
together <- data.table::rbindlist(pieces)

# Warm up the writer before either measurement.
warm <- stamp::st_save(
  together, "together-001.qs2", alias = "session1", verbose = FALSE
)
if (is.null(warm$version_id)) rlang::abort(warm$error)

measure <- function(objects, prefix) {
  files <- sprintf("%s-%03d.qs2", prefix, seq_along(objects))
  write_time <- system.time({
    stamp::st_batch_start("session1")
    versions <- vapply(seq_along(objects), function(i) {
      receipt <- stamp::st_save(
        objects[[i]], files[i], alias = "session1", verbose = FALSE
      )
      if (is.null(receipt$version_id)) rlang::abort(receipt$error)
      receipt$version_id
    }, character(1))
    stamp::st_batch_finish()
  })
  read_time <- system.time({
    loaded <- lapply(seq_along(objects), function(i) {
      stamp::st_load(
        files[i], version = versions[i], alias = "session1", verbose = FALSE
      )
    })
  })
  stopifnot(identical(data.table::rbindlist(loaded), together))
  elapsed <- c(write = unname(write_time["elapsed"]),
               read = unname(read_time["elapsed"]))
  print(rbind(seconds = elapsed, per_file = elapsed / length(objects)))
}

measure(list(together), "combined")
measure(pieces, "separate")
