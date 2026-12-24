#!/bin/sh
# Runs check.nim and luggage.nim on the three targets, and writes what each printed to
# targets.txt; luggage.nim also with -d:release on C, where the compiler orders the operands.
#   sh docs/devlog/data/a_number_that_is_not_there/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
src=$(cd ../../../../src && pwd)
work=/tmp/missing_targets
# Nimony writes its nimcache beside the source: compile copies, outside the repository.
rm -rf $work && mkdir -p $work && cp masked.nim expected.nim check.nim luggage.nim $work/
nimName="Nim $(nim --version | head -1 | cut -d' ' -f4)"
nim="--hints:off --path:$src"
cd $work
{ echo "$nimName, C | $(nim r $nim check.nim 2>&1 | tail -1)" > 1
  echo "$nimName, C | $(nim r $nim luggage.nim 2>&1 | tail -1)" > 4
  echo "$nimName, C, -d:release | $(nim r -d:release $nim luggage.nim 2>&1 | tail -1)" > 5; } &
{ echo "$nimName, JavaScript on Node | $(nim js -d:nodejs $nim -r check.nim 2>&1 | tail -1)" > 2
  echo "$nimName, JavaScript on Node | $(nim js -d:nodejs $nim -r luggage.nim 2>&1 | tail -1)" > 6; } &
{ pin=$(grep '^NIMONY=' "$src/../reference/PIN" | cut -c8-14)
  echo "Nimony $pin | $(nimony c -r --path:$src check.nim 2>&1 | tail -1)" > 3
  echo "Nimony $pin | $(nimony c -r --path:$src luggage.nim 2>&1 | tail -1)" > 7; } &
wait
cat 1 2 3 4 5 6 7 | tee "$OLDPWD/targets.txt"
cd / && rm -rf $work
