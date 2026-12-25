#!/bin/sh
# Times bench.nim on C and on JavaScript, and bench.py, one after the other, into timings/. About half a minute.
set -eu
cd "$(dirname "$0")"
src=$(cd ../../../../src && pwd)
mkdir -p timings
nim c -d:release --hints:off --warnings:off --path:"$src" -o:/tmp/searches_bench bench.nim
nim js -d:release -d:nodejs --hints:off --warnings:off --path:"$src" -o:/tmp/searches_bench.js bench.nim
/tmp/searches_bench > timings/c.txt
node /tmp/searches_bench.js > timings/js.txt
OPENBLAS_NUM_THREADS=1 uv run bench.py > timings/scipy.txt
