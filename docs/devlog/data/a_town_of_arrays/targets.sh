#!/bin/sh
# Runs check.nim on the three targets and writes the last line of each, what three towns decided, to targets.txt.
#   sh docs/devlog/data/a_town_of_arrays/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
src=$(cd ../../../../src && pwd)
pin=$(grep '^NIMONY=' ../../../../reference/PIN | cut -c8-14)
work=/tmp/town_targets
# Nimony writes its nimcache beside the source: compile copies, outside the repository.
rm -rf $work && mkdir -p $work/post && cp land.nim paths.nim shapes.nim town.nim view.nim stages.nim check.nim $work/post/
nimName="Nim $(nim --version | head -1 | cut -d' ' -f4)"
echo "$nimName, C | $(nim r --hints:off --path:$src check.nim 2>&1 | tail -1)" > $work/1 &
echo "$nimName, JavaScript on Node | $(nim js --hints:off -d:nodejs --path:$src -o:$work/check.js -r check.nim 2>&1 | tail -1)" > $work/2 &
echo "Nimony $pin | $(cd $work/post && nimony c -r --path:"$src" check.nim 2>&1 | tail -1)" > $work/3 &
wait
cat $work/1 $work/2 $work/3 > targets.txt
rm -rf $work
cat targets.txt
