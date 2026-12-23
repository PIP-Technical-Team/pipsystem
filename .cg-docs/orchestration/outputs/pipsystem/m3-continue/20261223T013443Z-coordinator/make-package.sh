#!/bin/zsh
# Pack stamp at one commit, with its SHA inside, and install it in a scratch
# library. Usage: make-package.sh <commit> <output folder>
# "WORKTREE" as commit packs the tracked and new files as they are now.
set -e
repo=/Users/acastanedaa/Developer/pub-Rpackages/stamp; out=$2
if [ "$1" = WORKTREE ]; then sha=0000000000000000000000000000000000000000
else sha=$(git -C $repo rev-parse $1); fi
name=stamp-${sha[1,7]}; rm -rf $out/$name; mkdir -p $out/$name/stamp $out/$name/library
if [ "$1" = WORKTREE ]; then
  (cd $repo && git ls-files -co --exclude-standard -- R man DESCRIPTION NAMESPACE LICENSE NEWS.md |
    tar -cf - -T -) | tar -x -C $out/$name/stamp
else git -C $repo archive $sha R man DESCRIPTION NAMESPACE LICENSE NEWS.md | tar -x -C $out/$name/stamp; fi
echo "RemoteSha: $sha" >> $out/$name/stamp/DESCRIPTION
(cd $out/$name && COPYFILE_DISABLE=1 tar --no-xattrs -czf ../$name.tar.gz stamp)
R CMD INSTALL --no-docs --library=$out/$name/library $out/$name.tar.gz > $out/$name/install.log 2>&1 ||
  { tail -15 $out/$name/install.log; exit 1; }
echo "$out/$name/library"
