#!/bin/sh
# Times storage.nim on C compiled by Nim 2 and by Nimony and in a headless Chromium, one after the
# other, and writes measured.json. Under a minute; run by hand on a quiet machine.
#   sh docs/devlog/data/complex_numbers/measure.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
work=$(mktemp -d)
flags="--hints:off --warnings:off -d:danger"
nim c $flags -o:"$work/c" storage.nim &
nim js $flags -o:"$work/browser.js" storage.nim &
mkdir "$work/nimony" && cp storage.nim "$work/nimony/"   # Nimony writes its nimcache beside the source
(cd "$work/nimony" && nimony c -d:danger -o:storage storage.nim >/dev/null 2>&1) &
wait
root=$(npm root -g)
{
  echo '{'
  echo '  "about": "Written once by measure.sh on the machine named in `machine`. Nanoseconds for one complex number (for fft, one number of the whole transform), the fastest of several rounds. Times move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo "  \"tools\": \"Nim $(nim --version | head -1 | cut -d' ' -f4) with $(gcc --version | head -1 | sed 's/ (.*)//'), Nimony $(grep '^NIMONY=' ../../../../reference/PIN | cut -c8-14), $(NODE_PATH=$root node browser.cjs | sed 's/.*"\(Chromium [^"]*\)".*/\1/')\","
  echo '  "runs": ['
  echo "    $("$work/c"),"
  echo "    $("$work/nimony/storage"),"
  echo "    $(NODE_PATH=$root node browser.cjs "$work/browser.js" | sed -n 2p)"
  echo '  ]'
  echo '}'
} > measured.json
python3 -c "import json; json.load(open('measured.json'))"
rm -rf "$work"
