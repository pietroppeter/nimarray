#!/bin/sh
# Runs what the post shows and keeps what it printed: written.txt (what the macro writes for
# the list cpu, tape, tally), demo.txt (demo.nim on the three targets), conformance.txt (the
# referee on the backend tally, on the three targets) and ci.txt (how long the three runs
# that CI gained take here). Run by hand, from anywhere; the post reads the files.
#   sh docs/devlog/data/an_open_set_of_backends/run.sh
set -eu
cd "$(dirname "$0")"
root=$(cd ../../../.. && pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
open="-d:nimarrayBackends=tally"

nim r --hints:off written.nim tally > written.txt

{
  echo "# Nim 2, C"
  nim r --hints:off -p:"$root/src" -p:"$root/tests/outside" $open demo.nim
  echo "# Nim 2, JavaScript"
  nim js --hints:off -d:nodejs -p:"$root/src" -p:"$root/tests/outside" $open -r demo.nim
  echo "# Nimony"
  nimony c -r -d:nimarrayStop --path:"$root/src" --path:"$root/tests/outside" $open demo.nim 2>/dev/null
} > demo.txt
rm -f demo.js demo

{
  echo "# Nim 2, C"
  (cd "$root" && nim r --hints:off --path:tests/outside $open tools/difftest.nim) | grep "^conformance tally:\|^ERROR" || true
  echo "# Nim 2, JavaScript"
  (cd "$root" && nim js --hints:off -d:nodejs --path:tests/outside $open -r tools/difftest.nim) | grep "^conformance tally:\|^ERROR" || true
  echo "# Nimony"
  (cd "$root" && NIMONY_FLAGS="--path:$root/tests/outside $open" sh tools/nimonytest.sh tools/difftest.nim 2>/dev/null) | grep "^conformance tally:\|^ERROR" || true
} > conformance.txt
rm -f "$root/tools/difftest.js"

# the three runs CI gained, timed from a cold cache of the test program
seconds() { s=$(date +%s.%N); "$@" >/dev/null 2>&1; e=$(date +%s.%N); echo "$e - $s" | bc | cut -c1-5; }
{
  echo "# seconds, one run each, $(nproc) cores"
  rm -rf "$HOME/.cache/nim/all_d" "$root/tests/nimcache"
  echo "Nim 2, C: $(cd "$root" && seconds nim r --path:tests/outside $open tests/all.nim)"
  echo "Nim 2, JavaScript: $(cd "$root" && seconds nim js -d:nodejs --path:tests/outside $open -r tests/all.nim)"
  echo "Nimony: $(cd "$root" && NIMONY_FLAGS="--path:$root/tests/outside $open" seconds sh tools/nimonytest.sh)"
} > ci.txt
rm -f "$root/tests/all.js"
cat ci.txt
