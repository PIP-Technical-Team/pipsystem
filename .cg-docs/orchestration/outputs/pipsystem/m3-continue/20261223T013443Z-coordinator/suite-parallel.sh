#!/bin/zsh
# stamp's full test suite from source, in parts that run at the same time.
# (The folders must not have "tmp-" in their name: one test looks for it.)
# Every test file runs once; the totals are added up at the end.
# Usage, from pipsystem: suite-parallel.sh <stamp folder> <output folder> \
#   [library with the same stamp installed]
stamp=$1; out=$2; lib=$3; parts=6; here=${0:A:h}
mkdir -p $out; rm -f $out/part-*(N)
for i in {1..$parts}; do
  mkdir -p $out/t$i
  TMPDIR=$out/t$i Rscript --vanilla $here/suite-part.R \
    $stamp $i $parts $out/part-$i.rds "$lib" > $out/part-$i.log 2>&1 &
done
wait
Rscript --vanilla -e '
  files <- commandArgs(TRUE); all <- do.call(rbind, lapply(files, readRDS))
  cat("parts", length(files), "| files", length(unique(all$file)), "| blocks", nrow(all),
      "| checks", sum(all$nb), "| failed", sum(all$failed), "| errors", sum(all$error),
      "| warnings", sum(all$warning), "| skipped", sum(all$skipped), "\n")
  bad <- all[all$failed > 0 | all$error | all$skipped, c("file","test","failed","error","skipped")]
  print(bad, right = FALSE, row.names = FALSE)' $out/part-*.rds
