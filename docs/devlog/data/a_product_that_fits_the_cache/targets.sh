#!/bin/sh
# Runs check.nim on the three targets and writes what each printed to targets.txt.
#   sh docs/devlog/data/a_product_that_fits_the_cache/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
src=$(cd ../../../../src && pwd)
pin=$(grep '^NIMONY=' ../../../../reference/PIN | cut -c8-14)
work=/tmp/product_targets
# Nimony writes its nimcache beside the source: compile copies, outside the repository.
rm -rf $work && mkdir -p $work && cp product.nim check.nim $work/
nimName="Nim $(nim --version | head -1 | cut -d' ' -f4)"
echo "$nimName, C | $(nim r --hints:off --warnings:off --passC:-ffp-contract=off --path:$src check.nim 2>&1 | tail -1)" > $work/1 &
echo "$nimName, JavaScript on Node | $(nim js --hints:off --warnings:off -d:nodejs --path:$src -o:$work/check.js -r check.nim 2>&1 | tail -1)" > $work/2 &
echo "Nimony $pin | $(cd $work && nimony c -r --path:"$src" check.nim 2>&1 | tail -1)" > $work/3 &
wait
cat $work/1 $work/2 $work/3 > targets.txt
rm -rf $work
cat targets.txt
