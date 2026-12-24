#!/bin/sh
# Takes every timing of the post *Are smaller strides faster?* and writes measured.json:
# walks.nim (plain loops) on C, on Node and in a headless Chromium; library.nim (nimarray
# itself) on C and in Chromium; numpy_walks.py (NumPy at the pin, with uv). Compiled with
# -d:danger: no bounds checks, so the reading is what is timed. About four minutes.
# Run by hand on a quiet machine: the page reads the file and times nothing.
#   sh docs/devlog/data/are_smaller_strides_faster/measure.sh
set -eu
cd "$(dirname "$0")"
flags="--hints:off --warnings:off -d:danger"
nim c $flags -o:/tmp/strides_walks walks.nim
nim js $flags -d:nodejs -o:/tmp/strides_walks_node.js walks.nim
nim js $flags -o:/tmp/strides_walks_browser.js walks.nim
nim c $flags --path:../../../../src -o:/tmp/strides_library library.nim
nim js $flags --path:../../../../src -o:/tmp/strides_library_browser.js library.nim
cache() { d=/sys/devices/system/cpu/cpu0/cache/index$1; echo "$(cat $d/size) in $(cat $d/number_of_sets) sets of $(cat $d/ways_of_associativity)"; }
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds per item read, the fastest of eleven rounds of at least 20 ms each; `ms` is a whole walk. Every walk is repeated, so a block that fits in a cache is read from that cache. Times move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo "  \"caches\": {\"line_bytes\": $(cat /sys/devices/system/cpu/cpu0/cache/index0/coherency_line_size), \"l1\": \"$(cache 0)\", \"l2\": \"$(cache 2)\", \"l3\": \"$(cache 3)\", \"page_bytes\": $(getconf PAGESIZE)},"
  echo "  \"tools\": \"Nim $(nim --version | head -1 | cut -d' ' -f4) with $(gcc --version | head -1 | sed 's/ (.*)//'), Node $(node --version), $(NODE_PATH=$(npm root -g) node browser.cjs | head -1 | sed 's/.*"\(Chromium [^"]*\)".*/\1/')\","
  echo '  "walks": ['
  echo "    $(/tmp/strides_walks | head -1),"
  node /tmp/strides_walks_node.js | head -2 | sed 's/^/    /; s/$/,/'
  NODE_PATH=$(npm root -g) node browser.cjs /tmp/strides_walks_browser.js | sed -n '2,3p' | sed 's/^/    /; 1s/$/,/'
  echo '  ],'
  echo '  "library": ['
  echo "    $(/tmp/strides_library | head -1),"
  echo "    $(NODE_PATH=$(npm root -g) node browser.cjs /tmp/strides_library_browser.js | sed -n '2p'),"
  echo "    $(uv run --quiet numpy_walks.py)"
  echo '  ]'
  echo '}'
} > measured.json
python3 -c "import json; json.load(open('measured.json'))"
rm -f /tmp/strides_*
wc -c measured.json
