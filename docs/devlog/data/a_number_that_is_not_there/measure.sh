#!/bin/sh
# Takes the timings of the post *A number that is not there* and writes measured.json: bench.nim
# on C, compiled with -d:danger, and numpy_bench.py with NumPy at the pin. About half a minute.
# Run by hand on a quiet machine: the page reads the file.
#   sh docs/devlog/data/a_number_that_is_not_there/measure.sh
set -eu
cd "$(dirname "$0")"
work=/tmp/missing_measure
rm -rf $work && mkdir -p $work
nim c --hints:off -d:danger --path:../../../../src -o:$work/bench bench.nim
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds an item, the fastest of seven rounds of at least 20 ms. One number in ten is missing. Times move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo "  \"tools\": \"Nim $(nim --version | head -1 | cut -d' ' -f4) with $(gcc --version | head -1 | sed 's/ (.*)//'), NumPy 2.5.5\","
  echo "  \"nim\": $($work/bench),"
  echo "  \"numpy\": $(uv run --quiet numpy_bench.py)"
  echo '}'
} > measured.json
rm -rf $work
python3 -c "
import json; d=json.load(open('measured.json'))
for r in d['nim']+d['numpy']: print(r)"
