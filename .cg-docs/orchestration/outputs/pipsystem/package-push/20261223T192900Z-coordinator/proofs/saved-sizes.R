# Read-only: for versions saved on 2026-12-23, does the saved file have the
# size stamp recorded? Counts only. Usage: sizes2.R list | sizes2.R <alias>
source("tools/release-run/main-library.R"); source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder)); options(pipfun.main_dir = pipeline_folder, width=150L)
use_main_library(); suppressPackageStartupMessages(library(data.table))
pipfun::setup_working_release(release="20261207", identity="TEST", main_dir=pipeline_folder, verbose=FALSE)
pipdata:::.pd_register_pipeline_stores(only_missing=TRUE)
al <- as.data.table(stamp::st_alias_list()); one <- commandArgs(TRUE)[1]
if (one == "list") { cat(al$alias, sep="\n"); quit() }
root <- as.character(stamp:::.st_normalize_path(stamp:::.st_root_dir(alias=one)))
cat_ <- stamp:::.st_catalog_read(alias=one)
v <- merge(cat_$versions, cat_$artifacts[,.(artifact_id,path,latest_version_id)], by="artifact_id")[startsWith(created_at,"2026-12-23")]
if (!nrow(v)) { cat(one, ": no version of December 23\n"); quit() }
# Path inside the store, whatever address the record was written from: what
# follows the store's last two folders.
tail2 <- paste0("/", paste(tail(strsplit(root,"/")[[1]],2), collapse="/"), "/")
at <- regexpr(tail2, v$path, fixed=TRUE, ignore.case=FALSE)
v[, rel := fifelse(at>0, substring(path, at+nchar(tail2)), NA_character_)]
v[, f := mapply(function(r,i) if (is.na(r)) NA_character_ else as.character(file.path(stamp:::.st_version_dir(r,i,alias=one),"artifact")), rel, version_id)]
v[, now := unlist(parallel::mclapply(split(f, ceiling(seq_len(.N)/100)), file.size, mc.cores=4L), use.names=FALSE)]
v[, latest := version_id==latest_version_id]
bad <- v[!is.na(rel) & is.na(now)]
gone <- if (nrow(bad)) sum(!dir.exists(dirname(bad$f))) else 0L
cat(sprintf("%s: versions=%d latest=%d no_path=%d missing=%d (folder gone=%d) size_differs=%d latest_bad=%d\n", one, nrow(v), sum(v$latest), sum(is.na(v$rel)), nrow(bad), gone, sum(v$now!=v$size_bytes,na.rm=TRUE), sum(v$latest&(is.na(v$now)|v$now!=v$size_bytes))))
if (sum(is.na(v$rel))||nrow(bad)) print(v[is.na(rel)|is.na(now), .N, by=.(ext=tools::file_ext(path), root_match=!is.na(rel), depth=lengths(strsplit(path,"/")))])
