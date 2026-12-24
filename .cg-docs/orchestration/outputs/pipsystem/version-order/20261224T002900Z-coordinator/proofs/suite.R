a <- commandArgs(TRUE)
source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R"); use_main_library()
suppressMessages(pkgload::load_all(a[1], quiet = TRUE))
f <- sort(list.files(file.path(a[1], "tests/testthat"), "^test-.*[.]R$", full.names = TRUE))
f <- f[order(-file.size(f))]; f <- f[seq_along(f) %% 6 == as.integer(a[2])]
for (one in f) { r <- as.data.frame(testthat::test_file(one, reporter = "silent", stop_on_failure = FALSE, package = "stamp"))
  bad <- r[r$failed > 0 | r$error, ]
  cat(sprintf("SUM %d %d %d %d\n", nrow(r), sum(r$nb), sum(r$failed), sum(r$error)))
  if (nrow(bad)) cat(paste("BAD", basename(one), "|", bad$test), sep = "\n") }
