#!/bin/sh
set -eu
cd /private/tmp/stamp-independent.aBozHWI0
export TMPDIR="$PWD"
export A=/Users/acastanedaa/temp/stamp-review/astra
for script in meta modern snapshot-kill lost window fork group control checks; do
  printf '\n%s\n' "$script"
  Rscript --no-init-file "$script.R"
done
