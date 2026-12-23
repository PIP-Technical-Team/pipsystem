source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/setup.R")
# save fails half way (live file replaced, version not recorded), then retried
local_mocked_bindings(log_add=function(...) NULL, .package="pipfun")
for (batch in c(FALSE,TRUE)) for (step in c(".st_copy_file",".st_catalog_record_version",".st_write_sidecar")) {
  root <- tempfile(); dir.create(root); s <- basename(root); stamp::st_init(root, alias=s, verbose=FALSE)
  v1 <- pd_save_receipt(data.table(a=1),"f",s); v2 <- pd_save_receipt(data.table(a=2),"f",s)
  if (batch) stamp::st_batch_start(s)
  bad <- local({ do.call(local_mocked_bindings, c(stats::setNames(list(function(...) stop("boom")), step), .package="stamp")); pd_save_receipt(data.table(a=1),"f",s)})
  if (batch) stamp::st_batch_finish()
  latest <- stamp::st_latest("f.qs2", alias=s)
  if (batch) stamp::st_batch_start(s)
  again <- pd_save_receipt(data.table(a=1),"f",s); skip <- pd_save_receipt(data.table(a=1),"f",s)
  if (batch) stamp::st_batch_finish()
  cat(batch, step, "| bad ok:", !bad$success, is.na(bad$version_id), "latest=v2:", latest==v2$version_id,
      "| again:", again$success, again$skipped, "new:", !again$version_id %in% c(v1$version_id,v2$version_id),
      "| skip:", skip$success, skip$skipped, skip$version_id==again$version_id,
      "| n:", nrow(stamp::st_versions("f.qs2",alias=s)), "\n")
}
# parallel workers, one save fails, one dies
root <- tempfile(); dir.create(root); s <- basename(root); stamp::st_init(root, alias=s, verbose=FALSE)
old <- pd_save_receipt(data.table(a=3),"f3",s); pd_save_receipt(data.table(a=30),"f3",s)
res <- pd_prepare_group(list(1,2,3,4), function(i) {
  if (i==4) tools::pskill(Sys.getpid(), 9)
  if (i==3) testthat::local_mocked_bindings(.st_copy_file=function(...) stop("copy"), .package="stamp")
  pd_save_receipt(data.table(a=i), paste0("f",i), s)}, 4L, s)
for (r in res) print(if (is.null(r)) "died" else c(ok=r$result$success, v=r$result$version_id, err=r$result$error))
print(c(old=old$version_id))
