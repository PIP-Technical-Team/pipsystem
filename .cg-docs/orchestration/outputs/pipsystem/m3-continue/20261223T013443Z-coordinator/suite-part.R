# One part of stamp's test suite; see suite-parallel.sh.
source("tools/release-run/main-library.R"); use_main_library()
a <- commandArgs(trailingOnly = TRUE)
if (nzchar(a[[5L]])) .libPaths(c(a[[5L]], .libPaths()))
files <- list.files(file.path(a[[1L]], "tests/testthat"), "^test-.*\\.R$",
                    full.names = TRUE)
# Largest files first, dealt out in turn, so the parts take similar time.
files <- files[order(-file.size(files))]
mine <- files[(seq_along(files) - 1L) %% as.integer(a[[3L]]) + 1L ==
                as.integer(a[[2L]])]
names <- sub("^test-(.*)\\.R$", "\\1", basename(mine))
results <- testthat::test_local(
  a[[1L]], filter = paste0("^(", paste(names, collapse = "|"), ")$"),
  reporter = "silent", stop_on_failure = FALSE, load_package = "source"
)
table <- as.data.frame(results)
stopifnot(setequal(unique(table$file), basename(mine)))
saveRDS(table[setdiff(names(table), "result")], a[[4L]])
