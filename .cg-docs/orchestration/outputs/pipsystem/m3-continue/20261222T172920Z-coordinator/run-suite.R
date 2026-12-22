# Full stamp tests from source, on the release library for the other packages.
# Made-up data only. Usage, from pipsystem: TMPDIR=<scratch> \
#   Rscript --vanilla run-suite.R <stamp folder> <results.rds>
source("tools/release-run/main-library.R"); use_main_library()
arguments <- commandArgs(trailingOnly = TRUE)
results <- testthat::test_local(
  arguments[[1L]], reporter = "silent", stop_on_failure = FALSE,
  load_package = "source"
)
saveRDS(results, arguments[[2L]])
all <- as.data.frame(results)
cat("blocks", nrow(all), "| checks", sum(all$nb), "| failed", sum(all$failed),
    "| errors", sum(all$error), "| warnings", sum(all$warning),
    "| skipped", sum(all$skipped), "\n")
bad <- all[all$failed > 0 | all$error | all$skipped,
           c("file", "test", "failed", "error", "skipped")]
print(bad, right = FALSE, row.names = FALSE)
