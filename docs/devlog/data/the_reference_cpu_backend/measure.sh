#!/bin/sh
# Times measure.nim on C and on JavaScript, and typed.nim on JavaScript, then writes
# measured.json. Run by hand: the page reads the file.
#   sh docs/devlog/data/the_reference_cpu_backend/measure.sh
set -eu
cd "$(dirname "$0")"
src=$(cd ../../../../src && pwd)
{
  echo '{'
  echo '  "about": "Measured once, on the machine named in `machine`, by measure.sh. Nanoseconds per element, the fastest of five rounds. They move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores, $(uname -sm), Nim $(nim --version | head -1 | cut -d' ' -f4), Node $(node --version), $(date -u +'%d %B %Y')\","
  echo "  \"backend\": ["
  echo "    $(nim c --hints:off --warnings:off -d:release -p:"$src" -r measure.nim | tail -1),"
  echo "    $(nim js --hints:off --warnings:off -d:release -d:nodejs -p:"$src" -r measure.nim | tail -1)"
  echo "  ],"
  echo "  \"typed_array\": $(nim js --hints:off --warnings:off -d:release -d:nodejs -r typed.nim | tail -1)"
  echo '}'
} > measured.json
rm -f measure measure.js typed.js
python3 -m json.tool measured.json
