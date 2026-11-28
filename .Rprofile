# Keep personal startup settings when R selects this project profile.
if (file.exists(path.expand("~/.Rprofile"))) sys.source(path.expand("~/.Rprofile"), .GlobalEnv)
if (Sys.info()[["sysname"]] == "Darwin") {
  source("tools/pipsys/dev-library.R", local = TRUE)
}
