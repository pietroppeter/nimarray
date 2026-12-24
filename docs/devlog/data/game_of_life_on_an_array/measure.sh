#!/bin/sh
# Takes every timing of the post *Game of Life on an array* and writes measured.json:
# bench.nim (one generation: nimarray's step and the two loops of plain.nim) on C and in a
# headless Chromium, numpy_life.py (NumPy at the pin, with uv), and pentomino.nim (1103
# generations of the R-pentomino, counted) on C. Compiled with -d:danger. About two
# minutes. Run by hand on a quiet machine: the page reads the file and times nothing.
#   sh docs/devlog/data/game_of_life_on_an_array/measure.sh
set -eu
cd "$(dirname "$0")"
flags="--hints:off --warnings:off -d:danger"
src=../../../../src
other=../what_does_a_plus_b_times_c_cost
work=/tmp/life_measure
rm -rf $work && mkdir -p $work
nim c $flags --path:$src -o:$work/bench bench.nim
nim js $flags --path:$src -o:$work/bench_browser.js bench.nim
nim c $flags --path:$src -o:$work/pentomino pentomino.nim
browser() { NODE_PATH=$(npm root -g) node $other/browser.cjs "$1" | sed -n '2p'; }
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds per cell for one generation, the fastest of eleven rounds of at least 20 ms each. Times move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo "  \"tools\": \"Nim $(nim --version | head -1 | cut -d' ' -f4) with $(gcc --version | head -1 | sed 's/ (.*)//'), Node $(node --version), $(NODE_PATH=$(npm root -g) node $other/browser.cjs | head -1 | sed 's/.*"\(Chromium [^"]*\)".*/\1/')\","
  echo '  "generation": ['
  echo "    $($work/bench | head -1),"
  echo "    $(browser $work/bench_browser.js),"
  echo "    $(uv run --quiet numpy_life.py)"
  echo '  ],'
  echo "  \"pentomino\": $($work/pentomino | head -1)"
  echo '}'
} > measured.json
python3 -c "import json; json.load(open('measured.json'))"
rm -rf $work
cat measured.json
