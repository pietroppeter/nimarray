#!/bin/sh
# Takes the timings of the post *Complex arrays* and writes measured.json: bench.nim on C and in a
# headless Chromium, numpy_bench.py with uv. Built side by side, timed one after the other, about a
# minute. Run by hand on a quiet machine: the page reads the file.
#   sh docs/devlog/data/complex_arrays/measure.sh
set -eu
cd "$(dirname "$0")"
flags="--hints:off --warnings:off -d:danger --path:../../../../src"
other=../what_does_a_plus_b_times_c_cost
work=$(mktemp -d)
nim c $flags --nimcache:"$work/c" -o:"$work/bench" bench.nim &
nim js $flags --nimcache:"$work/js" -o:"$work/bench_browser.js" bench.nim &
wait
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds a point for a picture of 50 turns, or an item for one operation on 120,000 numbers; the fastest of five rounds of at least 20 ms. `differ` counts the points whose count is not that of two real arrays: abs rounds. Read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo '  "ways": ['
  echo "    $("$work/bench" | head -1),"
  echo "    $(NODE_PATH=$(npm root -g) node $other/browser.cjs "$work/bench_browser.js" | sed -n '2p'),"
  echo "    $(uv run --quiet numpy_bench.py)"
  echo '  ]'
  echo '}'
} > measured.json
python3 -c "import json; json.load(open('measured.json'))"
rm -rf "$work"
cat measured.json
