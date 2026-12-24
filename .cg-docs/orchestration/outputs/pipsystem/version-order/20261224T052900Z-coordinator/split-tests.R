# Split one test file into parts that run at the same time: every part keeps the
# shared code of the file and takes its own test_that() blocks, all used once.
a <- commandArgs(TRUE); parts <- as.integer(a[2])
code <- parse(a[1], keep.source = TRUE)
text <- vapply(attr(code, "srcref"), function(x) paste(as.character(x), collapse = "\n"), "")
is_test <- vapply(code, function(e) is.call(e) && identical(e[[1L]], as.name("test_that")), NA)
part <- integer(length(code)); part[is_test] <- (seq_len(sum(is_test)) - 1L) %% parts + 1L
for (i in seq_len(parts)) writeLines(text[!is_test | part == i], sub("[.]R$", sprintf("-part%d.R", i), a[1]))
cat("tests", sum(is_test), "in", parts, "parts\n"); invisible(file.remove(a[1]))
