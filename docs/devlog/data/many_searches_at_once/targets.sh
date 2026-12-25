#!/bin/sh
# Runs the test of the four searches on the three targets, with its count of what is not SciPy's bits, into targets/.
#   sh docs/devlog/data/many_searches_at_once/targets.sh
set -eu
cd "$(dirname "$0")/../../../.."
out=docs/devlog/data/many_searches_at_once/targets
test=tests/test_scipy_elementwise.nim
mkdir -p $out
nim r --hints:off -d:showUlps $test > $out/nim.txt
nim js --hints:off -d:nodejs -d:showUlps -o:/tmp/searches_test.js -r $test > $out/js.txt
NIMONY_FLAGS=-d:showUlps sh tools/nimonytest.sh $test > $out/nimony.txt
