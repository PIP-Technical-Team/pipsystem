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

# Where a script's own output goes (stage times, conditions, comparisons). A
# path that starts with "m3-" (a task folder, such as m3-working-version/)
# goes to kilo_temp, the shared folder for temporary files. Needs
# connect_pip_share() from experiments/one-survey/local-root.R.
kilo_temp_path <- function(path) {
  if (!startsWith(path, "m3-")) {
    return(path)
  }
  root <- connect_pip_share("wbgmsddg001.wb.ad.worldbank.org/povcalnet")
  file.path(root, "01.personal/wb384996/temp/kilo_temp", path)
}
