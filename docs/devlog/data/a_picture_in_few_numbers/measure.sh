#!/bin/sh
# Times speed.nim on C and in a headless Chromium, one after the other, and writes measured.json. A few seconds. Run by hand on a
# quiet machine: the page reads the file.
#   sh docs/devlog/data/a_picture_in_few_numbers/measure.sh
set -eu
cd "$(dirname "$0")"
flags="--hints:off --warnings:off -d:release --path:../../../../src"
other=../what_does_a_plus_b_times_c_cost
work=/tmp/few_measure
rm -rf $work && mkdir -p $work
nim c $flags -o:$work/speed speed.nim &
nim js $flags -o:$work/speed.js speed.nim &
wait
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Milliseconds: `apart` is one svd of the bay, `sum` the first ten parts added up. The fastest of eleven rounds of at least 20 ms each.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(date -u +'%d %B %Y')\","
  echo '  "ways": ['
  echo "    $($work/speed),"
  echo "    $(NODE_PATH=$(npm root -g) node $other/browser.cjs $work/speed.js | sed -n '2p')"
  echo '  ]'
  echo '}'
} > measured.json
rm -rf $work
python3 -c "import json; json.load(open('measured.json'))"
cat measured.json
