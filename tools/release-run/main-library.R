# Where the main-branch PIP packages live on this computer, and how to use them.
# The PIP packages come from this library. Other packages (data.table,
# collapse, ...) come from the libraries that follow it.

main_library <- local({
  arch    <- if (R.version$arch == "aarch64") "arm64" else R.version$arch
  version <- paste(R.version$major, sub("\\..*", "", R.version$minor), sep = ".")

  # The user's folder for the files of applications. On Windows it is not in
  # Documents, which OneDrive may copy.
  applications <- if (.Platform$OS.type == "windows") {
    normalizePath(Sys.getenv("LOCALAPPDATA"), winslash = "/", mustWork = TRUE)
  } else {
    path.expand("~/Library/Application Support")
  }

  file.path(applications, "pipsystem/R", arch, version, "main")
})

use_main_library <- function() {
  other_libraries <- c(
    file.path(dirname(main_library), "dev"),
    path.expand(Sys.getenv("R_LIBS_USER")),
    .libPaths()
  )
  other_libraries <- other_libraries[dir.exists(other_libraries)]

  .libPaths(unique(c(main_library, other_libraries)))

  # The same libraries for every session that this one starts: R opens several
  # to install a package. They would read the user's startup files (.Rprofile
  # and .Renviron), which can put a library with an older stamp first. So they
  # get these libraries and an empty file in place of the two. The settings of
  # .Renviron are not lost: this session has read them and passes them on.
  empty_file <- tempfile("no-startup-file-")
  file.create(empty_file)
  Sys.setenv(
    R_LIBS         = paste(.libPaths(), collapse = .Platform$path.sep),
    R_PROFILE_USER = empty_file,
    R_ENVIRON_USER = empty_file
  )

  invisible(.libPaths())
}

# Where a script's own output goes (stage times, conditions, comparisons). A
# path that starts with "m3-" (a task folder, such as m3-working-version/)
# goes to kilo_temp, the shared folder for temporary files. Its address is
# private: it is in the file .pip-kilo-temp, which Git ignores. Needs
# read_pip_main() from experiments/one-survey/local-root.R.
kilo_temp_path <- function(path) {
  if (!startsWith(path, "m3-")) {
    return(path)
  }
  file.path(read_pip_main(".", settings_file = ".pip-kilo-temp"), path)
}
