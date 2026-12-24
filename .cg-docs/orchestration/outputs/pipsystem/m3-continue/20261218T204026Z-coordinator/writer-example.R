# Compare two installed versions of R using one invented, normalized table.
# Transfer only the invented table through a pipe. No project input required.
source("tools/release-run/main-library.R")
use_main_library()
old_home <- "/Library/Frameworks/R.framework/Versions/4.5-arm64/Resources"
old_r <- file.path(old_home, "bin/exec/R")
example <- data.frame(value = c(1.25, 2.50), count = c(1L, 2L))
table <- example |>
  stamp:::st_sanitize_for_hash() |>
  stamp:::st_normalize_attrs()
bytes <- serialize(table, NULL, version = 3)
stopifnot(identical(stamp::st_hash_obj(example), secretbase::siphash13(bytes)))

# Evaluate the same normalized values in the other interpreter. The older
# installation needs no packages. Read its serialized bytes as decimal text.
code <- paste0(
  "x <- unserialize(as.raw(c(", paste(as.integer(bytes), collapse = ","), ")))\n",
  "cat(as.integer(serialize(x, NULL, version=3)))"
)
cmd <- paste("env", paste0("R_HOME=", shQuote(old_home)),
             paste0("DYLD_LIBRARY_PATH=", shQuote(file.path(old_home, "lib"))),
             shQuote(old_r), "--vanilla --slave -e", shQuote(code))
con <- pipe(cmd, open = "r")
older <- as.raw(scan(con, what = integer(), quiet = TRUE))
close(con)
print(c(earlier = as.character(infoRDS(rawConnection(older))$writer_version),
        current = as.character(getRversion())))
stopifnot(length(bytes) == length(older))
different <- which(bytes != older)
print(c(same_values = identical(unserialize(older), table),
        same_hash = identical(secretbase::siphash13(older),
                              stamp::st_hash_obj(example)),
        differences = length(different)))
print(different)
stopifnot(identical(unserialize(older), table),
          !identical(secretbase::siphash13(older), stamp::st_hash_obj(example)))
