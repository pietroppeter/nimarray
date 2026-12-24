#!/bin/sh
# Runs check.nim (the toy cache on the walks cachegrind counted) on the three targets and
# writes what each printed to targets.txt.
#   sh docs/devlog/data/are_smaller_strides_faster/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
{
  echo "Nim $(nim --version | head -1 | cut -d' ' -f4), C | $(nim r --hints:off --warnings:off check.nim 2>&1 | tail -1)"
  echo "Nim $(nim --version | head -1 | cut -d' ' -f4), JavaScript on Node | $(nim js --hints:off --warnings:off -d:nodejs -r check.nim 2>&1 | tail -1)"
  echo "Nimony $(git -C "${NIMONY_HOME:-$HOME/.local/nimony}" rev-parse --short HEAD) | $(nimony c -r check.nim 2>&1 | tail -1)"
} > targets.txt
rm -rf nimcache check check.js
cat targets.txt
