# Where the main-branch PIP packages live on this Mac, and how to use them.
# The PIP packages come from this library. Other packages (data.table,
# collapse, ...) come from the libraries that follow it.

main_library <- local({
  arch    <- if (R.version$arch == "aarch64") "arm64" else R.version$arch
  version <- paste(R.version$major, sub("\\..*", "", R.version$minor), sep = ".")

  path.expand(
    file.path("~/Library/Application Support/pipsystem/R", arch, version, "main")
  )
})

use_main_library <- function() {
  other_libraries <- c(
    file.path(dirname(main_library), "dev"),
    path.expand(Sys.getenv("R_LIBS_USER")),
    .libPaths()
  )
  other_libraries <- other_libraries[dir.exists(other_libraries)]

  .libPaths(unique(c(main_library, other_libraries)))

  invisible(.libPaths())
}
