#!/bin/sh
# Takes every timing of the post *What does `a + b * c` cost?* and writes measured.json:
# loops.nim (loops by hand) on C by Nim 2 and by Nimony, on Node and in a headless Chromium;
# library.nim (nimarray itself) on C and in Chromium; fused_bench.nim (the three toys of
# fused.nim) on C and in Chromium; avoidtemps.nim (Nimony's plugin on the toy vectors of
# vecs.nim) on Nimony; numpy_temps.py (NumPy at the pin, with uv). Compiled with -d:danger.
# About four minutes. Run by hand on a quiet machine: the page reads the file and times
# nothing.
#   sh docs/devlog/data/what_does_a_plus_b_times_c_cost/measure.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
flags="--hints:off --warnings:off -d:danger"
src=../../../../src
work=/tmp/temporaries
rm -rf $work && mkdir -p $work/nimony
nim c $flags -o:$work/loops loops.nim
nim js $flags -d:nodejs -o:$work/loops_node.js loops.nim
nim js $flags -o:$work/loops_browser.js loops.nim
nim c $flags --path:$src -o:$work/library library.nim
nim js $flags --path:$src -o:$work/library_browser.js library.nim
nim c $flags -o:$work/fused fused_bench.nim
nim js $flags -o:$work/fused_browser.js fused_bench.nim
# Nimony writes its nimcache beside the source: compile copies, outside the repository.
cp timing.nim loops.nim vecs.nim avoidtemps.nim $work/nimony/
(cd $work/nimony && nimony c -d:danger -o:loops loops.nim >/dev/null 2>&1 && nimony c -d:danger -o:avoidtemps avoidtemps.nim >/dev/null 2>&1)
browser() { NODE_PATH=$(npm root -g) node browser.cjs "$1" | sed -n '2p'; }
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds per item of the answer, the fastest of eleven rounds of at least 20 ms each; for an array of ten items, multiply by ten for the time of the whole expression. Times move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo "  \"tools\": \"Nim $(nim --version | head -1 | cut -d' ' -f4) with $(gcc --version | head -1 | sed 's/ (.*)//'), Nimony $(grep '^NIMONY=' ../../../../reference/PIN | cut -c8-14), Node $(node --version), $(NODE_PATH=$(npm root -g) node browser.cjs | head -1 | sed 's/.*"\(Chromium [^"]*\)".*/\1/')\","
  echo '  "loops": ['
  echo "    $($work/loops | head -1),"
  echo "    $($work/nimony/loops | head -1),"
  echo "    $(node $work/loops_node.js | head -1),"
  echo "    $(browser $work/loops_browser.js)"
  echo '  ],'
  echo '  "library": ['
  echo "    $($work/library | head -1),"
  echo "    $(browser $work/library_browser.js),"
  echo "    $(uv run --quiet numpy_temps.py)"
  echo '  ],'
  echo '  "fused": ['
  echo "    $($work/fused | head -1),"
  echo "    $(browser $work/fused_browser.js)"
  echo '  ],'
  echo '  "avoidtemps": ['
  $work/nimony/avoidtemps | sed 's/^/    /; 1,2s/$/,/'
  echo '  ]'
  echo '}'
} > measured.json
python3 -c "import json; json.load(open('measured.json'))"
rm -rf $work
wc -c measured.json
