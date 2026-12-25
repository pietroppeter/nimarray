#!/bin/sh
# Takes every timing of the post *A sound as a picture* and writes measured.json: bench.nim on C
# and in a headless Chromium, and numpy_fourier.py (NumPy at the pin, with uv). Built side by
# side, timed one after the other. Run by hand on a quiet machine: the page reads the file.
#   sh docs/devlog/data/a_sound_as_a_picture/measure.sh
set -eu
cd "$(dirname "$0")"
flags="--hints:off --warnings:off -d:danger --path:../../../../src"
other=../what_does_a_plus_b_times_c_cost
work=/tmp/sound_measure
rm -rf $work && mkdir -p $work
nim c $flags -o:$work/bench bench.nim &
nim js $flags -o:$work/bench.js bench.nim &
wait
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds for one number of one signal, the fastest of five rounds of at least 20 ms each. Times move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo '  "ways": ['
  echo "    $($work/bench),"
  echo "    $(NODE_PATH=$(npm root -g) node $other/browser.cjs $work/bench.js | sed -n '2p'),"
  echo "    $(uv run --quiet numpy_fourier.py)"
  echo '  ]'
  echo '}'
} > $work/measured.json
python3 -m json.tool $work/measured.json > /dev/null
mv $work/measured.json measured.json
rm -rf $work
cat measured.json
