#!/bin/zsh
# Run a package's test files in parallel R sessions, one line per file with a
# problem. Usage: test-pkg.sh <package folder> [filter regex]
pkg=$1; filter=${2:-.}
out=$(mktemp -d /Users/acastanedaa/temp/pip-runs/pipdata-repair/suites/tests.XXXX)
cat > $out/one.R <<'R'
args <- commandArgs(TRUE)
source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/use-library.R")
suppressMessages(suppressWarnings(pkgload::load_all(args[1], quiet = TRUE, helpers = FALSE)))
res <- as.data.frame(suppressMessages(testthat::test_file(args[2], reporter = "silent", package = basename(args[1]), stop_on_failure = FALSE)))
bad <- res[res$failed > 0 | res$error, c("file", "test", "failed")]
cat(sprintf("SUM %s blocks=%d checks=%d failed=%d errors=%d skipped=%d\n", basename(args[2]), nrow(res), sum(res$nb), sum(res$failed), sum(res$error), sum(res$skipped)))
if (nrow(bad)) for (i in seq_len(nrow(bad))) cat("BAD ", bad$file[i], "|", bad$test[i], "\n")
R
print -r -- '#!/bin/zsh
Rscript --no-init-file '$out/one.R' '$pkg' "$1" > '$out'/$(basename "$1").log 2>&1' > $out/one.sh; chmod +x $out/one.sh
ls $pkg/tests/testthat/test-*.R | grep -E $filter | xargs -P 14 -n 1 $out/one.sh
cat $out/*.log | grep -E "^BAD" ; echo "--"
cat $out/*.log | grep "^SUM" | awk '{for(i=3;i<=NF;i++){split($i,a,"=");s[a[1]]+=a[2]}} END{for(k in s) printf "%s=%d ",k,s[k]; print "files="NR}'
echo "no summary:"; for f in $out/*.log; do grep -q "^SUM" $f || { echo $f; tail -3 $f; }; done
echo $out
