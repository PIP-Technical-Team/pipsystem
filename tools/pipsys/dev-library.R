# Activation only. Also usable explicitly from an R --vanilla session.
local({
  arch <- if (R.version$arch == "aarch64") "arm64" else R.version$arch
  version <- paste(R.version$major, sub("\\..*", "", R.version$minor), sep = ".")
  lib <- path.expand(file.path("~/Library/Application Support/pipsystem/R",
                               arch, version, "dev"))
  options(pipsystem.dev.library = lib)
  if (dir.exists(lib)) .libPaths(c(lib, .libPaths()))
})
