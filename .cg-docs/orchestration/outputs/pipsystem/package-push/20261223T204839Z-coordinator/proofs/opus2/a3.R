source("pre.R")
r <- new("s"); st_save(1,"f.rds",alias="s",verbose=FALSE)
mv <- fs::file_move; n <- 0L
f <- function(path,new_path) { if (grepl("/versions/", new_path)) { n <<- n+1L; if (n==1L) stop("[EACCES] Failed to move: permission denied") }; mv(path,new_path) }
testthat::with_mocked_bindings(file_move=f, .package="fs", { s <- st_save(2,"f.rds",alias="s",verbose=FALSE) })
cat(basename(PKG), "one refused rename of the version: ", if (is.null(s$version_id)) paste("SAVE FAILED:", s$error) else "saved", "| versions", nrow(st_versions("f.rds",alias="s")), "| live =", st_load("f.rds",alias="s",verbose=FALSE), "\n")
# size flicker
fi <- fs::file_info; k <- 0L
g <- function(path,...) { o <- fi(path,...); if (length(path)==1 && grepl("/g.rds$", path) ) { k <<- k+1L; o$size[] <- NA; o$type[] <- NA }; o }
testthat::with_mocked_bindings(file_info=g, .package="fs", { s <- st_save(7,"g.rds",alias="s",verbose=FALSE) })
cat("size unseen (", k, "calls ): version", s$version_id %||% s$error, "| size recorded", st_versions("g.rds",alias="s")$size_bytes, "\n")
s <- st_save(7,"g.rds",alias="s",verbose=FALSE); cat(" again same object: skipped", isTRUE(s$skipped), "versions", nrow(st_versions("g.rds",alias="s")),"\n")
