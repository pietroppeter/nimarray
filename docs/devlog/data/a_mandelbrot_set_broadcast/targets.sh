#!/bin/sh
# Runs check.nim on the three targets and writes what each printed to targets.txt, then
# runs tape.nim once on C and writes tape.txt.
#   sh docs/devlog/data/a_mandelbrot_set_broadcast/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
src=../../../../src
work=/tmp/mandelbrot_targets
# Nimony writes its nimcache beside the source: compile copies, outside the repository.
rm -rf $work && mkdir -p $work && cp mandelbrot.nim plain.nim check.nim $work/
nimName="Nim $(nim --version | head -1 | cut -d' ' -f4)"
# the four side by side; the tape has a cap on memory, since the run after the last would not fit
echo "$nimName, C | $(nim r --hints:off --path:$src check.nim 2>&1 | tail -1)" > $work/1 &
echo "$nimName, JavaScript on Node | $(nim js --hints:off -d:nodejs --path:$src -o:$work/check.js -r check.nim 2>&1 | tail -1)" > $work/2 &
echo "Nimony $(grep '^NIMONY=' ../../../../reference/PIN | cut -c8-14) | $(cd $work && nimony c -r --path:"$OLDPWD/$src" check.nim 2>&1 | tail -1)" > $work/3 &
(ulimit -v 6000000; nim r -d:release --hints:off --path:$src tape.nim > tape.txt) &
wait
cat $work/1 $work/2 $work/3 > targets.txt
rm -rf $work
cat targets.txt tape.txt
