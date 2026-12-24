# Two-stamp reuse check, stamp hash plan (2026-12-19) step 3.
#
# Phase A runs today's stamp (release library, df67ba4) with pipdata at
# 97507a8. It builds the invented pipeline fixtures of the pipdata tests,
# runs the pipeline once with force, and saves the fixture and the list of
# every stored version.
#
# Phase B puts the new stamp (feat/hash-r-version-free) first on the library
# path and loads the changed pipdata (feat/hash-method-v2). It reopens the
# same stores and checks that a method change alone rewrites nothing:
#   1. a normal run reuses every unit and writes no version;
#   2. every stored file, saved again unchanged through pipdata's save
#      receipt, is skipped and names the stored version;
#   3. a forced run reruns the same workers as phase A (it adds versions,
#      as it does with today's stamp: compare with the CONTROL run);
#   4. a changed table gives one new version, recorded as obj-v2, and saving
#      it again is skipped.
#
# Invented data only. Environment: PHASE (A or B), PKG (pipdata source to
# load), WORK (empty scratch folder, shared by both phases), L (phase B:
# library holding the new stamp). CONTROL=1 runs phase B with today's stamp
# and pipdata (on a copy of the phase A stores), to see what the harness
# writes when no hash method changes.

phase <- Sys.getenv("PHASE")
pkg <- Sys.getenv("PKG")
work <- Sys.getenv("WORK")
control <- identical(Sys.getenv("CONTROL"), "1")
stopifnot(phase %in% c("A", "B"), nzchar(pkg), nzchar(work))

source(
  "/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R"
)
use_main_library()
if (identical(phase, "B") && !control) {
  .libPaths(c(Sys.getenv("L"), .libPaths()))
}
suppressMessages(pkgload::load_all(pkg, helpers = TRUE, quiet = TRUE))

new_stamp <- "st_hash_matches" %in% getNamespaceExports("stamp")
cat(
  "phase", phase,
  "| stamp", find.package("stamp"),
  "| has st_hash_matches", new_stamp,
  "| pipdata", pkg, "| control", control, "\n"
)
stopifnot(identical(new_stamp, identical(phase, "B") && !control))

store_root <- file.path(work, "stores")
fixture_file <- file.path(work, "fixture.rds")
versions_file <- file.path(work, "versions-A.rds")
workers_file <- file.path(work, "workers-A.rds")

# Every stored version of every store, read from the catalogs.
store_versions <- function(fixture) {
  rows <- lapply(names(fixture$aliases), function(store) {
    catalog <- stamp:::.st_catalog_read(alias = fixture$aliases[[store]])
    versions <- data.table::as.data.table(catalog$versions)
    keep <- intersect(
      c("artifact_id", "version_id", "content_hash", "hash_method"),
      names(versions)
    )
    versions <- versions[, ..keep]
    versions[, store := store]
    versions
  })
  out <- data.table::rbindlist(rows, fill = TRUE)
  data.table::setorder(out, store, artifact_id, version_id)
  out
}

check <- function(ok, label) {
  cat(if (isTRUE(ok)) "PASS" else "FAIL", label, "\n")
  if (!isTRUE(ok)) {
    failures <<- c(failures, label)
  }
  invisible(ok)
}
failures <- character()

run_phase_a <- function() {
  stopifnot(!dir.exists(store_root))
  fixture <- c4_pipeline_fixture(alias_suffix = "twostamp", root = store_root)
  forced <- c4_pipeline_run(fixture, force = TRUE)
  units <- c4_pipeline_units(forced$result)
  check(all(units$status == "success"), "A forced run: every unit succeeds")
  saveRDS(fixture, fixture_file)
  saveRDS(store_versions(fixture), versions_file)
  saveRDS(forced$counters$workers, workers_file)
  versions <- readRDS(versions_file)
  cat(
    "A stored versions", nrow(versions),
    "| artifacts", data.table::uniqueN(versions, by = c("store", "artifact_id")),
    "| units", nrow(units), "\n"
  )
}

run_phase_b <- function() {
  fixture <- readRDS(fixture_file)
  versions_a <- readRDS(versions_file)
  workers_a <- readRDS(workers_file)
  for (store in names(fixture$aliases)) {
    stamp::st_init(
      root = file.path(store_root, paste0("repository-", store)),
      alias = fixture$aliases[[store]],
      verbose = FALSE
    )
  }
  withr::local_options(list(pipdata.dependency_manifest_path = store_root))

  keys <- c("store", "artifact_id", "version_id")
  same_versions <- function(label, reference = versions_a) {
    now <- store_versions(fixture)
    check(
      identical(
        now[, .(store, artifact_id, version_id, content_hash)],
        reference[, .(store, artifact_id, version_id, content_hash)]
      ),
      paste(label, "- versions, ids and hashes unchanged")
    )
    added <- now[!reference, on = keys]
    removed <- reference[!now, on = keys]
    if (nrow(added) || nrow(removed)) {
      cat(label, "- versions added", nrow(added), "removed", nrow(removed), "\n")
    }
    now
  }

  before <- same_versions("B reopen")
  if (new_stamp) {
    check(
      all(before$hash_method == "obj-v1"),
      "B reopen - versions saved by today's stamp read as obj-v1"
    )
  }

  normal <- c4_pipeline_run(fixture)
  units <- c4_pipeline_units(normal$result)
  check(all(units$status == "cached"), "B normal run - every unit reused")
  check(
    all(lengths(normal$counters$workers) == 0L),
    "B normal run - no worker ran"
  )
  same_versions("B normal run")

  # Save every stored file again, unchanged, through pipdata's exact save
  # receipt: each save must be skipped and must name the stored version.
  resaved <- data.table::rbindlist(lapply(names(fixture$aliases), function(store) {
    alias <- fixture$aliases[[store]]
    latest <- data.table::as.data.table(stamp::st_catalog_query(alias = alias))
    data.table::rbindlist(lapply(seq_len(nrow(latest)), function(i) {
      id <- fs::path_ext_remove(fs::path_file(latest$path[[i]]))
      object <- pipload::pip_read(id, alias = alias, verbose = FALSE)
      receipt <- pd_save_receipt(object, id, alias)
      data.table::data.table(
        store = store,
        id = id,
        skipped = isTRUE(receipt$skipped),
        success = isTRUE(receipt$success),
        same_version = identical(receipt$version_id, latest$version_id[[i]])
      )
    }))
  }))
  cat("B re-save: stored files", nrow(resaved), "\n")
  check(
    nrow(resaved) > 0L &&
      all(resaved$skipped & resaved$success & resaved$same_version),
    "B re-save of every stored file - skipped, verified, same version"
  )
  if (!all(resaved$skipped & resaved$success & resaved$same_version)) {
    print(resaved[!(skipped & success & same_version)])
  }
  same_versions("B re-save")

  # A forced run reruns every worker. In this harness every forced write has
  # new content, with today's stamp too (control run), so it adds versions;
  # what matters is that it adds the same number as the control.
  forced <- c4_pipeline_run(fixture, force = TRUE)
  units <- c4_pipeline_units(forced$result)
  check(all(units$status == "success"), "B forced run - every unit succeeds")
  check(
    identical(forced$counters$workers, workers_a),
    "B forced run - same workers as phase A"
  )
  forced_versions <- store_versions(fixture)
  forced_added <- forced_versions[!versions_a, on = keys]
  cat(
    "B forced run: units", nrow(units),
    "| pip_write calls", sum(unlist(forced$counters$writes)),
    "| versions added", nrow(forced_added), "\n"
  )
  saveRDS(
    forced_added[, .N, by = .(store, artifact_id)],
    file.path(work, "forced-added.rds")
  )

  # A changed table gives one new version (new stamp: obj-v2), and saving it
  # again is skipped.
  pip_id <- fixture$master$pip_id[[1L]]
  store <- pd_clean_store(pip_id)
  alias <- fixture$aliases[[store]]
  current <- pipload::pip_read(pip_id, alias = alias, verbose = FALSE)
  changed <- data.table::copy(current)
  changed[, two_stamp_marker := 1L]
  first <- pd_save_receipt(changed, pip_id, alias)
  check(
    isTRUE(first$success) && !isTRUE(first$skipped),
    "B changed table - saved as a new version"
  )
  added <- store_versions(fixture)[!forced_versions, on = keys]
  check(
    nrow(added) == 1L && identical(added$version_id, first$version_id) &&
      (!new_stamp || identical(added$hash_method, "obj-v2")),
    "B changed table - exactly one new version (new stamp: obj-v2)"
  )
  again <- pd_save_receipt(changed, pip_id, alias)
  check(
    isTRUE(again$success) && isTRUE(again$skipped) &&
      identical(again$version_id, first$version_id),
    "B changed table saved again - skipped, same version"
  )
  expected_end <- rbind(forced_versions, added)
  data.table::setorder(expected_end, store, artifact_id, version_id)
  same_versions("B end", reference = expected_end)
}

invisible(if (identical(phase, "A")) run_phase_a() else run_phase_b())
cat("phase", phase, "failures", length(failures), "\n")
if (length(failures)) quit(status = 1L)
