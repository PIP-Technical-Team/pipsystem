# Full pipdata tests from source, on the release library. Made-up data only.
# Usage, from pipsystem: TMPDIR=<scratch> PDM2_RUN=<scratch> \
#   Rscript --vanilla run-suite.R <pipdata folder> <results.rds>
source("tools/release-run/main-library.R"); use_main_library()
arguments <- commandArgs(trailingOnly = TRUE)
Sys.unsetenv("PIP_ROOT_DIR")
results <- testthat::test_local(
  arguments[[1L]], reporter = "silent", stop_on_failure = FALSE,
  load_package = "source"
)
saveRDS(results, arguments[[2L]])
all <- as.data.frame(results)
cat("blocks", nrow(all), "| checks", sum(all$nb), "| failed", sum(all$failed),
    "| errors", sum(all$error), "| skipped", sum(all$skipped), "\n")
bad <- all[all$failed > 0 | all$error, c("file", "test")]
print(bad, right = FALSE, row.names = FALSE)
