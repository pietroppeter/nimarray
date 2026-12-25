#!/bin/sh
# Takes the measurements of the post *Watch a line learn* and writes measured.json: bench.nim on C
# and in a headless Chromium, and numpy_learn.py (NumPy at the pin, with uv, on one thread), one after the
# other. Compiled with -d:danger. Under half a minute. Run by hand: the page reads the file.
#   sh docs/devlog/data/watch_a_line_learn/measure.sh
set -eu
cd "$(dirname "$0")"
flags="--hints:off --warnings:off -d:danger --path:../../../../src"
other=../what_does_a_plus_b_times_c_cost
work=/tmp/learn_measure
rm -rf $work && mkdir -p $work
nim c $flags -o:$work/bench bench.nim &
nim js $flags -o:$work/bench_browser.js bench.nim &
wait
browser() { NODE_PATH=$(npm root -g) node $other/browser.cjs "$1" | sed -n '2p'; }
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds for one step, the fastest of eleven rounds of at least 20 ms each; `frame` is one drawing of the board. Read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo '  "ways": ['
  echo "    $($work/bench | head -1),"
  echo "    $(browser $work/bench_browser.js),"
  echo "    $(OPENBLAS_NUM_THREADS=1 uv run --quiet numpy_learn.py)"
  echo '  ]'
  echo '}'
} > measured.json
rm -rf $work
python3 -c "import json; json.load(open('measured.json'))"
cat measured.json
