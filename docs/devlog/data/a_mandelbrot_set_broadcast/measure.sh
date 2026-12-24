#!/bin/sh
# Takes every timing of the post *A Mandelbrot set, broadcast* and writes measured.json:
# bench.nim on C and in a headless Chromium, numpy_mandelbrot.py (NumPy at the pin, with uv)
# and area.nim on C. Compiled with -d:danger. Built side by side, timed one after the other,
# about two minutes. Run by hand on a quiet machine: the page reads the file.
#   sh docs/devlog/data/a_mandelbrot_set_broadcast/measure.sh
set -eu
cd "$(dirname "$0")"
flags="--hints:off --warnings:off -d:danger"
src=../../../../src
other=../what_does_a_plus_b_times_c_cost
work=/tmp/mandelbrot_measure
rm -rf $work && mkdir -p $work
nim c $flags --path:$src -o:$work/bench bench.nim &
nim js $flags --path:$src -o:$work/bench_browser.js bench.nim &
nim c $flags --path:$src -o:$work/area area.nim &
wait
browser() { NODE_PATH=$(npm root -g) node $other/browser.cjs "$1" | sed -n '2p'; }
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds a point for one picture, the fastest of five rounds of at least 20 ms each; `operations` is nanoseconds an item for one operation alone. Times move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo "  \"tools\": \"Nim $(nim --version | head -1 | cut -d' ' -f4) with $(gcc --version | head -1 | sed 's/ (.*)//'), Node $(node --version), $(NODE_PATH=$(npm root -g) node $other/browser.cjs | head -1 | sed 's/.*"\(Chromium [^"]*\)".*/\1/')\","
  echo '  "ways": ['
  echo "    $($work/bench | head -1),"
  echo "    $(browser $work/bench_browser.js),"
  echo "    $(uv run --quiet numpy_mandelbrot.py)"
  echo '  ],'
  echo "  \"area\": $($work/area | head -1)"
  echo '}'
} > measured.json
python3 -c "import json; json.load(open('measured.json'))"
rm -rf $work
cat measured.json
