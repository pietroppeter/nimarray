#!/bin/sh
# Runs check.nim on the three targets and writes what each printed to targets.txt.
#   sh docs/devlog/data/fortran_90_in_plain_sight/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
src=$(cd ../../../../src && pwd)
pin=$(grep '^NIMONY=' ../../../../reference/PIN | cut -c8-14)
# Nimony writes its nimcache beside the source: compile copies, outside the repository.
work=$(mktemp -d)
cp notes.nim answers.nim ising.nim examples.nim check.nim "$work"/
cd "$work"
nimName="Nim $(nim --version | head -1 | cut -d' ' -f4)"
{
  echo "$nimName, C | $(nim r --hints:off --path:"$src" check.nim 2>&1 | tail -1)"
  echo "$nimName, JavaScript on Node | $(nim js --hints:off -d:nodejs --path:"$src" -r check.nim 2>&1 | tail -1)"
  echo "Nimony $pin | $(nimony c -r --path:"$src" check.nim 2>&1 | tail -1)"
} > targets.txt
cat targets.txt
cp targets.txt "$OLDPWD"/
rm -rf "$work"
