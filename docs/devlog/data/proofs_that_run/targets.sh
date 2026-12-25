#!/bin/sh
# Runs check.nim on the three targets and writes what each printed to targets.txt.
#   sh docs/devlog/data/proofs_that_run/targets.sh
set -eu
cd "$(dirname "$0")"
here=$(pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
src=$(cd ../../../../src && pwd)
pin=$(grep '^NIMONY=' ../../../../reference/PIN | cut -c8-14)
# Nimony writes its nimcache beside the source: compile copies, outside the repository.
work=$(mktemp -d)
mkdir "$work/proofs_that_run" "$work/iversons_examples_run_again"
cp proofs.nim chains.nim check.nim "$work/proofs_that_run/"
cp ../iversons_examples_run_again/iverson.nim "$work/iversons_examples_run_again/"
cd "$work/proofs_that_run"
nimName="Nim $(nim --version | head -1 | cut -d' ' -f4)"
{
  echo "$nimName, C | $(nim r --hints:off --path:"$src" check.nim 2>&1 | tail -1)"
  echo "$nimName, JavaScript on Node | $(nim js --hints:off -d:nodejs --path:"$src" -r check.nim 2>&1 | tail -1)"
  echo "Nimony $pin | $(nimony c -r --path:"$src" check.nim 2>&1 | tail -1)"
} > "$here/targets.txt"
cat "$here/targets.txt"
rm -rf "$work"
