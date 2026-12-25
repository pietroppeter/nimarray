#!/bin/sh
# Runs check.nim on the three targets and writes what each printed to targets.txt.
#   sh docs/devlog/data/how_snow_crystals_grow/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
src=../../../../src
work=/tmp/snow_targets
# Nimony writes its nimcache beside the source: compile copies, outside the repository.
rm -rf $work && mkdir -p $work && cp hexgrid.nim packard.nim sticking.nim reiter.nim gravner_griffeath.nim recipes.nim check.nim $work/
{
  echo "Nim $(nim --version | head -1 | cut -d' ' -f4), C | $(nim r --hints:off --warnings:off --path:$src check.nim 2>&1 | tail -1)"
  echo "Nim $(nim --version | head -1 | cut -d' ' -f4), JavaScript on Node | $(nim js --hints:off --warnings:off -d:nodejs --path:$src -o:$work/check.js -r check.nim 2>&1 | tail -1)"
  echo "Nimony $(grep '^NIMONY=' ../../../../reference/PIN | cut -c8-14) | $(cd $work && nimony c -r --path:"$OLDPWD/$src" check.nim 2>&1 | tail -1)"
} > targets.txt
rm -rf $work
cat targets.txt
