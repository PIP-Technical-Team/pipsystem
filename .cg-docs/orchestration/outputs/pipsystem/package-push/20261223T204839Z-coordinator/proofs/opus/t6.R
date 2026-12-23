source("pre.R")
# a store inside a batch store, itself outside the batch
r <- new("outer"); st_init(file.path(r,"inner"), alias="inner", verbose=FALSE)
st_batch_start("outer")
cat("lock skipped for a file of a store that is not in the batch:", .st_batch_holds(.st_artifact_path("x.rds","inner")), "\n"); st_batch_finish()
# interrupt at each step of finish
for (fn in c(".st_catalog_add_entry", ".st_catalog_write", ".st_write_qs2")) {
  a <- paste0("i", make.names(fn)); new(a); b <- paste0("j", make.names(fn)); new(b)
  st_batch_start(c(a,b)); for (i in 1:3) {st_save(i, "f.rds", alias=a, verbose=FALSE); st_save(i, "f.rds", alias=b, verbose=FALSE)}
  k <- 0; ns <- asNamespace("stamp"); o <- get(fn, ns); unlockBinding(fn, ns)
  assign(fn, function(...) { k <<- k+1; if (k==2) stop("cut"); o(...) }, ns)
  e <- tryCatch(st_batch_finish(), error=function(e) "cut"); assign(fn, o, ns)
  n <- st_batch_finish(); cat(fn, e, "second try", n, nrow(st_versions("f.rds",alias=a)), nrow(st_versions("f.rds",alias=b)), .st_catalog_read(a)$artifacts$n_versions, .st_catalog_read(b)$artifacts$n_versions, "\n")
}
# snapshot where the sidecar is not visible for a moment
new("sc"); ns <- asNamespace("stamp"); o <- .st_version_commit_files
unlockBinding(".st_version_commit_files", ns)
assign(".st_version_commit_files", function(rel_path, version_id, ..., alias) { p <- .st_sidecar_path(rel_path,"json",alias=alias); file.rename(p, paste0(p,"x")); on.exit(file.rename(paste0(p,"x"), p)); o(rel_path, version_id, ..., alias=alias)}, ns)
s <- st_save(1, "f.rds", alias="sc", verbose=FALSE); print(st_versions("f.rds", alias="sc")$sidecar_format); print(list.files(st_info("f.rds", alias="sc")$snapshot_dir)); print(s$error)
# empty batch, large copy, odd names
new("e"); st_batch_start("e"); print(st_batch_finish())
f <- tempfile("ü [x] ", "/private/tmp/stamp-opus"); writeBin(as.raw(rep(1:7, 6e6)), f); con <- gzfile(paste0(f,".gz"),"wb"); writeBin(as.raw(1:100),con); close(con)
.st_copy_file(f, paste0(f,"c")); .st_copy_file(paste0(f,".gz"), paste0(f,".gzc")); print(unname(tools::md5sum(f)==tools::md5sum(paste0(f,"c")) & tools::md5sum(paste0(f,".gz"))==tools::md5sum(paste0(f,".gzc"))))
