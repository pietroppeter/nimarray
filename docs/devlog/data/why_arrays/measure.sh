#!/bin/sh
# Times measure.nim on C and on JavaScript and asks Python the same questions (python_sizes.py,
# with uv), then writes measured.json. Run by hand: the page reads the file.
#   sh docs/devlog/data/why_arrays/measure.sh
set -eu
cd "$(dirname "$0")"
{
  echo '{'
  echo '  "about": "Measured once, on the machine named in `machine`, by measure.sh. Times in milliseconds, the fastest of several runs. They move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores, $(uname -sm), Nim $(nim --version | head -1 | cut -d' ' -f4), Node $(node --version), $(date -u +'%d %B %Y')\","
  echo "  \"nim\": ["
  echo "    $(nim c --hints:off --warnings:off -d:release -r measure.nim | tail -1),"
  echo "    $(nim js --hints:off --warnings:off -d:release -d:nodejs -r measure.nim | tail -1)"
  echo "  ],"
  echo "  \"python\": $(uv run --quiet python_sizes.py)"
  echo '}'
} > measured.json
rm -f measure measure.js
cat measured.json
