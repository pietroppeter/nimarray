#!/bin/sh
# Runs check.nim on the three targets and writes what each printed to targets.txt, then
# runs tape.nim once on C and writes tape.txt.
#   sh docs/devlog/data/game_of_life_on_an_array/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
src=../../../../src
work=/tmp/life_targets
# Nimony writes its nimcache beside the source: compile copies, outside the repository.
rm -rf $work && mkdir -p $work && cp life.nim plain.nim check.nim $work/
{
  echo "Nim $(nim --version | head -1 | cut -d' ' -f4), C | $(nim r --hints:off --path:$src check.nim 2>&1 | tail -1)"
  echo "Nim $(nim --version | head -1 | cut -d' ' -f4), JavaScript on Node | $(nim js --hints:off -d:nodejs --path:$src -o:$work/check.js -r check.nim 2>&1 | tail -1)"
  echo "Nimony $(grep '^NIMONY=' ../../../../reference/PIN | cut -c8-14) | $(cd $work && nimony c -r --path:"$OLDPWD/$src" check.nim 2>&1 | tail -1)"
} > targets.txt
nim r -d:release --hints:off --path:$src tape.nim > tape.txt
rm -rf $work
cat targets.txt tape.txt
