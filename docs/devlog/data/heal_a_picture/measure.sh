#!/bin/sh
# Takes the measurements of the post *Heal a picture* and writes measured.json: bench.nim on C
# and in a headless Chromium, numpy_heal.py (NumPy at the pin, with uv), one after the other,
# and widths.nim. Compiled with -d:danger. About half a minute. Run by hand on a quiet machine:
# the page reads the file.
#   sh docs/devlog/data/heal_a_picture/measure.sh
set -eu
cd "$(dirname "$0")"
flags="--hints:off --warnings:off -d:danger --path:../../../../src"
other=../what_does_a_plus_b_times_c_cost
work=/tmp/heal_measure
rm -rf $work && mkdir -p $work
nim c $flags -o:$work/bench bench.nim &
nim js $flags -o:$work/bench_browser.js bench.nim &
nim c $flags -o:$work/widths widths.nim &
wait
browser() { NODE_PATH=$(npm root -g) node $other/browser.cjs "$1" | sed -n '2p'; }
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds a missing pixel for one turn, the fastest of eleven rounds of at least 20 ms each. Times move from machine to machine: read the ratios. `widths` are counts, the same on every machine.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo "  \"tools\": \"Nim $(nim --version | head -1 | cut -d' ' -f4) with $(gcc --version | head -1 | sed 's/ (.*)//'), $(NODE_PATH=$(npm root -g) node $other/browser.cjs | head -1 | sed 's/.*"\(Chromium [^"]*\)".*/\1/')\","
  echo '  "ways": ['
  echo "    $($work/bench | head -1),"
  echo "    $(browser $work/bench_browser.js),"
  echo "    $(uv run --quiet numpy_heal.py)"
  echo '  ],'
  echo "  \"widths\": $($work/widths | head -1)"
  echo '}'
} > measured.json
rm -rf $work
python3 -c "import json; json.load(open('measured.json'))"
cat measured.json
