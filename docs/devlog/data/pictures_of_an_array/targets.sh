#!/bin/sh
# Runs toy_check.nim on the three targets and writes what each printed to targets.txt.
#   sh docs/devlog/data/pictures_of_an_array/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
{
  echo "Nim $(nim --version | head -1 | cut -d' ' -f4), C | $(nim r --hints:off toy_check.nim 2>&1 | tail -1)"
  echo "Nim $(nim --version | head -1 | cut -d' ' -f4), JavaScript on Node | $(nim js --hints:off -d:nodejs -r toy_check.nim 2>&1 | tail -1)"
  echo "Nimony $(git -C "${NIMONY_HOME:-$HOME/.local/nimony}" rev-parse --short HEAD) | $(nimony c -r toy_check.nim 2>&1 | tail -1)"
} > targets.txt
rm -rf nimcache toy_check toy_check.js
cat targets.txt
