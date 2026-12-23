source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/setup.R")
tp <- Sys.getenv("TP", P)
source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/helper-fixed.R")
ex <- parse(paste0(P,"test-pd-run-pipeline.R")); for (e in ex) if (!(is.call(e) && identical(e[[1]], quote(test_that)))) eval(e, globalenv())
show <- function(f, r) { print(c4_pipeline_units(r$result)[, .(stage, entity_id, status, why=sapply(reason_codes,paste,collapse=","))]); if (length(r$result$errors)) print(lapply(r$result$errors, `[[`, "message")); print(f$master[, .(survey_id=substr(survey_id,1,22), pip_id, data=!is.na(version_id_data), meta=!is.na(version_id_metadata), defl=!is.na(version_id_deflated), deflated)]) }
test_that("x", { for (path in c("retry","back")) { cat("\n=====", path, "\n")
  f <- c4_pipeline_fixture(); old <- copy(f$inv); id <- f$inv$survey_id[1]; new <- sub("V01_M","V02_M",id)
  f$inv[1, `:=`(survey_id=new, vermast="v02", content_hash="new", latest_version_id="new", Checksum="new")]
  cat("--- new version fails\n"); r <- c4_pipeline_run(f, recoverable_stage="clean", recoverable_entity=new); show(f, r)
  if (path=="back") f$inv <- old
  cat("--- second run\n"); r <- c4_pipeline_run(f); show(f, r)
  cat("--- third run\n"); r <- c4_pipeline_run(f); print(table(c4_pipeline_units(r$result)$status))
  rel <- pipload::pip_read("pip_release_inventory", alias=f$aliases[["pip_inv"]], verbose=FALSE); print(nrow(rel)); print(all(!is.na(rel$version_id_deflated)))
}})
