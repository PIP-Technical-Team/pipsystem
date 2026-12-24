# Made-up store only. Without any damage or rebuild: copy a file's folder by hand, save at the copy. Whose history grows?
source("tools/release-run/main-library.R"); use_main_library(); pkgload::load_all("/Users/acastanedaa/Developer/pub-Rpackages/stamp", quiet=TRUE)
r <- tempfile(); st_init(r, verbose=FALSE); suppressMessages(st_opts(versioning="content", retain_versions=Inf))
st_save(1L,"sub/x.rds",verbose=FALSE); old <- st_save(2L,"sub/x.rds",verbose=FALSE)$version_id
fs::dir_copy(file.path(r,"sub/x.rds"), file.path(r,"x.rds"))
new <- st_save(3L,"x.rds",verbose=FALSE)$version_id
cat("UNDAMAGED: latest of sub/x.rds is its own save:", identical(st_latest("sub/x.rds"), old), "| is the save of the copy:", identical(st_latest("sub/x.rds"), new), "| files listed:", nrow(.st_catalog_read()$artifacts), "\n")
