#!/bin/sh
# Runs the checks of this folder on the three targets, and the fifteen questions of hurts.nim once more with a C compiler
# that is told there are no NaNs: sh docs/devlog/data/not_a_number_a_biography/targets.sh writes targets.txt
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
src=$(cd ../../../../src && pwd)
work=$(mktemp -d)
cp tiny.nim wall.nim hurts.nim $work/      # Nimony writes its nimcache beside the source
nim="--hints:off --warnings:off --path:$src"
cd $work
{ for f in tiny wall hurts; do echo "C, $f | $(nim r -d:release --assertions:on $nim $f.nim | tail -1)"; done > 1; } &
{ for f in tiny wall hurts; do echo "JavaScript, $f | $(nim js -d:nodejs $nim -r $f.nim | tail -1)"; done > 2; } &
{ for f in tiny wall hurts; do echo "Nimony, $f | $(nimony c -r --path:$src $f.nim 2>&1 | tail -1)"; done > 3; } &
{ echo "C with -ffast-math, hurts | $(nim r -d:release --passC:-ffast-math --nimcache:$work/fast $nim -o:$work/fast_hurts hurts.nim | tail -1)" > 4; } &
wait
cat 1 2 3 4 | tee "$OLDPWD/targets.txt"
