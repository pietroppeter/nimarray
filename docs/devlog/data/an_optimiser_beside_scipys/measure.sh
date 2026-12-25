#!/bin/sh
# Times a step of the optimiser on C, on JavaScript and in SciPy: writes speed_c.txt, speed_js.txt and speed_scipy.txt.
#   sh docs/devlog/data/an_optimiser_beside_scipys/measure.sh
set -eu
cd "$(dirname "$0")"
root=$(cd ../../../.. && pwd)
work=$(mktemp -d)
nim c -d:release --hints:off --path:"$root/src" -o:"$work/speed" speed.nim
nim js -d:release -d:nodejs --hints:off --path:"$root/src" -o:"$work/speed.js" speed.nim
"$work/speed" > speed_c.txt
node "$work/speed.js" > speed_js.txt
OPENBLAS_NUM_THREADS=1 uv run -q speed.py > speed_scipy.txt
rm -r "$work"
