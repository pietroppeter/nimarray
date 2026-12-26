#!/bin/sh
# Runs doors/use.nim on Nim 2, in JavaScript and on Nimony, and writes what each prints beside it.
cd "$(dirname "$0")/doors"; root=$(cd ../../../../.. && pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
nim c --hints:off -o:/tmp/doors_use -r use.nim > nim.txt
nim js -d:nodejs --hints:off -o:/tmp/doors_use.js -r use.nim > js.txt
nimony c -r --path:"$root/src" use.nim > nimony.txt
rm -rf nimcache
